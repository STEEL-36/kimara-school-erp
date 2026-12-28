#Requires -Version 5.1
<#
.SYNOPSIS
  Install toolchain and project dependencies for School ERP on Windows 11.

.DESCRIPTION
  Installs (via winget when missing): Git, Docker Desktop.
  Installs Flutter SDK (zip) to %LOCALAPPDATA%\flutter and prepends to user PATH.
  Runs dart/flutter pub get, activates Serverpod CLI, starts MySQL+Redis via Docker.

.PARAMETER SkipDocker
  Skip Docker Desktop install and docker compose up.

.PARAMETER SkipFlutterDownload
  Only use Flutter if already on PATH (do not download SDK).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\scripts\bootstrap.ps1
#>
param(
    [switch]$SkipDocker,
    [switch]$SkipFlutterDownload
)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$ServerDir = Join-Path $RootDir 'school_erp_server'
$AppDir = Join-Path $RootDir 'school_erp_app'
$FlutterRoot = Join-Path $env:LOCALAPPDATA 'flutter'
$FlutterBin = Join-Path $FlutterRoot 'bin'

function Write-Step([string]$Message) {
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Test-Command([string]$Name) {
    $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Ensure-WingetPackage {
    param(
        [string]$Id,
        [string]$DisplayName
    )
    if ($Id -eq 'Git.Git' -and (Test-Path 'C:\Program Files\Git\bin\git.exe')) {
        Add-UserPathEntry 'C:\Program Files\Git\bin'
        Write-Step 'Git already installed'
        return
    }
    if (Test-Command $DisplayName.ToLower()) {
        Write-Step "$DisplayName already available"
        return
    }
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw "winget not found. Install App Installer from Microsoft Store, then re-run."
    }
    Write-Step "Installing $DisplayName ($Id) via winget (may take several minutes)"
    # Use winget source only to avoid interactive Microsoft Store agreement prompts.
    & winget source update 2>$null | Out-Null
    & winget install -e --id $Id --source winget --accept-package-agreements --accept-source-agreements --disable-interactivity
    if ($LASTEXITCODE -gt 1) {
        throw "winget install failed for $Id (exit $LASTEXITCODE)"
    }
}

function Add-UserPathEntry([string]$Directory) {
    if (-not (Test-Path $Directory)) { return }
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ($userPath -split ';' | Where-Object { $_ -eq $Directory }) { return }
    $newPath = if ([string]::IsNullOrWhiteSpace($userPath)) { $Directory } else { "$Directory;$userPath" }
    [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    $env:Path = "$Directory;$env:Path"
    Write-Step "Added to user PATH: $Directory"
}

function Ensure-FlutterSdk {
    if (Test-Command flutter) {
        Write-Step "Flutter already on PATH"
        return
    }
    if ($SkipFlutterDownload) {
        throw "Flutter not on PATH. Remove -SkipFlutterDownload or install Flutter manually."
    }
    if (-not (Test-Path (Join-Path $FlutterBin 'flutter.bat'))) {
        Write-Step "Downloading Flutter stable SDK to $FlutterRoot"
        $releases = Invoke-RestMethod -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json'
        $stableHash = $releases.current_release.stable
        $archive = $releases.releases | Where-Object { $_.hash -eq $stableHash } | Select-Object -First 1
        if (-not $archive) { throw 'Could not resolve stable Flutter release from releases_windows.json' }
        $zipName = $archive.archive
        if ($zipName -match '^https?://') {
            $zipUrl = $zipName
        } elseif ($zipName -match '[\\/]') {
            $zipUrl = "https://storage.googleapis.com/flutter_infra_release/releases/$zipName"
        } else {
            $zipUrl = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/$zipName"
        }
        $zipPath = Join-Path $env:TEMP (Split-Path $zipName -Leaf)
        Write-Step "Downloading $zipUrl"
        Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath -UseBasicParsing
        if (Test-Path $FlutterRoot) { Remove-Item -Recurse -Force $FlutterRoot }
        New-Item -ItemType Directory -Path (Split-Path $FlutterRoot) -Force | Out-Null
        Expand-Archive -Path $zipPath -DestinationPath (Split-Path $FlutterRoot) -Force
        Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
    }
    Add-UserPathEntry $FlutterBin
    if (-not (Test-Command flutter)) {
        throw "Flutter install failed; expected $FlutterBin\flutter.bat"
    }
}

function Ensure-ServerpodCli {
    if (-not (Test-Command dart)) {
        throw 'Dart not found. Flutter SDK should provide dart on PATH.'
    }
    $pubCacheBin = Join-Path (if ($env:PUB_CACHE) { $env:PUB_CACHE } else { Join-Path $env:LOCALAPPDATA 'Pub\Cache' }) 'bin'
    Add-UserPathEntry $pubCacheBin
    Write-Step 'Activating Serverpod CLI'
    & dart pub global activate serverpod_cli
    if (-not (Test-Command serverpod)) {
        Write-Warning 'serverpod not on PATH yet; open a new terminal or run: dart pub global activate serverpod_cli'
    }
}

Write-Step 'school_erp Windows bootstrap'

Ensure-WingetPackage -Id 'Git.Git' -DisplayName 'git'

if (-not $SkipDocker) {
    Ensure-WingetPackage -Id 'Docker.DockerDesktop' -DisplayName 'docker'
}

Ensure-FlutterSdk

Write-Step 'Running flutter doctor (first run may download artifacts)'
& flutter doctor

Ensure-ServerpodCli

if (-not (Test-Path (Join-Path $ServerDir '.env'))) {
    Copy-Item (Join-Path $ServerDir '.env.example') (Join-Path $ServerDir '.env')
    Write-Step 'Created school_erp_server/.env from .env.example'
}

Write-Step 'Installing backend dependencies'
Push-Location $ServerDir
try {
    & dart pub get
    if (Test-Command serverpod) {
        & serverpod generate
    } else {
        Write-Warning 'Skipped serverpod generate (CLI not on PATH in this session)'
    }
} finally { Pop-Location }

Write-Step 'Installing frontend dependencies'
Push-Location $AppDir
try { & flutter pub get } finally { Pop-Location }

if (-not $SkipDocker) {
    if (Test-Command docker) {
        Write-Step 'Starting MySQL + Redis (docker compose)'
        Push-Location $RootDir
        try { & docker compose up -d mysql redis } finally { Pop-Location }
    } else {
        Write-Warning @'
Docker is not available in this shell yet.
After Docker Desktop finishes installing: sign in, ensure WSL2/backend is running,
then run: docker compose up -d mysql redis
'@
    }
}

Write-Host ''
Write-Host 'Bootstrap finished.' -ForegroundColor Green
Write-Host @'

Next steps (new terminal recommended so PATH updates apply):
  1) docker compose up -d mysql redis    (if not already running)
  2) cd school_erp_server && dart run bin/main.dart
  3) cd school_erp_app && flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8080

Or use Git Bash: ./scripts/dev.sh --docker

'@
