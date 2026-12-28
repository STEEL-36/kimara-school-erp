# Audit MySQL indexes and tenant columns (requires running MySQL stack).
$ErrorActionPreference = "Stop"
Push-Location (Join-Path $PSScriptRoot ".." "school_erp_server")
try {
  New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot ".." "reports") | Out-Null
  dart run tool/db_audit.dart | Tee-Object -FilePath (Join-Path $PSScriptRoot ".." "reports" "db-audit.json")
} finally {
  Pop-Location
}
