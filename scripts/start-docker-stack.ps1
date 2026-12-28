#Requires -Version 5.1
# Start Docker Desktop (if needed), then bring up MySQL + Redis + API + Web.
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
$DockerDesktop = 'C:\Program Files\Docker\Docker\Docker Desktop.exe'

if (Test-Path $DockerBin) {
    $env:Path = "$DockerBin;$env:Path"
}

function Test-DockerEngine {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'SilentlyContinue'
    try {
        $null = cmd /c "docker info >nul 2>nul"
        return $LASTEXITCODE -eq 0
    } finally {
        $ErrorActionPreference = $prev
    }
}

if (-not (Test-DockerEngine)) {
    if (Test-Path $DockerDesktop) {
        Write-Host '==> Starting Docker Desktop (first launch can take 2-5 minutes)...'
        Start-Process $DockerDesktop | Out-Null
    } else {
        throw 'Docker Desktop not found. Finish installation and sign in, then re-run.'
    }
    $max = 90
    for ($i = 1; $i -le $max; $i++) {
        if (Test-DockerEngine) { break }
        Write-Host "==> Waiting for Docker engine ($i/$max)..."
        Start-Sleep -Seconds 5
    }
    if (-not (Test-DockerEngine)) {
        throw 'Docker engine did not start. Open Docker Desktop manually, wait until it shows Running, then run this script again.'
    }
}

Write-Host '==> Docker engine ready'
& (Join-Path $RootDir 'scripts\start-all.ps1')
