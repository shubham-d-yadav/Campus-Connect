$baseUrl = "http://localhost:8080/CampusConnect"
$cookieFile = "print_test_cookies.txt"

# 1. Get login page & CSRF token
$loginInit = & curl.exe -s -i -c $cookieFile "$baseUrl/login"
$csrfToken = ([regex]::Match($loginInit, 'name="csrfToken"\s+value="([^"]+)"')).Groups[1].Value

# 2. Login as admin
& curl.exe -s -i -b $cookieFile -c $cookieFile `
    --data-urlencode "email=admin.ltce@gmail.com" `
    --data-urlencode "password=admin123" `
    --data-urlencode "csrfToken=$csrfToken" `
    --data-urlencode "evaluatorPreview=true" `
    "$baseUrl/login" | Out-Null

# 3. Fetch Event 2 registrations page (Overall Event)
$regLines = & curl.exe -s -b $cookieFile "$baseUrl/admin/registrations?eventId=2"
$regHtml = [string]($regLines -join "`n")

# 4. Fetch Event 1 registrations page (Single Dept Event: Computer Engineering)
$singleDeptLines = & curl.exe -s -b $cookieFile "$baseUrl/admin/registrations?eventId=3"
$singleDeptHtml = [string]($singleDeptLines -join "`n")

Write-Host "Single dept event has branch-summary-section: $($singleDeptHtml.Contains('branch-summary-section'))" -ForegroundColor Magenta

# 5. Cleanup cookies
if (Test-Path $cookieFile) { Remove-Item $cookieFile }

$timeMatch = [regex]::Match($regHtml, 'id="printGeneratedTime">([^<]+)<')
if ($timeMatch.Success) {
    Write-Host "Found Server Rendered IST Timestamp: $($timeMatch.Groups[1].Value)" -ForegroundColor Cyan
}

# 6. Run verification checks
$checks = @(
    @{ Name = "Roll No CSEA173 present"; Result = $regHtml.Contains("CSEA173") },
    @{ Name = "Roll No CSEA045 present"; Result = $regHtml.Contains("CSEA045") },
    @{ Name = "Roll No AIMLA160 present"; Result = $regHtml.Contains("AIMLA160") },
    @{ Name = "Roll No box/badge removed"; Result = -not $regHtml.Contains("roll-badge") },
    @{ Name = "Contact No Header present"; Result = $regHtml.Contains("Contact No.") },
    @{ Name = "College Email Header removed from student table"; Result = -not $regHtml.Contains("<th>College Email</th>") -and -not $regHtml.Contains("min-width: 160px;'>College Email") },
    @{ Name = "Student Phone 9820145812 present"; Result = $regHtml.Contains("9820145812") },
    @{ Name = "Clean Year-Div format SE A without curly braces"; Result = $regHtml.Contains("SE A") -and -not $regHtml.Contains("{SE A}") },
    @{ Name = "Clean Year-Div format TE A without curly braces"; Result = $regHtml.Contains("TE A") -and -not $regHtml.Contains("{TE A}") },
    @{ Name = "Clean Year-Div format FE B without curly braces"; Result = $regHtml.Contains("FE B") -and -not $regHtml.Contains("{FE B}") },
    @{ Name = "Print Official Header present"; Result = $regHtml.Contains("print-official-header") },
    @{ Name = "College Name LTCE in Letterhead"; Result = $regHtml.Contains("Lokmanya Tilak College of Engineering") },
    @{ Name = "CampusConnect Logo in Print Letterhead"; Result = $regHtml.Contains("campusconnect-final-logo") },
    @{ Name = "Sign column removed from student roster"; Result = (-not $regHtml.Contains("col-sign")) -and (-not $regHtml.Contains("print-only-col")) },
    @{ Name = "Branch-Wise Distribution Table on Overall Event"; Result = $regHtml.Contains("Branch-Wise Registration &amp; Attendance Breakdown") },
    @{ Name = "Pending Check-in removed from Branch table"; Result = -not $regHtml.Contains("<th style=""padding:8px 12px; font-weight:800; color:#92400e; text-align:center; width:16%;"">Pending Check-in</th>") },
    @{ Name = "Single Department Event omits Branch-Wise Breakdown table"; Result = -not $singleDeptHtml.Contains('<div class="branch-summary-section"') },
    @{ Name = "Print Official Footer present"; Result = $regHtml.Contains("print-official-footer") },
    @{ Name = "Student Coordinator Sign block"; Result = $regHtml.Contains("Student Activity Coordinator") },
    @{ Name = "Faculty In-Charge Sign block"; Result = $regHtml.Contains("Faculty In-Charge / Convener") },
    @{ Name = "HOD / Principal Sign block"; Result = $regHtml.Contains("Head of Department / Principal") },
    @{ Name = "@media print styles defined"; Result = $regHtml.Contains("@media print") },
    @{ Name = "Suppresses .app-header in print"; Result = $regHtml.Contains(".app-header,") },
    @{ Name = "Dynamic IST Print Time element present"; Result = $regHtml.Contains('id="printGeneratedTime"') },
    @{ Name = "Anti-cutoff table-layout fixed present in CSS"; Result = $regHtml.Contains("table-layout: fixed !important") },
    @{ Name = "Compact print status present"; Result = $regHtml.Contains("print-only-status") }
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
    Write-Host "`nAll print roster, CampusConnect logo, clean format, unboxed roll no, and anti-cutoff checks PASSED! ($($checks.Count)/$($checks.Count) GREEN)" -ForegroundColor Green
    exit 0
} else {
    Write-Host "`nSome checks failed." -ForegroundColor Red
    exit 1
}
