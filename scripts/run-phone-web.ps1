# Prefer Docker (same-origin, no CORS issues):
#   powershell -File scripts\start-network.ps1
#   Open http://<LAN-IP>:8090 on your phone
#
# This script is for host Flutter dev only (port 8081). Ensure API CORS allows your LAN IP.
$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$AppDir = Join-Path $RootDir 'school_erp_app'
$ServerDir = Join-Path $RootDir 'school_erp_server'

$lanIp = (
  Get-NetIPAddress -AddressFamily IPv4 |
  Where-Object { $_.IPAddress -like '192.168.*' -or $_.IPAddress -like '10.*' } |
  Select-Object -First 1 -ExpandProperty IPAddress
)
if (-not $lanIp) { throw 'No LAN IP found. Connect PC to Wi‑Fi.' }

$apiUrl = "http://${lanIp}:8080"
$webUrl = "http://${lanIp}:8081"

Write-Host "LAN IP:   $lanIp"
Write-Host "API:      $apiUrl"
Write-Host "Phone URL: $webUrl/login"
Write-Host ''
Write-Host 'Ensure API is running in another terminal:'
Write-Host "  cd school_erp_server; dart run bin/main.dart"
Write-Host ''

if (docker ps --format '{{.Names}}' 2>$null | Select-String -Pattern '^school_erp_web$') {
  docker rm -f school_erp_web | Out-Null
}

Push-Location $AppDir
try {
  flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8081 --dart-define=API_BASE_URL=$apiUrl
} finally {
  Pop-Location
}
