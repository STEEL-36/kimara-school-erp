# Run School ERP on a USB-connected Android phone (same Wi‑Fi as this PC).
# Prerequisites: Android Studio (SDK), USB debugging enabled on the phone.
$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$AppDir = Join-Path $RootDir 'school_erp_app'

$lanIp = (
  Get-NetIPAddress -AddressFamily IPv4 |
  Where-Object { $_.IPAddress -like '192.168.*' -or $_.IPAddress -like '10.*' } |
  Select-Object -First 1 -ExpandProperty IPAddress
)
if (-not $lanIp) {
  throw 'Could not detect LAN IP. Connect PC to Wi‑Fi, then retry.'
}

$apiUrl = "http://${lanIp}:8080"
Write-Host "Using API: $apiUrl"
Write-Host 'Ensure API is running: cd school_erp_server; dart run bin/main.dart'
Write-Host ''

Push-Location $AppDir
try {
  flutter devices --device-timeout 30
  flutter run --dart-define=API_BASE_URL=$apiUrl
} finally {
  Pop-Location
}
