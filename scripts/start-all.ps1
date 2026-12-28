#Requires -Version 5.1
# Start full School ERP stack via Docker (MySQL + Redis + API + Web).
$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $RootDir

$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

Write-Host '==> Starting Docker stack...' -ForegroundColor Cyan
docker compose up -d mysql redis server flutter_web
if ($LASTEXITCODE -ne 0) { throw 'docker compose failed' }

Write-Host '==> Applying migrations...' -ForegroundColor Cyan
& (Join-Path $RootDir 'scripts\apply-migrations.ps1')
if ($LASTEXITCODE -ne 0) { throw 'Migrations failed' }

Write-Host ''
Write-Host 'Stack ready:' -ForegroundColor Green
Write-Host '  Web:  http://localhost:8090'
Write-Host '  API:  http://localhost:8080'
Write-Host '  MySQL: localhost:3307'
