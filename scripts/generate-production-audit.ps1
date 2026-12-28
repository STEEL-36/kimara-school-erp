# Summarize validation outputs into reports/ directory.
$ErrorActionPreference = "Stop"
$root = Join-Path $PSScriptRoot ".."
$reports = Join-Path $root "reports"
New-Item -ItemType Directory -Force -Path $reports | Out-Null

Push-Location (Join-Path $root "school_erp_server")
try {
  dart test test/e2e test/rbac_matrix_test.dart test/tenant_isolation_e2e_test.dart test/api_validation_test.dart 2>&1 |
    Tee-Object -FilePath (Join-Path $reports "e2e-results.txt")
} finally {
  Pop-Location
}

Copy-Item (Join-Path $root "docs\PRODUCTION_READINESS_AUDIT.md") (Join-Path $reports "production-readiness-audit.md") -Force
Write-Host "Reports written to $reports"
