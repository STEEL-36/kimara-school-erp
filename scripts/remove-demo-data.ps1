#Requires -Version 5.1
# Remove all demo / mock / seed accounts and tenants from MySQL.
# Keeps platform owner (owner@kimara.tz) and real schools/users.
$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$SqlFile = Join-Path $RootDir 'school_erp_server\sql\cleanup_all_demo_data.sql'

$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

Set-Location $RootDir
$prev = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
docker compose exec -T mysql mysqladmin ping -h localhost -uschool_erp_user -pschool_erp_pass --silent 2>$null | Out-Null
$pingOk = $LASTEXITCODE -eq 0
$ErrorActionPreference = $prev
if (-not $pingOk) { throw 'MySQL is not running. Start the stack first.' }

Write-Host '==> Removing demo / mock / seed data...' -ForegroundColor Yellow
$ErrorActionPreference = 'Continue'
Get-Content -Raw -LiteralPath $SqlFile |
    docker compose exec -T mysql mysql -uschool_erp_user -pschool_erp_pass school_erp 2>&1 | Out-Null
$code = $LASTEXITCODE
$ErrorActionPreference = $prev
if ($code -ne 0) { throw 'cleanup_all_demo_data.sql failed' }

Write-Host ''
Write-Host 'Demo data removed.' -ForegroundColor Green
Write-Host 'Platform login: owner@kimara.tz / PlatformAdmin1!'
Write-Host 'Create schools and staff from the app (no seed tenants).'
