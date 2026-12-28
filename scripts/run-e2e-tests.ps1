# Run server E2E / validation test suite (in-memory fixtures).
param(
  [string]$ServerDir = "school_erp_server"
)

$ErrorActionPreference = "Stop"
Push-Location (Join-Path $PSScriptRoot ".." $ServerDir)
try {
  Write-Host "Running E2E and validation tests..."
  dart test test/e2e test/rbac_matrix_test.dart test/tenant_isolation_e2e_test.dart test/api_validation_test.dart --reporter expanded
} finally {
  Pop-Location
}
