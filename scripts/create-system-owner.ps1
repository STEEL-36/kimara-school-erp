#Requires -Version 5.1
# Create Platform System Owner (superAdmin) in MySQL.
param(
    [string]$Email = 'owner@kimara.tz',
    [string]$Password = 'PlatformAdmin1!',
    [string]$FullName = 'Platform System Owner',
    [string]$UserId = 'owner-001'
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ServerDir = Join-Path $RootDir 'school_erp_server'
$EnvFile = Join-Path $ServerDir '.env'

if (Test-Path $EnvFile) {
    Get-Content $EnvFile | ForEach-Object {
        if ($_ -match '^\s*([^#=]+)=(.*)$') {
            Set-Variable -Name $Matches[1].Trim() -Value $Matches[2].Trim() -Scope Script
        }
    }
}

$DB_NAME = if ($DB_NAME) { $DB_NAME } else { 'school_erp' }
$DB_USER = if ($DB_USER) { $DB_USER } else { 'school_erp_user' }
$DB_PASS = if ($DB_PASS) { $DB_PASS } else { 'school_erp_pass' }

$DartExe = Join-Path $env:LOCALAPPDATA 'flutter\bin\cache\dart-sdk\bin\dart.exe'
if (-not (Test-Path $DartExe)) { $DartExe = 'dart' }

$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

Write-Host '==> Generating bcrypt hash...'
Push-Location $ServerDir
try {
    $Hash = & $DartExe run tool/hash_password.dart $Password
} finally {
    Pop-Location
}

$EmailSql = $Email.Replace("'", "''")
$NameSql = $FullName.Replace("'", "''")
$HashSql = $Hash.Replace("'", "''")

$sql = @"
USE ${DB_NAME};

SET @user_id = '${UserId}';
SET @email = '${EmailSql}';
SET @password_hash = '${HashSql}';
SET @full_name = '${NameSql}';

INSERT INTO users (id, email, password_hash, full_name, is_active, created_at, updated_at)
VALUES (@user_id, @email, @password_hash, @full_name, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE email = VALUES(email), password_hash = VALUES(password_hash), full_name = VALUES(full_name), updated_at = NOW();

INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), @user_id, r.id, NOW()
FROM roles r
WHERE r.code = 'superAdmin'
ON DUPLICATE KEY UPDATE user_id = user_id;
"@

Write-Host "==> Writing user to MySQL..."
Push-Location $RootDir
try {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $stderr = Join-Path $env:TEMP 'create-owner.err'
    $sql | docker compose exec -T mysql mysql -u $DB_USER "-p$DB_PASS" $DB_NAME 2> $stderr
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    if ($code -ne 0) {
        $msg = if (Test-Path $stderr) { Get-Content $stderr -Raw } else { 'MySQL insert failed' }
        Remove-Item $stderr -Force -ErrorAction SilentlyContinue
        throw $msg
    }
    Remove-Item $stderr -Force -ErrorAction SilentlyContinue
} finally {
    Pop-Location
}

Write-Host ''
Write-Host 'System owner created.'
Write-Host "  Email:    $Email"
Write-Host '  Role:     superAdmin (System Owner)'
Write-Host '  Login at: http://127.0.0.1:7357'
