#Requires -Version 5.1
# Apply school_erp_server SQL migrations via Docker MySQL (Windows).
param([switch]$IncludePayments)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$MigDir = Join-Path $RootDir 'school_erp_server\sql\migrations'
$EnvFile = Join-Path $RootDir 'school_erp_server\.env'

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

$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

function Invoke-MysqlFile([string]$SqlPath) {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $stderr = Join-Path $env:TEMP "mig-$([guid]::NewGuid().ToString('N')).err"
        Get-Content -Raw -LiteralPath $SqlPath |
            docker compose exec -T mysql mysql --force -u $DB_USER "-p$DB_PASS" $DB_NAME 2> $stderr
        $code = $LASTEXITCODE
        $text = if (Test-Path $stderr) { Get-Content $stderr -Raw } else { '' }
        Remove-Item $stderr -Force -ErrorAction SilentlyContinue
        return @{ Code = $code; Text = $text }
    } finally {
        $ErrorActionPreference = $prev
    }
}

# Schema + role/settings only. No demo users, schools, or mock business data.
$InitFiles = @(
    (Join-Path $RootDir 'school_erp_server\sql\init.sql'),
    (Join-Path $RootDir 'school_erp_server\sql\initdb\02-seed.sql'),
    (Join-Path $RootDir 'school_erp_server\sql\seed_catalog.sql')
)

Write-Host '==> Waiting for MySQL container...'
Push-Location $RootDir
try {
    for ($i = 1; $i -le 40; $i++) {
        $prev = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        docker compose exec -T mysql mysqladmin ping -h localhost -u $DB_USER "-p$DB_PASS" --silent 2>$null | Out-Null
        $ErrorActionPreference = $prev
        if ($LASTEXITCODE -eq 0) {
            Write-Host '    MySQL ready'
            break
        }
        Start-Sleep -Seconds 2
        if ($i -eq 40) { throw 'MySQL not reachable. Run: docker compose up -d mysql' }
    }

    Write-Host '==> Applying bootstrap SQL (init + seeds)'
    foreach ($init in $InitFiles) {
        if (-not (Test-Path $init)) { continue }
        Write-Host "    -> $(Split-Path $init -Leaf)"
        $result = Invoke-MysqlFile $init
        if ($result.Code -ne 0 -and $result.Text -notmatch 'ERROR (1060|1061|1050|1062)') {
            throw $result.Text
        }
    }

    Write-Host "==> Applying migrations from $MigDir"
    Get-ChildItem -Path $MigDir -Filter '*.sql' | Sort-Object Name | ForEach-Object {
        $base = $_.Name
        if ($base -eq '022_payment_transactions.sql' -and -not $IncludePayments) {
            Write-Host "    skip $base (use -IncludePayments to apply)"
            return
        }
        Write-Host "    -> $base"
        $result = Invoke-MysqlFile $_.FullName
        if ($result.Code -ne 0) {
            if ($result.Text -match 'ERROR (1060|1061|1050|1062)') {
                Write-Host '       (already applied — skipped)'
            } else {
                throw $result.Text
            }
        }
    }
} finally {
    Pop-Location
}

Write-Host '==> Migrations done.'
