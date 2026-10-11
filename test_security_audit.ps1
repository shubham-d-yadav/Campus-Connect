# CampusConnect - Comprehensive Security & Feature Verification Suite
# Delegating runner pointing to official tests test suite
$testScript = Join-Path $PSScriptRoot "tests\test_security_audit.ps1"
powershell -ExecutionPolicy Bypass -File $testScript
exit $LASTEXITCODE
