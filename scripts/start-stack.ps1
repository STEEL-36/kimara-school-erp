# Start School ERP stack (MySQL + API + Flutter web)
# Usage: .\scripts\start-stack.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $root

Write-Host "Starting MySQL + Redis (Docker)..." -ForegroundColor Cyan
docker compose up -d mysql redis

Write-Host "Waiting for MySQL..." -ForegroundColor Cyan
& (Join-Path $root 'scripts\apply-migrations.ps1')
if ($LASTEXITCODE -ne 0) { throw 'Migrations failed' }

Write-Host "Starting API server on :8080..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList @(
  "-NoExit", "-Command",
  "Set-Location '$root\school_erp_server'; dart run bin/main.dart"
) -WindowStyle Normal

Start-Sleep -Seconds 3

Write-Host "Starting Flutter web on :7357..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList @(
  "-NoExit", "-Command",
  "Set-Location '$root\school_erp_app'; flutter run -d web-server --web-port=7357 --dart-define=API_BASE_URL=http://localhost:8080"
) -WindowStyle Normal

Write-Host ""
Write-Host "Stack starting:" -ForegroundColor Green
Write-Host "  API:  http://localhost:8080"
Write-Host "  Web:  http://localhost:7357"
Write-Host "  MySQL: localhost:3307"
