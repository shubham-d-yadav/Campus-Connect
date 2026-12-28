# test_concurrency_capacity.ps1 - High-Concurrency Registration Race Condition & Capacity Invariant Verification
$ErrorActionPreference = "Stop"
$baseUrl = "http://localhost:8080/CampusConnect"
$scriptDir = (Get-Location).Path

Write-Host "=================================================================" -ForegroundColor Cyan
Write-Host " HIGH-CONCURRENCY RACE CONDITION & CAPACITY INVARIANT AUDIT      " -ForegroundColor Cyan
Write-Host " Target: Verify zero overbooking under simultaneous storm rush  " -ForegroundColor Cyan
Write-Host "=================================================================" -ForegroundColor Cyan

# Step 1: Admin Login and Creation of Capacity-Constrained Event (Capacity = 5 seats)
Write-Host "`n[STEP 1] Admin Authentication & Posting Capacity-Constrained Event (Seats = 5)..." -ForegroundColor Yellow
$admCookie = Join-Path $scriptDir "scratch_adm_load.txt"
$admInit = & curl.exe -s -i -c $admCookie "$baseUrl/login"
$admCsrf = ([regex]::Match($admInit, 'name="csrfToken"\s+value="([^"]+)"')).Groups[1].Value

$admLog = & curl.exe -s -i -b $admCookie -c $admCookie -H "Origin: http://localhost:8080" `
    -d "email=$($env:TEST_ADMIN_EMAIL)&password=$($env:TEST_ADMIN_PASSWORD)&csrfToken=$admCsrf" "$baseUrl/login"

$createPage = & curl.exe -s -b $admCookie "$baseUrl/admin/create-event"
$postCsrf = ([regex]::Match($createPage, 'name="csrfToken"\s+value="([^"]+)"')).Groups[1].Value

$targetCapacity = 5
$eventTitle = "High-Concurrency Benchmark Workshop $(Get-Random -Minimum 1000 -Maximum 9999)"

$createResp = & curl.exe -s -i -b $admCookie -H "Origin: http://localhost:8080" `
    -F "title=$eventTitle" `
    -F "shortDescription=Benchmarking concurrent capacity safety" `
    -F "description=Load testing event row locking" `
    -F "category=Technical" `
    -F "department=CSE (AI & ML)" `
    -F "eligibleYear=All Years" `
    -F "eventDate=2027-11-30" `
    -F "startTime=10:00 AM" `
    -F "endTime=12:00 PM" `
    -F "venue=Auditorium 1" `
    -F "organizerName=AIMSA" `
    -F "organizerContact=aimsa@ltce.in" `
    -F "registrationDeadline=2027-11-29" `
    -F "maxParticipants=$targetCapacity" `
    -F "registrationMode=INTERNAL" `
    -F "status=Published" `
    -F "csrfToken=$postCsrf" `
    "$baseUrl/admin/create-event"

# Locate dynamic event ID
$admDash = & curl.exe -s -b $admCookie "$baseUrl/admin/dashboard"
$eventId = ([regex]::Match($admDash, "id=(\d+)[""']?>$eventTitle")).Groups[1].Value
if (-not $eventId) {
    $eventId = ([regex]::Match($admDash, "edit-event\?id=(\d+)")).Groups[1].Value
}
Write-Host " Created Benchmark Event ID: $eventId with Max Participants = $targetCapacity" -ForegroundColor Green

# Step 2: Log in 20 Pre-Seeded Student Sessions with Valid JSESSIONIDs and CSRF Tokens
$concurrentStudents = 20
Write-Host "`n[STEP 2] Logging in $concurrentStudents Distinct Student Sessions..." -ForegroundColor Yellow

