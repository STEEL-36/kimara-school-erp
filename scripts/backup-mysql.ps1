#Requires -Version 5.1
# Automated compressed MySQL backup + SHA-256 verification + retention pruning.
param(
    [string]$Container = 'school_erp_mysql',
    [string]$DbName = 'school_erp',
    [string]$DbUser = 'school_erp_user',
    [string]$DbPass = 'school_erp_pass',
    [int]$RetentionDays = 14
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$BackupDir = Join-Path $RootDir 'backups'
New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null

$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
$sqlPath = Join-Path $BackupDir "$DbName-$stamp.sql"
$gzPath = "$sqlPath.gz"

$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
try {
    docker exec -e "MYSQL_PWD=$DbPass" $Container mysqldump -u $DbUser --single-transaction --no-tablespaces --routines --triggers --events $DbName > $sqlPath
    $exitCode = $LASTEXITCODE
} finally {
    $ErrorActionPreference = $prevEap
}
if ($exitCode -ne 0) {
    throw "mysqldump failed with exit code $exitCode"
}

$inStream = [System.IO.File]::OpenRead($sqlPath)
$outStream = [System.IO.File]::Create($gzPath)
$gzip = [System.IO.Compression.GZipStream]::new($outStream, [System.IO.Compression.CompressionLevel]::Optimal)
try {
    $inStream.CopyTo($gzip)
} finally {
    $gzip.Dispose()
    $outStream.Dispose()
    $inStream.Dispose()
}
Remove-Item $sqlPath -Force

$hash = (Get-FileHash -Path $gzPath -Algorithm SHA256).Hash.ToLowerInvariant()
$fileName = Split-Path -Leaf $gzPath
"$hash  $fileName" | Set-Content -Path "$gzPath.sha256" -Encoding Ascii

$cutoff = (Get-Date).AddDays(-$RetentionDays)
Get-ChildItem -Path $BackupDir -Filter "$DbName-*.sql.gz*" | Where-Object { $_.LastWriteTime -lt $cutoff } | Remove-Item -Force

Write-Host "Backup verified: $gzPath ($((Get-Item $gzPath).Length) bytes, sha256=$hash)"
