# Full system validation — infrastructure + live API smoke tests.
param(
  [string]$ApiBase = "http://localhost:8080",
  [string]$WebBase = "http://localhost:8090",
  [string]$Email = "superadmin@demo.school.tz",
  [string]$Password = "DemoPass1!"
)

$ErrorActionPreference = "Continue"
$script:passed = 0
$script:failed = 0
$script:warned = 0

function Coalesce($primary, $fallback) {
  if ($null -ne $primary -and "$primary".Length -gt 0) { return $primary }
  return $fallback
}

function Record($name, $status, $detail) {
  switch ($status) {
    "PASS" { $script:passed++; Write-Host "[PASS] $name - $detail" -ForegroundColor Green }
    "FAIL" { $script:failed++; Write-Host "[FAIL] $name - $detail" -ForegroundColor Red }
    "WARN" { $script:warned++; Write-Host "[WARN] $name - $detail" -ForegroundColor Yellow }
  }
}

function Invoke-Api {
  param(
    [string]$Method = "GET",
    [string]$Path,
    [string]$Token,
    [object]$Body
  )
  $uri = "$ApiBase$Path"
  $headers = @{}
  if ($Token) { $headers["Authorization"] = "Bearer $Token" }
  $params = @{ Uri = $uri; Method = $Method; TimeoutSec = 20; Headers = $headers }
  if ($Body) {
    $params["Body"] = ($Body | ConvertTo-Json -Compress)
    $params["ContentType"] = "application/json"
  }
  try {
    $resp = Invoke-WebRequest @params -UseBasicParsing
    $json = $null
    if ($resp.Content) {
      try { $json = $resp.Content | ConvertFrom-Json } catch {}
    }
    return @{ Ok = $true; Status = $resp.StatusCode; Json = $json; Raw = $resp.Content }
  } catch {
    $status = $null
    $json = $null
    $raw = $null
    if ($_.Exception.Response) {
      $status = [int]$_.Exception.Response.StatusCode
      try {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $raw = $reader.ReadToEnd()
        $reader.Close()
        if ($raw) { try { $json = $raw | ConvertFrom-Json } catch {} }
      } catch {}
    }
    return @{ Ok = $false; Status = $status; Json = $json; Raw = $raw; Error = $_.Exception.Message }
  }
}

Write-Host ""
Write-Host "========== SCHOOL ERP - FULL SYSTEM VALIDATION ==========" -ForegroundColor Cyan
Write-Host ""

$containers = docker ps --filter name=school_erp --format "{{.Names}}|{{.Status}}" 2>$null
foreach ($name in @("school_erp_server", "school_erp_mysql", "school_erp_flutter_web", "school_erp_redis")) {
  $line = $containers | Where-Object { $_ -like "$name|*" } | Select-Object -First 1
  if ($line) { Record "container:$name" "PASS" $line.Split("|")[1] } else { Record "container:$name" "FAIL" "not running" }
}

foreach ($path in @("/health/live", "/health/ready", "/health")) {
  $r = Invoke-Api -Path $path
  if ($r.Ok -and $r.Status -eq 200) {
    Record "api:$path" "PASS" $r.Json.status
  } else {
    Record "api:$path" "FAIL" (Coalesce $r.Error "HTTP $($r.Status)")
  }
}

try {
  $web = Invoke-WebRequest "$WebBase/" -UseBasicParsing -TimeoutSec 15
  Record "web:index" "PASS" "HTTP $($web.StatusCode)"
} catch {
  Record "web:index" "FAIL" $_.Exception.Message
}

try {
  $wh = Invoke-RestMethod "$WebBase/health/live" -TimeoutSec 10
  Record "web:health-proxy" "PASS" $wh.status
} catch {
  Record "web:health-proxy" "FAIL" $_.Exception.Message
}

try {
  $metrics = Invoke-WebRequest "$ApiBase/metrics" -UseBasicParsing -TimeoutSec 3
  Record "api:metrics" "PASS" "HTTP $($metrics.StatusCode)"
} catch {
  Record "api:metrics" "WARN" "timeout or unavailable (non-blocking)"
}

$ownerPasswords = @($Password, "PlatformAdmin1!")

$login = Invoke-Api -Method POST -Path "/api/v1/auth/login" -Body @{ email = $Email; password = $Password }
$token = $null
$refresh = $null
$schoolId = $null
if ($login.Ok -and $login.Json.accessToken) {
  $token = $login.Json.accessToken
  $refresh = $login.Json.refreshToken
  $schoolId = $login.Json.activeSchoolId
  Record "auth:login-superadmin" "PASS" "school=$schoolId role=$($login.Json.activeRole)"
} else {
  $err = Coalesce $login.Json.error (Coalesce $login.Error "no token")
  Record "auth:login-superadmin" "FAIL" $err
}

if ($token) {
  $policy = Invoke-Api -Path "/api/v1/auth/password-policy" -Token $token
  if ($policy.Ok) { Record "auth:password-policy" "PASS" "minLength=$($policy.Json.minLength)" } else { Record "auth:password-policy" "FAIL" $policy.Error }
  $refreshRes = Invoke-Api -Method POST -Path "/api/v1/auth/refresh" -Body @{ refreshToken = $refresh }
  if ($refreshRes.Ok -and $refreshRes.Json.accessToken) { Record "auth:refresh" "PASS" "token rotated" } else { Record "auth:refresh" "FAIL" (Coalesce $refreshRes.Json.error $refreshRes.Error) }
}

$ownerLogin = $null
foreach ($pw in $ownerPasswords) {
  $tryOwner = Invoke-Api -Method POST -Path "/api/v1/auth/login" -Body @{ email = "owner@kimara.tz"; password = $pw }
  if ($tryOwner.Ok) { $ownerLogin = $tryOwner; break }
}
if ($ownerLogin -and $ownerLogin.Ok) { Record "auth:login-owner" "PASS" "ok" } else { Record "auth:login-owner" "WARN" "check owner password in DB" }

