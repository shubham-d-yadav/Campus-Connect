$baseUrl = "http://localhost:8080/CampusConnect"
$cookieFile = "print_test_cookies.txt"

# 1. Get login page & CSRF token
$loginInit = & curl.exe -s -i -c $cookieFile "$baseUrl/login"
$csrfToken = ([regex]::Match($loginInit, 'name="csrfToken"\s+value="([^"]+)"')).Groups[1].Value

# 2. Login as admin
& curl.exe -s -i -b $cookieFile -c $cookieFile `
    -d "email=admin.ltce@gmail.com&password=admin123&csrfToken=$csrfToken" `
    "$baseUrl/login" | Out-Null

# 3. Fetch Event 2 registrations page
$regLines = & curl.exe -s -b $cookieFile "$baseUrl/admin/registrations?eventId=2"
$regHtml = [string]($regLines -join "`n")

$timeMatch = [regex]::Match($regHtml, 'id="printGeneratedTime">([^<]+)<')
if ($timeMatch.Success) {
    Write-Host "Found Server Rendered IST Timestamp: $($timeMatch.Groups[1].Value)" -ForegroundColor Cyan
}

# 4. Cleanup cookies
if (Test-Path $cookieFile) { Remove-Item $cookieFile }

# 5. Run verification checks
$checks = @(
    @{ Name = "Roll No CSEA173 present"; Result = $regHtml.Contains("CSEA173") },
    @{ Name = "Roll No CSEA045 present"; Result = $regHtml.Contains("CSEA045") },
    @{ Name = "Roll No AIMLA160 present"; Result = $regHtml.Contains("AIMLA160") },
    @{ Name = "Print Official Header present"; Result = $regHtml.Contains("print-official-header") },
    @{ Name = "College Name LTCE in Letterhead"; Result = $regHtml.Contains("Lokmanya Tilak College of Engineering") },
    @{ Name = "Branch-Wise Distribution Table"; Result = $regHtml.Contains("Branch-Wise Registration") },
    @{ Name = "Print Official Footer present"; Result = $regHtml.Contains("print-official-footer") },
    @{ Name = "Student Coordinator Sign block"; Result = $regHtml.Contains("Student Activity Coordinator") },
    @{ Name = "Faculty In-Charge Sign block"; Result = $regHtml.Contains("Faculty In-Charge / Convener") },
    @{ Name = "HOD / Principal Sign block"; Result = $regHtml.Contains("Head of Department / Principal") },
    @{ Name = "@media print styles defined"; Result = $regHtml.Contains("@media print") },
    @{ Name = "Suppresses .app-header in print"; Result = $regHtml.Contains(".app-header,") },
    @{ Name = "Dynamic IST Print Time element present"; Result = $regHtml.Contains('id="printGeneratedTime"') }
)

$allPassed = $true
foreach ($chk in $checks) {
    if ($chk.Result) {
        Write-Host "PASS: $($chk.Name)" -ForegroundColor Green
    } else {
        Write-Host "FAIL: $($chk.Name)" -ForegroundColor Red
        $allPassed = $false
    }
}

if ($allPassed) {
    Write-Host "`nAll print roster and branch distribution checks PASSED! (12/12 GREEN)" -ForegroundColor Green
    exit 0
} else {
    Write-Host "`nSome checks failed." -ForegroundColor Red
    exit 1
}
