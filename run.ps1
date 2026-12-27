Write-Host "========================================================" -ForegroundColor Cyan
Write-Host " CampusConnect - Launching Server" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan

$classPath = "tomcat\webapps\CampusConnect\WEB-INF\classes\controller\LoginServlet.class"
if (-not (Test-Path $classPath)) {
    Write-Host "Building project before initial launch..." -ForegroundColor Yellow
    & ".\build.ps1"
}

if (-not $env:JAVA_HOME -or -not (Test-Path $env:JAVA_HOME)) {
    $adoptium = "C:\Program Files\Eclipse Adoptium\jdk-17.0.20.101-hotspot"
    if (Test-Path $adoptium) {
        $env:JAVA_HOME = $adoptium
    } else {
        $javaCmd = (Get-Command java -ErrorAction SilentlyContinue)
        if ($javaCmd) {
            $javaBin = Split-Path -Parent $javaCmd.Source
            $env:JAVA_HOME = Split-Path -Parent $javaBin
        }
    }
}
$env:JRE_HOME = $env:JAVA_HOME
$env:CATALINA_HOME = "$PSScriptRoot\tomcat"
$env:CATALINA_BASE = "$PSScriptRoot\tomcat"

Write-Host "Starting Apache Tomcat at http://localhost:8080/CampusConnect/" -ForegroundColor Green
Write-Host "Configure INITIAL_ADMIN_EMAIL and INITIAL_ADMIN_PASSWORD for first-run admin setup." -ForegroundColor Cyan
Write-Host "Press Ctrl+C to terminate." -ForegroundColor Yellow
Write-Host ""

& "$PSScriptRoot\tomcat\bin\catalina.bat" run