$adminLogin = Invoke-Api -Method POST -Path "/api/v1/auth/login" -Body @{ email = "administration@demo.school.tz"; password = $Password }
if ($adminLogin.Ok) {
  Record "auth:login-admin" "PASS" "ok"
  if (-not $schoolToken -or -not $schoolId) {
    $schoolToken = $adminLogin.Json.accessToken
    $schoolId = $adminLogin.Json.activeSchoolId
  }
} else { Record "auth:login-admin" "FAIL" (Coalesce $adminLogin.Json.error $adminLogin.Error) }

$schools = $null
if ($token) {
  $schools = Invoke-Api -Path "/api/v1/system/schools" -Token $token
  if ($schools.Ok -and $schools.Json.items) {
    $count = @($schools.Json.items).Count
    Record "platform:schools-list" "PASS" "$count school(s)"
    $sid = $schools.Json.items[0].id
    if (-not $schoolId) { $schoolId = $sid }
    if ($sid) {
      foreach ($check in @(
        @{ Name = "platform:school-detail"; Path = "/api/v1/system/schools/$sid" },
        @{ Name = "platform:school-classes"; Path = "/api/v1/system/schools/$sid/classes" },
        @{ Name = "platform:school-modules"; Path = "/api/v1/system/schools/$sid/modules" }
      )) {
        $r = Invoke-Api -Path $check.Path -Token $token
        if ($r.Ok) { Record $check.Name "PASS" "HTTP $($r.Status)" } else { Record $check.Name "FAIL" (Coalesce $r.Json.error $r.Error) }
      }
      $analytics = Invoke-Api -Path "/api/v1/system/analytics" -Token $token
      if ($analytics.Ok) { Record "platform:analytics" "PASS" "ok" } else { Record "platform:analytics" "FAIL" (Coalesce $analytics.Json.error $analytics.Error) }
    }
  } else {
    Record "platform:schools-list" "FAIL" (Coalesce $schools.Json.error $schools.Error)
  }
  $structTypes = Invoke-Api -Path "/api/v1/system/structure-types" -Token $token
  if ($structTypes.Ok) { Record "platform:structure-types" "PASS" "$(@($structTypes.Json.items).Count) types" } else { Record "platform:structure-types" "FAIL" (Coalesce $structTypes.Json.error $structTypes.Error) }
}

$schoolToken = $token
$hrTest = Invoke-Api -Method POST -Path "/api/v1/auth/login" -Body @{ email = "hrStaff@demo.school.tz"; password = $Password }
if ($hrTest.Ok) {
  $schoolToken = $hrTest.Json.accessToken
  if ($hrTest.Json.activeSchoolId) { $schoolId = $hrTest.Json.activeSchoolId }
  Record "auth:login-hr" "PASS" "school=$schoolId"
} else {
  Record "auth:login-hr" "WARN" "kilunga@gmail.com - password may differ from demo"
}

if ($schoolToken -and $schoolId) {
  foreach ($check in @(
    @{ Name = "school:context"; Path = "/api/v1/schools/context" },
    @{ Name = "academics:students-list"; Path = "/api/v1/students?limit=5&offset=0" },
    @{ Name = "school:staff-list"; Path = "/api/v1/school/users" },
    @{ Name = "school:assignable-roles"; Path = "/api/v1/school/users/roles" },
    @{ Name = "finance:invoices"; Path = "/api/v1/finance/invoices?limit=5" },
    @{ Name = "finance:fee-structures"; Path = "/api/v1/finance/fee-structures" },
    @{ Name = "hr:employees"; Path = "/api/v1/hr/employees?limit=5" },
    @{ Name = "academics:attendance"; Path = "/api/v1/academics/attendance?limit=5" },
    @{ Name = "academics:timetable"; Path = "/api/v1/timetables" },
    @{ Name = "dashboard:admin"; Path = "/api/v1/dashboard/admin" },
    @{ Name = "settings:workflow-policy"; Path = "/api/v1/settings/workflow-policy" },
    @{ Name = "notifications:list"; Path = "/api/v1/notifications?limit=5" }
  )) {
    $r = Invoke-Api -Path $check.Path -Token $schoolToken
    if ($r.Ok) {
      Record $check.Name "PASS" "HTTP $($r.Status)"
    } elseif ($r.Status -eq 403) {
      Record $check.Name "WARN" "forbidden for current role"
    } else {
      Record $check.Name "FAIL" (Coalesce $r.Json.error (Coalesce $r.Error "HTTP $($r.Status)"))
    }
  }
} else {
  Record "school:module-suite" "WARN" "no school-scoped token available"
}

try {
  $dbOut = docker exec school_erp_mysql mysql -uschool_erp_user -pschool_erp_pass school_erp -N -e "SELECT CONCAT('schools=',COUNT(*)) FROM schools; SELECT CONCAT('users=',COUNT(*)) FROM users; SELECT CONCAT('students=',COUNT(*)) FROM students; SELECT CONCAT('hr=',COUNT(*)) FROM hr_employees;" 2>$null
  if ($dbOut) { Record "db:counts" "PASS" (($dbOut | Where-Object { $_ }) -join ' ') } else { Record "db:counts" "FAIL" "query failed" }
} catch {
  Record "db:counts" "FAIL" $_.Exception.Message
}

Write-Host ""
Write-Host "========== SUMMARY ==========" -ForegroundColor Cyan
Write-Host "PASS: $script:passed  FAIL: $script:failed  WARN: $script:warned"
if ($script:failed -gt 0) { exit 1 } else { exit 0 }