$students = @()
for ($i = 1; $i -le $concurrentStudents; $i++) {
    $cFile = Join-Path $scriptDir "scratch_stud_$i.txt"
    $init = & curl.exe -s -i -c $cFile "$baseUrl/login"
    $csrf = ([regex]::Match($init, 'name="csrfToken"\s+value="([^"]+)"')).Groups[1].Value
    $email = "conc_stu_$i@ltce.in"
    $pwd = $env:TEST_STUDENT_PASSWORD

    # Authenticate pre-seeded student
    $regResp = & curl.exe -s -i -b $cFile -c $cFile -H "Origin: http://localhost:8080" `
        -d "email=$email&password=$pwd&csrfToken=$csrf" "$baseUrl/login"

    # Extract JSESSIONID from cookie jar file
    $cookieContent = Get-Content $cFile -Raw
    $jsessionId = ([regex]::Match($cookieContent, 'JSESSIONID\s+([^\s]+)')).Groups[1].Value
    $sharedSid = ([regex]::Match($cookieContent, 'CC_SHARED_SID\s+([^\s]+)')).Groups[1].Value

    # Extract action CSRF token from event-details
    $detailsPage = & curl.exe -s -b $cFile "$baseUrl/event-details?id=$eventId"
    $actionCsrf = ([regex]::Match($detailsPage, 'name="csrfToken"\s+value="([^"]+)"')).Groups[1].Value

    $students += [PSCustomObject]@{
        Id = $i
        Email = $email
        JSessionId = $jsessionId
        CsrfToken = $actionCsrf
        CookieFile = $cFile
    }
}
Write-Host " All $concurrentStudents student sessions provisioned with authenticated session cookies and CSRF tokens." -ForegroundColor Green

# Step 3: Launch Simultaneous Storm of Registration Requests
Write-Host "`n[STEP 3] Launching $concurrentStudents Simultaneous Concurrent Requests for $targetCapacity Seats..." -ForegroundColor Yellow

$sw = [System.Diagnostics.Stopwatch]::StartNew()
$jobs = @()

foreach ($s in $students) {
    $cJar = $s.CookieFile
    $tok = $s.CsrfToken
    $sb = {
        param($bUrl, $eId, $cJar, $tok, $studId)
        $t0 = [System.Diagnostics.Stopwatch]::StartNew()
        $resp = & curl.exe -s -i -H "Origin: http://localhost:8080" -b $cJar -d "eventId=$eId&csrfToken=$tok" "$bUrl/register-event"
        $t0.Stop()
        $locMatch = [regex]::Match(($resp -join "`n"), 'Location:\s*([^\r\n]+)')
        $loc = if ($locMatch.Success) { $locMatch.Groups[1].Value.Trim() } else { "NO_LOCATION" }
        [PSCustomObject]@{
            StudentId = $studId
            Location = $loc
            ElapsedMs = $t0.ElapsedMilliseconds
        }
    }
    $jobs += Start-Job -ScriptBlock $sb -ArgumentList $baseUrl, $eventId, $cJar, $tok, $s.Id
}

# Wait for all background requests to complete
$results = $jobs | ForEach-Object { Receive-Job -Job $_ -Wait }
$sw.Stop()

# Clean up jobs
$jobs | Remove-Job -Force

# Step 4: Analyze Responses & Capacity Invariant
Write-Host "`n[STEP 4] Analyzing Concurrency Results..." -ForegroundColor Yellow

$successCount = 0
$eventFullCount = 0
$otherCount = 0
$latencies = @()

foreach ($r in $results) {
    $latencies += $r.ElapsedMs
    if ($r.Location -match "status=registered_success") {
        $successCount++
    } elseif ($r.Location -match "status=event_full") {
        $eventFullCount++
    } else {
        $otherCount++
        Write-Host " Unexpected outcome for Student $($r.StudentId): $($r.Location)" -ForegroundColor Magenta
    }
}

# Compute Latency Percentiles
$sorted = $latencies | Sort-Object
$minLat = $sorted[0]
$maxLat = $sorted[$sorted.Count - 1]
$avgLat = [Math]::Round(($latencies | Measure-Object -Average).Average, 1)
$p50Index = [Math]::Max(0, [int]($sorted.Count * 0.50) - 1)
$p95Index = [Math]::Max(0, [int]($sorted.Count * 0.95) - 1)
$p99Index = [Math]::Max(0, [int]($sorted.Count * 0.99) - 1)
$p50 = $sorted[$p50Index]
$p95 = $sorted[$p95Index]
$p99 = $sorted[$p99Index]

# Verify with Database via Admin Attendees endpoint
$attendeesHtml = & curl.exe -s -b $admCookie "$baseUrl/admin/registrations?eventId=$eventId"
$confirmedMatches = ([regex]::Matches($attendeesHtml, 'Conc Student')).Count

$colorSuccess = if ($successCount -eq $targetCapacity) { "Green" } else { "Red" }
$colorFull = if ($eventFullCount -eq ($concurrentStudents - $targetCapacity)) { "Green" } else { "Red" }
$colorMatches = if ($confirmedMatches -eq $targetCapacity) { "Green" } else { "Red" }
$colorExcess = if ($confirmedMatches -le $targetCapacity) { "Green" } else { "Red" }

Write-Host "-----------------------------------------------------------------" -ForegroundColor Gray
Write-Host " Concurrent Requests Dispatched : $concurrentStudents" -ForegroundColor White
Write-Host " Total Available Seats           : $targetCapacity" -ForegroundColor White
Write-Host " Successfully Registered (HTTP) : $successCount" -ForegroundColor $colorSuccess
Write-Host " Safely Blocked as Full (HTTP)  : $eventFullCount" -ForegroundColor $colorFull
Write-Host " Confirmed Attendees in Database: $confirmedMatches" -ForegroundColor $colorMatches
Write-Host " Overbooked Seats (Excess)      : $($confirmedMatches - $targetCapacity)" -ForegroundColor $colorExcess
Write-Host "-----------------------------------------------------------------" -ForegroundColor Gray
Write-Host " Throughput & Latency Metrics:" -ForegroundColor Cyan
Write-Host "   Total Storm Duration : $($sw.ElapsedMilliseconds) ms" -ForegroundColor White
Write-Host "   Throughput           : $([Math]::Round($concurrentStudents / ($sw.ElapsedMilliseconds / 1000.0), 1)) req/sec" -ForegroundColor White
Write-Host "   Min Latency          : $minLat ms" -ForegroundColor White
Write-Host "   Avg Latency          : $avgLat ms" -ForegroundColor White
Write-Host "   p50 (Median) Latency : $p50 ms" -ForegroundColor White
Write-Host "   p95 Latency          : $p95 ms" -ForegroundColor White
Write-Host "   p99 Latency          : $p99 ms" -ForegroundColor White
Write-Host "   Max Latency          : $maxLat ms" -ForegroundColor White
Write-Host "-----------------------------------------------------------------" -ForegroundColor Gray

# Step 5: Clean Up Test Artifacts
Write-Host "`n[STEP 5] Cleaning Up Test Event and Cookies..." -ForegroundColor Yellow
$delResp = & curl.exe -s -i -b $admCookie -H "Origin: http://localhost:8080" -d "id=$eventId&csrfToken=$postCsrf" "$baseUrl/admin/delete-event"
Remove-Item -Path $admCookie -ErrorAction SilentlyContinue
for ($i = 1; $i -le $concurrentStudents; $i++) {
    $cFile = Join-Path $scriptDir "scratch_stud_$i.txt"
    Remove-Item -Path $cFile -ErrorAction SilentlyContinue
}

# Assert Capacity Invariant
if ($successCount -eq $targetCapacity -and $eventFullCount -eq ($concurrentStudents - $targetCapacity) -and $confirmedMatches -eq $targetCapacity) {
    Write-Host "`n[VERDICT: PASS] CAPACITY INVARIANT 100% PRESERVED!" -ForegroundColor Green
    Write-Host " Exactly $targetCapacity registered and $($concurrentStudents - $targetCapacity) blocked. Zero overbooking under concurrent storm." -ForegroundColor Green
    exit 0
} else {
    Write-Host "`n[VERDICT: FAIL] CAPACITY INVARIANT VIOLATED OR RACE CONDITION DETECTED!" -ForegroundColor Red
    exit 1
}
