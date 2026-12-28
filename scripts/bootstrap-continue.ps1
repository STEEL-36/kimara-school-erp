#Requires -Version 5.1
# Resume / complete setup without re-running long winget installs when tools already exist.
param([switch]$WithDocker)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ServerDir = Join-Path $RootDir 'school_erp_server'
$AppDir = Join-Path $RootDir 'school_erp_app'
$FlutterBin = Join-Path $env:LOCALAPPDATA 'flutter\bin'
$GitExe = 'C:\Program Files\Git\bin\git.exe'

function Write-Step([string]$Message) { Write-Host "==> $Message" -ForegroundColor Cyan }

function Add-UserPathEntry([string]$Directory) {
    if (-not (Test-Path $Directory)) { return }
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ($userPath -split ';' | Where-Object { $_ -eq $Directory }) { return }
    $newPath = if ([string]::IsNullOrWhiteSpace($userPath)) { $Directory } else { "$Directory;$userPath" }
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    $env:Path = "$Directory;$env:Path"
    Write-Step "PATH + $Directory"
}

Write-Step 'Continuing school_erp setup'

if (Test-Path $GitExe) { Add-UserPathEntry (Split-Path $GitExe) }
if (Test-Path (Join-Path $FlutterBin 'flutter.bat')) { Add-UserPathEntry $FlutterBin }

$pubBin = Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin'
Add-UserPathEntry $pubBin

if (-not (Test-Path (Join-Path $FlutterBin 'flutter.bat'))) {
    Write-Step 'Flutter missing — run: powershell -File scripts\bootstrap.ps1 -SkipDocker'
    exit 1
}

$DartExe = Join-Path (Split-Path $FlutterBin) 'bin\cache\dart-sdk\bin\dart.exe'
if (-not (Test-Path $DartExe)) { $DartExe = Join-Path $FlutterBin 'dart.bat' }

Push-Location (Split-Path $FlutterBin)
try {
    & "$FlutterBin\flutter.bat" --version 2>$null
} finally { Pop-Location }

Write-Step 'Activating Serverpod CLI'
& $DartExe pub global activate serverpod_cli

if (-not (Test-Path (Join-Path $ServerDir '.env'))) {
    Copy-Item (Join-Path $ServerDir '.env.example') (Join-Path $ServerDir '.env')
}

Push-Location $ServerDir
try {
    & $DartExe pub get
    $serverpod = Join-Path $pubBin 'serverpod.bat'
    if (Test-Path $serverpod) { & $serverpod generate } else { Write-Warning 'serverpod CLI not found; skip generate' }
} finally { Pop-Location }

Push-Location $AppDir
try { & "$FlutterBin\flutter.bat" pub get } finally { Pop-Location }

if ($WithDocker) {
    $docker = Get-Command docker -ErrorAction SilentlyContinue
    if ($docker) {
        Push-Location $RootDir
        try { docker compose up -d mysql redis } finally { Pop-Location }
    } else {
        Write-Warning 'Docker not in PATH. Install Docker Desktop, then: docker compose up -d mysql redis'
    }
}

Write-Host 'Continue script done.' -ForegroundColor Green
