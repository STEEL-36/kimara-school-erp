#Requires -Version 5.1
# Seed Form II students, approved marks, and draft report cards for export testing.
param(
    [string]$SchoolId = 'sch-1'
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ServerDir = Join-Path $RootDir 'school_erp_server'

$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

$mysqlContainer = docker ps -q -f name=mysql 2>$null | Select-Object -First 1
if (-not $mysqlContainer) { throw 'MySQL container is not running. Run scripts/start-docker-stack.ps1 first.' }

$DartExe = Join-Path $env:LOCALAPPDATA 'flutter\bin\cache\dart-sdk\bin\dart.exe'
if (-not (Test-Path $DartExe)) { $DartExe = 'dart' }

Push-Location $ServerDir
try {
    Write-Host '==> Seeding report card demo data (Form II, Term I)...' -ForegroundColor Cyan
    & $DartExe run tool/seed_report_card_demo.dart
    if ($LASTEXITCODE -ne 0) { throw "seed_report_card_demo.dart failed with exit $LASTEXITCODE" }
} finally {
    Pop-Location
}

Write-Host '==> Done. Login as academicMaster@demo.school.tz and open Report cards.' -ForegroundColor Green
