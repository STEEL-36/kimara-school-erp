#Requires -Version 5.1
# Create demo school + one login account per ERP role in MySQL (Docker).
param(
    [string]$SchoolId = 'sch-1',
    [string]$SchoolName = 'KIMARA ISLAMIC CENTRE',
    [string]$Password = 'DemoPass1!',
    [string]$EmailDomain = 'demo.school.tz'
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

function Escape-Sql([string]$s) { return $s.Replace("'", "''") }

# All ErpRole codes (school_erp_server/lib/src/models/erp_role.dart)
$allRoles = @(
    @{ Code = 'superAdmin'; Name = 'Super Admin' },
    @{ Code = 'administration'; Name = 'Administration' },
    @{ Code = 'academicMaster'; Name = 'Academic Master' },
    @{ Code = 'academicMasterLower'; Name = 'Academic Master (Lower)' },
    @{ Code = 'academicMasterSecondary'; Name = 'Academic Master (Secondary)' },
    @{ Code = 'academicStaff'; Name = 'Academic Staff' },
    @{ Code = 'accountsStaff'; Name = 'Accounts / Finance' },
    @{ Code = 'teacher'; Name = 'Teacher' },
    @{ Code = 'teacherLower'; Name = 'Teacher (Lower)' },
    @{ Code = 'teacherSecondary'; Name = 'Teacher (Secondary)' },
    @{ Code = 'classTeacher'; Name = 'Class Teacher' },
    @{ Code = 'subjectTeacher'; Name = 'Subject Teacher' },
    @{ Code = 'boardingGuardian'; Name = 'Matron / Patron' },
    @{ Code = 'headBoarding'; Name = 'Head Matron / Patron' },
    @{ Code = 'securityOfficer'; Name = 'Security Officer' },
    @{ Code = 'headSecurity'; Name = 'Head Security' },
    @{ Code = 'securityGuard'; Name = 'Security Guard' },
    @{ Code = 'schoolDoctor'; Name = 'School Doctor' },
    @{ Code = 'schoolNurse'; Name = 'School Nurse' },
    @{ Code = 'healthOfficer'; Name = 'Health Officer' },
    @{ Code = 'headChef'; Name = 'Head Chef' },
    @{ Code = 'kitchenStaff'; Name = 'Kitchen Staff' },
    @{ Code = 'headDriver'; Name = 'Head Driver' },
    @{ Code = 'hrStaff'; Name = 'HR Officer' },
    @{ Code = 'driver'; Name = 'Driver' },
    @{ Code = 'disciplineOfficer'; Name = 'Discipline Officer' },
    @{ Code = 'schoolSecretary'; Name = 'School Secretary' },
    @{ Code = 'printingOfficer'; Name = 'Printing Officer' },
    @{ Code = 'institutionDirector'; Name = 'Institution Director' },
    @{ Code = 'schoolDirector'; Name = 'School Director' },
    @{ Code = 'headmaster'; Name = 'Headmaster' },
    @{ Code = 'headmasterLower'; Name = 'Headmaster (Lower)' },
    @{ Code = 'headmasterSecondary'; Name = 'Headmaster (Secondary)' },
    @{ Code = 'parent'; Name = 'Parent' }
)

$accounts = foreach ($role in $allRoles) {
    @{
        Id = "demo-$($role.Code)"
        Email = "$($role.Code)@$EmailDomain"
        Name = "Demo $($role.Name)"
        Roles = @($role.Code)
    }
}

Write-Host '==> Generating bcrypt hash...'
Push-Location $ServerDir
try {
    $Hash = & $DartExe run tool/hash_password.dart $Password
} finally {
    Pop-Location
}

$HashSql = Escape-Sql $Hash
$SchoolNameSql = Escape-Sql $SchoolName
$DomainSql = Escape-Sql $EmailDomain

$roleRows = ($allRoles | ForEach-Object {
    $code = Escape-Sql $_.Code
    $name = Escape-Sql $_.Name
    "(UUID(), '$code', '$name')"
}) -join ",`n  "

$sql = @"
USE ${DB_NAME};

INSERT INTO roles (id, code, name) VALUES
  $roleRows
ON DUPLICATE KEY UPDATE name = VALUES(name);

INSERT INTO schools (
  id, code, name, short_name, registration_number, region, district, ward,
  phone, email, address, structure_type, status, is_active, created_at, updated_at
) VALUES (
  '${SchoolId}', 'MAIN', '${SchoolNameSql}', '${SchoolNameSql}', '', 'Dar es Salaam', 'Kinondoni', '',
  '', 'superAdmin@${DomainSql}', '', 'PRE_PRIMARY_TO_A_LEVEL', 'ACTIVE', 1, NOW(), NOW()
) ON DUPLICATE KEY UPDATE name = VALUES(name), updated_at = NOW();

"@

foreach ($acct in $accounts) {
    $id = Escape-Sql $acct.Id
    $email = Escape-Sql $acct.Email
    $name = Escape-Sql $acct.Name
    $sql += @"

INSERT INTO users (id, email, password_hash, full_name, is_active, created_at, updated_at)
VALUES ('$id', '$email', '$HashSql', '$name', 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE email = VALUES(email), password_hash = VALUES(password_hash), full_name = VALUES(full_name), updated_at = NOW();

INSERT INTO user_school_memberships (user_id, school_id, status)
VALUES ('$id', '${SchoolId}', 'ACTIVE')
ON DUPLICATE KEY UPDATE status = 'ACTIVE';

"@
    foreach ($role in $acct.Roles) {
        $roleSql = Escape-Sql $role
        $sql += @"
INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), '$id', r.id, NOW()
FROM roles r
WHERE r.code = '$roleSql'
  AND NOT EXISTS (
    SELECT 1 FROM user_roles ur
    INNER JOIN roles rr ON rr.id = ur.role_id
    WHERE ur.user_id = '$id' AND rr.code = '$roleSql'
  );

"@
    }
    $allowedRoles = ($acct.Roles | ForEach-Object { "'$(Escape-Sql $_)'" }) -join ', '
    $sql += @"
DELETE ur FROM user_roles ur
INNER JOIN roles r ON r.id = ur.role_id
WHERE ur.user_id = '$id' AND r.code NOT IN ($allowedRoles);

DELETE FROM hr_employees WHERE user_id = '$id';

"@
}

# Secondary class & subject teachers — separate logins, same ERP role codes.
$extraUnitStaff = @(
    @{
        Id = 'demo-classTeacherSec'
        Email = "classTeacherSecondary@$EmailDomain"
        Name = 'Demo Class Teacher (Secondary)'
        Roles = @('classTeacher')
    },
    @{
        Id = 'demo-subjectTeacherSec'
        Email = "subjectTeacherSecondary@$EmailDomain"
        Name = 'Demo Subject Teacher (Secondary)'
        Roles = @('subjectTeacher')
    },
    @{
        Id = 'demo-academicStaffSec'
        Email = "academicStaffSecondary@$EmailDomain"
        Name = 'Demo Academic Staff (Secondary)'
        Roles = @('academicStaff')
    },
    @{
        Id = 'demo-disciplineOfficerSec'
        Email = "disciplineOfficerSecondary@$EmailDomain"
        Name = 'Demo Discipline Officer (Secondary)'
        Roles = @('disciplineOfficer')
    },
    @{
        Id = 'demo-schoolSecretarySec'
        Email = "schoolSecretarySecondary@$EmailDomain"
        Name = 'Demo School Secretary (Secondary)'
        Roles = @('schoolSecretary')
    },
    @{
        Id = 'demo-printingOfficerSec'
        Email = "printingOfficerSecondary@$EmailDomain"
        Name = 'Demo Printing Officer (Secondary)'
        Roles = @('printingOfficer')
    }
)

foreach ($acct in $extraUnitStaff) {
    $id = Escape-Sql $acct.Id
    $email = Escape-Sql $acct.Email
    $name = Escape-Sql $acct.Name
    $sql += @"

INSERT INTO users (id, email, password_hash, full_name, is_active, created_at, updated_at)
VALUES ('$id', '$email', '$HashSql', '$name', 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE email = VALUES(email), password_hash = VALUES(password_hash), full_name = VALUES(full_name), updated_at = NOW();

INSERT INTO user_school_memberships (user_id, school_id, status)
VALUES ('$id', '${SchoolId}', 'ACTIVE')
ON DUPLICATE KEY UPDATE status = 'ACTIVE';

"@
    foreach ($role in $acct.Roles) {
        $roleSql = Escape-Sql $role
        $sql += @"
INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), '$id', r.id, NOW()
FROM roles r
WHERE r.code = '$roleSql'
  AND NOT EXISTS (
    SELECT 1 FROM user_roles ur
    INNER JOIN roles rr ON rr.id = ur.role_id
    WHERE ur.user_id = '$id' AND rr.code = '$roleSql'
  );

"@
    }
    $allowedRoles = ($acct.Roles | ForEach-Object { "'$(Escape-Sql $_)'" }) -join ', '
    $sql += @"
DELETE ur FROM user_roles ur
INNER JOIN roles r ON r.id = ur.role_id
WHERE ur.user_id = '$id' AND r.code NOT IN ($allowedRoles);

DELETE FROM hr_employees WHERE user_id = '$id';

"@
}

$sql += @"

-- One academic unit per operational staff (Lower vs Secondary leadership & office staff).
DELETE FROM user_academic_unit_assignments WHERE user_id LIKE 'demo-%';

INSERT INTO user_academic_unit_assignments (user_id, academic_unit, status) VALUES
  ('demo-headmasterLower', 'LOWER', 'ACTIVE'),
  ('demo-academicMasterLower', 'LOWER', 'ACTIVE'),
  ('demo-academicStaff', 'LOWER', 'ACTIVE'),
  ('demo-teacherLower', 'LOWER', 'ACTIVE'),
  ('demo-classTeacher', 'LOWER', 'ACTIVE'),
  ('demo-subjectTeacher', 'LOWER', 'ACTIVE'),
  ('demo-disciplineOfficer', 'LOWER', 'ACTIVE'),
  ('demo-schoolSecretary', 'LOWER', 'ACTIVE'),
  ('demo-printingOfficer', 'LOWER', 'ACTIVE'),
  ('demo-headmasterSecondary', 'SECONDARY', 'ACTIVE'),
  ('demo-academicMasterSecondary', 'SECONDARY', 'ACTIVE'),
  ('demo-academicStaffSec', 'SECONDARY', 'ACTIVE'),
  ('demo-teacherSecondary', 'SECONDARY', 'ACTIVE'),
  ('demo-classTeacherSec', 'SECONDARY', 'ACTIVE'),
  ('demo-subjectTeacherSec', 'SECONDARY', 'ACTIVE'),
  ('demo-disciplineOfficerSec', 'SECONDARY', 'ACTIVE'),
  ('demo-schoolSecretarySec', 'SECONDARY', 'ACTIVE'),
  ('demo-printingOfficerSec', 'SECONDARY', 'ACTIVE');

"@

$sql += @"

-- Retire legacy duplicate finance demo alias (emp-acc seed user).
DELETE FROM hr_employees WHERE user_id = 'demo-accountsStaff';
DELETE ur FROM user_roles ur INNER JOIN roles r ON r.id = ur.role_id WHERE ur.user_id = 'demo-accountsStaff';
INSERT INTO user_roles (id, user_id, role_id, created_at)
SELECT UUID(), 'demo-accountsStaff', r.id, NOW()
FROM roles r
WHERE r.code = 'accountsStaff'
  AND NOT EXISTS (
    SELECT 1 FROM user_roles ur
    INNER JOIN roles rr ON rr.id = ur.role_id
    WHERE ur.user_id = 'demo-accountsStaff' AND rr.code = 'accountsStaff'
  );

"@

Write-Host "==> Writing $($accounts.Count) demo accounts to MySQL..."
Push-Location $RootDir
try {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $stderr = Join-Path $env:TEMP 'create-demo.err'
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
Write-Host "Demo accounts created ($($accounts.Count) roles, school: $SchoolName)."
Write-Host "  Password for all: $Password"
Write-Host ''
foreach ($acct in $accounts) {
    Write-Host ('  {0,-42} {1}' -f $acct.Email, ($acct.Roles -join ', '))
}
Write-Host ''
Write-Host 'Login: http://localhost:8090  (Docker) or http://localhost:7357  (host dev)'
