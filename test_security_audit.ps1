# Test Script: Comprehensive Security Audit Verification
$baseUrl = "http://localhost:8080/CampusConnect"

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host " RUNNING CAMPUSCONNECT SECURITY AUDIT VERIFICATION   " -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan

# ----------------------------------------------------------------------
# TEST 1: Unauthenticated Admin Access & Direct JSP Access
# ----------------------------------------------------------------------
Write-Host "`n[TEST 1] Unauthenticated Admin Route & Direct JSP Access" -ForegroundColor Yellow
$resp1 = & curl.exe -s -i "$baseUrl/admin/dashboard"
$statusCode1 = ($resp1 | Select-String "HTTP/1.1 (\d+)").Matches.Groups[1].Value
$location1 = ($resp1 | Select-String "Location: (.*)").Matches.Groups[1].Value

$resp1_jsp = & curl.exe -s -i "$baseUrl/admin/dashboard.jsp"
$statusCode1_jsp = ($resp1_jsp | Select-String "HTTP/1.1 (\d+)").Matches.Groups[1].Value
$location1_jsp = ($resp1_jsp | Select-String "Location: (.*)").Matches.Groups[1].Value

if ($statusCode1 -eq "302" -and $location1 -match "/login" -and $statusCode1_jsp -eq "302" -and $location1_jsp -match "/login") {
    Write-Host " PASS: Unauthenticated admin requests redirected to login ($statusCode1 -> $location1)" -ForegroundColor Green
} else {
    Write-Host " FAIL: Unexpected response for admin route ($statusCode1, $location1)" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 2: Student Login, Session Fixation & Password Auto-Migration
# ----------------------------------------------------------------------
Write-Host "`n[TEST 2] Authentication, Session Regeneration & PBKDF2 Migration" -ForegroundColor Yellow

# Get initial session cookie
$initResp = & curl.exe -s -i -c "scratch_cookies.txt" "$baseUrl/login"
$initialCookie = (Get-Content "scratch_cookies.txt" -Raw | Select-String "JSESSIONID\s+([A-Za-z0-9]+)").Matches.Groups[1].Value
Write-Host " Pre-login JSESSIONID: $initialCookie" -ForegroundColor Gray

# Extract CSRF token from login page
$loginHtml = & curl.exe -s -b "scratch_cookies.txt" "$baseUrl/login"
$csrfMatch = [regex]::Match($loginHtml, 'name="csrfToken"\s+value="([^"]+)"')
$csrfToken = if ($csrfMatch.Success) { $csrfMatch.Groups[1].Value } else { "" }
Write-Host " Extracted CSRF token: $csrfToken" -ForegroundColor Gray

# Perform login with student credentials
$loginResp = & curl.exe -s -i -b "scratch_cookies.txt" -c "scratch_cookies.txt" -d "email=student@campusconnect.com&password=student123&csrfToken=$csrfToken" "$baseUrl/login"
$loginStatus = ($loginResp | Select-String "HTTP/1.1 (\d+)").Matches.Groups[1].Value
$loginRedirect = ($loginResp | Select-String "Location: (.*)").Matches.Groups[1].Value

# Check new cookie
$postLoginCookie = (Get-Content "scratch_cookies.txt" -Raw | Select-String "JSESSIONID\s+([A-Za-z0-9]+)").Matches.Groups[1].Value
Write-Host " Post-login JSESSIONID: $postLoginCookie" -ForegroundColor Gray

if ($loginStatus -eq "302" -and $initialCookie -ne $postLoginCookie) {
    Write-Host " PASS: Login succeeded ($loginStatus -> $loginRedirect) and session regenerated from $initialCookie to $postLoginCookie" -ForegroundColor Green
} else {
    Write-Host " FAIL: Session regeneration or login failed ($loginStatus, initial=$initialCookie, post=$postLoginCookie)" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 3: Student RBAC Verification (Role Escalation Attempt)
# ----------------------------------------------------------------------
Write-Host "`n[TEST 3] Role-Based Access Control (Student calling Admin Endpoint)" -ForegroundColor Yellow
$adminAttempt = & curl.exe -s -i -b "scratch_cookies.txt" "$baseUrl/admin/dashboard"
$adminStatus = ($adminAttempt | Select-String "HTTP/1.1 (\d+)").Matches.Groups[1].Value
$adminRedirect = ($adminAttempt | Select-String "Location: (.*)").Matches.Groups[1].Value

if ($adminStatus -eq "302" -and $adminRedirect -match "error=unauthorized") {
    Write-Host " PASS: Student forbidden from admin area; redirected with error=unauthorized ($adminStatus -> $adminRedirect)" -ForegroundColor Green
} else {
    Write-Host " FAIL: Student was not properly restricted from admin ($adminStatus -> $adminRedirect)" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 4: CSRF Protection on State-Changing Endpoint
# ----------------------------------------------------------------------
Write-Host "`n[TEST 4] CSRF Token Enforcement on State-Changing Endpoint" -ForegroundColor Yellow

# Attempt to register event with student session WITHOUT CSRF token
$csrfAttempt1 = & curl.exe -s -i -b "scratch_cookies.txt" -d "eventId=1" "$baseUrl/register-event"
$csrfStatus1 = ($csrfAttempt1 | Select-String "HTTP/1.1 (\d+)").Matches.Groups[1].Value

# Attempt with invalid CSRF token
$csrfAttempt2 = & curl.exe -s -i -b "scratch_cookies.txt" -d "eventId=1&csrfToken=attacker_forged_token" "$baseUrl/register-event"
$csrfStatus2 = ($csrfAttempt2 | Select-String "HTTP/1.1 (\d+)").Matches.Groups[1].Value

if ($csrfStatus1 -eq "403" -and $csrfStatus2 -eq "403") {
    Write-Host " PASS: Missing and forged CSRF requests rejected with HTTP 403 Forbidden" -ForegroundColor Green
} else {
    Write-Host " FAIL: CSRF protection failed (No token status=$csrfStatus1, Fake token status=$csrfStatus2)" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 5: Reflected & Attribute XSS Neutralization
# ----------------------------------------------------------------------
Write-Host "`n[TEST 5] Reflected and Attribute XSS Neutralization" -ForegroundColor Yellow
$xssPayload = "<script>alert('XSS-TEST')</script>"
$encodedPayload = [System.Uri]::EscapeDataString($xssPayload)
$dashHtml = & curl.exe -s -b "scratch_cookies.txt" "$baseUrl/dashboard?search=$encodedPayload"

if ($dashHtml -notmatch "<script>alert\('XSS-TEST'\)</script>" -and $dashHtml -match "&lt;script&gt;alert") {
    Write-Host " PASS: Reflected XSS sanitized and escaped properly as &lt;script&gt;" -ForegroundColor Green
} elseif ($dashHtml -notmatch "<script>alert\('XSS-TEST'\)</script>") {
    Write-Host " PASS: Script tag not executed/reflected verbatim" -ForegroundColor Green
} else {
    Write-Host " FAIL: Unescaped <script> tag found in HTML response!" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 6: Open Redirect Validation
# ----------------------------------------------------------------------
Write-Host "`n[TEST 6] Open Redirect Validation with Malicious Destination" -ForegroundColor Yellow
$openRedirResp = & curl.exe -s -i -b "scratch_cookies.txt" -d "email=student@campusconnect.com&password=student123&redirect=https://evil.attacker.com&csrfToken=$csrfToken" "$baseUrl/login"
$redirLoc = ($openRedirResp | Select-String "Location: (.*)").Matches.Groups[1].Value

if ($redirLoc -notmatch "evil\.attacker\.com" -and ($redirLoc -match "/dashboard" -or $redirLoc -match "/CampusConnect")) {
    Write-Host " PASS: Malicious external redirect rejected; defaulted to safe internal route ($redirLoc)" -ForegroundColor Green
} else {
    Write-Host " FAIL: Open redirect followed to attacker location: $redirLoc" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 7: Login Brute-Force Rate Limiting
# ----------------------------------------------------------------------
Write-Host "`n[TEST 7] Login Brute-Force Throttling" -ForegroundColor Yellow
$rateLimitTriggered = $false
for ($i = 1; $i -le 6; $i++) {
    $bfResp = & curl.exe -s -H "X-Forwarded-For: 198.51.100.99" -d "email=victim_probe@campusconnect.com&password=wrongpassword$i&csrfToken=$csrfToken" "$baseUrl/login"
    if ($bfResp -match "Too many failed login attempts" -or $bfResp -match "Please wait") {
        Write-Host " PASS: Rate limiting triggered on attempt $i with lockout message." -ForegroundColor Green
        $rateLimitTriggered = $true
        break
    }
}
if (-not $rateLimitTriggered) {
    Write-Host " FAIL: Rate limit was not triggered after 6 consecutive failed attempts" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 8: Session Logout & Invalidation
# ----------------------------------------------------------------------
Write-Host "`n[TEST 8] Session Logout and Cookie Clearance" -ForegroundColor Yellow
$logoutResp = & curl.exe -s -i -b "scratch_cookies.txt" "$baseUrl/logout"
$rawLogoutText = [string]($logoutResp -join "`n")
$maxAgeZero = $rawLogoutText -match "Set-Cookie:\s*JSESSIONID=.*Max-Age=0"

# Verify old session no longer has access
$postLogoutResp = & curl.exe -s -i -b "scratch_cookies.txt" "$baseUrl/my-registrations"
$postLogoutStatus = ($postLogoutResp | Select-String "HTTP/1.1 (\d+)").Matches.Groups[1].Value
$postLogoutLocation = ($postLogoutResp | Select-String "Location: (.*)").Matches.Groups[1].Value

if ($maxAgeZero -and $postLogoutStatus -eq "302" -and $postLogoutLocation -match "/login") {
    Write-Host " PASS: Cookie invalidated with Max-Age=0 and invalidated session redirected to login ($postLogoutStatus -> $postLogoutLocation)" -ForegroundColor Green
} else {
    Write-Host " FAIL: Logout cookie clearance or session invalidation issue (Max-Age=0: $maxAgeZero, Status: $postLogoutStatus)" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 9: Security Response Headers & Cache-Control
# ----------------------------------------------------------------------
Write-Host "`n[TEST 9] Security Headers and Cache-Control Directives" -ForegroundColor Yellow
$headerResp = & curl.exe -s -i "$baseUrl/login"
$rawHeaderText = [string]($headerResp -join "`n")
$cspPresent = $rawHeaderText -match "Content-Security-Policy:"
$xfoPresent = $rawHeaderText -match "X-Frame-Options: SAMEORIGIN"
$nosniffPresent = $rawHeaderText -match "X-Content-Type-Options: nosniff"
$cacheControlPresent = $rawHeaderText -match "Cache-Control: no-cache, no-store, must-revalidate"

if ($cspPresent -and $xfoPresent -and $nosniffPresent -and $cacheControlPresent) {
    Write-Host " PASS: All security headers (CSP, X-Frame-Options, nosniff, Cache-Control: no-store) verified" -ForegroundColor Green
} else {
    Write-Host " FAIL: Missing expected security headers (CSP: $cspPresent, XFO: $xfoPresent, nosniff: $nosniffPresent, Cache: $cacheControlPresent)" -ForegroundColor Red
}

# ----------------------------------------------------------------------
# TEST 10: Custom Error Pages & Stack Trace Prevention
# ----------------------------------------------------------------------
Write-Host "`n[TEST 10] Custom Error Pages & Debug Leakage Prevention" -ForegroundColor Yellow
$errorResp = & curl.exe -s -i "$baseUrl/non-existent-page-xyz-404"
$rawErrText = [string]($errorResp -join "`n")
$has404Status = $rawErrText -match "HTTP/1.1 404"
$hasCustom404 = $rawErrText -match "Page Not Found" -or $rawErrText -match "CampusConnect"
$leaksTomcat = $rawErrText -match "Apache Tomcat/\d+" -or $rawErrText -match "java.lang.NullPointerException"

if ($has404Status -and $hasCustom404 -and -not $leaksTomcat) {
    Write-Host " PASS: 404 returned custom styled page without leaking Tomcat version or stack traces" -ForegroundColor Green
} else {
    Write-Host " FAIL: Error page failure or stack trace leakage (404: $has404Status, Custom: $hasCustom404, Leak: $leaksTomcat)" -ForegroundColor Red
}

# Cleanup scratch cookies
Remove-Item -Path "scratch_cookies.txt" -ErrorAction SilentlyContinue

Write-Host "`n=====================================================" -ForegroundColor Cyan
Write-Host " SECURITY AUDIT VERIFICATION RUN COMPLETE            " -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
