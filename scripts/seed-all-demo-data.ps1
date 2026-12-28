#Requires -Version 5.1
# Create demo accounts + seed mock data for every ERP role.
$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ServerDir = Join-Path $RootDir 'school_erp_server'

$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

$DartExe = Join-Path $env:LOCALAPPDATA 'flutter\bin\cache\dart-sdk\bin\dart.exe'
if (-not (Test-Path $DartExe)) { $DartExe = 'dart' }

Write-Host '==> Ensuring Docker stack is up...'
Push-Location $RootDir
try {
    docker compose up -d mysql redis server 2>&1 | Out-Null
    $deadline = (Get-Date).AddMinutes(3)
    do {
        docker compose exec -T mysql mysqladmin ping -h localhost -u school_erp_user -pschool_erp_pass 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) { break }
        Start-Sleep -Seconds 3
    } while ((Get-Date) -lt $deadline)
} finally {
    Pop-Location
}

Write-Host '==> Demo accounts (all roles)...'
& (Join-Path $RootDir 'scripts\create-demo-accounts.ps1')

Push-Location $ServerDir
try {
    Write-Host '==> Lower school demo...'
    & $DartExe run tool/seed_lower_school_demo.dart
    Write-Host '==> Secondary report cards...'
    & $DartExe run tool/seed_report_card_demo.dart
    Write-Host '==> All-role operational mock data...'
    & $DartExe run tool/seed_all_demo_data.dart
} finally {
    Pop-Location
}

Write-Host ''
Write-Host 'All mock data seeded. Open http://localhost:8090 (Ctrl+Shift+R)'
Write-Host 'Password: DemoPass1!'
