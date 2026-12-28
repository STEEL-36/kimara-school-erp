#Requires -Version 5.1
# Build Flutter web locally (fast) and copy into the running nginx container.
# Avoids the 15–30 min Docker flutter build that often hangs Docker Desktop.
$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$AppDir = Join-Path $RootDir 'school_erp_app'
$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
$DockerDesktop = 'C:\Program Files\Docker\Docker\Docker Desktop.exe'

if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

function Test-DockerEngine {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'SilentlyContinue'
    try { $null = cmd /c "docker info >nul 2>nul"; return $LASTEXITCODE -eq 0 }
    finally { $ErrorActionPreference = $prev }
}

if (-not (Test-DockerEngine)) {
    if (Test-Path $DockerDesktop) {
        Write-Host '==> Starting Docker Desktop...' -ForegroundColor Cyan
        Start-Process $DockerDesktop | Out-Null
    }
    for ($i = 1; $i -le 60; $i++) {
        if (Test-DockerEngine) { break }
        Write-Host "==> Waiting for Docker ($i/60)..."
        Start-Sleep -Seconds 5
    }
    if (-not (Test-DockerEngine)) { throw 'Docker engine not ready. Open Docker Desktop manually.' }
}

Write-Host '==> Building Flutter web locally...' -ForegroundColor Cyan
Push-Location $AppDir
try {
    flutter pub get | Out-Null
    flutter gen-l10n | Out-Null
    flutter build web --release --dart-define=API_BASE_URL=
    if ($LASTEXITCODE -ne 0) { throw 'flutter build web failed' }
} finally {
    Pop-Location
}

Write-Host '==> Ensuring stack containers are up...' -ForegroundColor Cyan
Set-Location $RootDir
docker compose up -d mysql redis server flutter_web | Out-Null

$webBuild = Join-Path $AppDir 'build\web'
if (-not (Test-Path $webBuild)) { throw "Missing $webBuild" }

Write-Host '==> Copying build into school_erp_flutter_web...' -ForegroundColor Cyan
docker exec school_erp_flutter_web sh -c 'rm -rf /usr/share/nginx/html/*' 2>$null
docker cp "$webBuild\." school_erp_flutter_web:/usr/share/nginx/html/
if ($LASTEXITCODE -ne 0) { throw 'docker cp failed' }

docker compose restart flutter_web | Out-Null
Write-Host ''
Write-Host 'Web deployed with latest UI:' -ForegroundColor Green
Write-Host '  http://localhost:8090'
Write-Host 'Hard refresh: Ctrl+Shift+R'
