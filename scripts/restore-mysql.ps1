# Restore school_erp MySQL database from a SQL dump.
param(
  [Parameter(Mandatory = $true)]
  [string]$BackupFile,
  [string]$ContainerName = "school_erp_mysql",
  [string]$Database = "school_erp",
  [string]$DbUser = "root",
  [string]$DbPassword = "root"
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $BackupFile)) {
  throw "Backup file not found: $BackupFile"
}

Write-Host "Restoring $Database from $BackupFile ..."
Get-Content $BackupFile | docker exec -i $ContainerName mysql "--user=$DbUser" "--password=$DbPassword" $Database
Write-Host "Restore complete. Verify with: docker exec $ContainerName mysql --user=$DbUser --password=$DbPassword -e ""SELECT COUNT(*) FROM students;"" $Database"
