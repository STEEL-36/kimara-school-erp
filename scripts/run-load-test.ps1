# Load test against a running ERP server.
param(
  [string]$BaseUrl = "http://127.0.0.1:8080",
  [int]$Users = 100,
  [int]$Seconds = 15,
  [string]$Path = "/health/live"
)

$ErrorActionPreference = "Stop"
Push-Location (Join-Path $PSScriptRoot ".." "school_erp_server")
try {
  dart run tool/load_test.dart --base $BaseUrl --users $Users --seconds $Seconds --path $Path |
    Tee-Object -FilePath (Join-Path $PSScriptRoot ".." "reports" "load-test-$Users.json")
} finally {
  Pop-Location
}
