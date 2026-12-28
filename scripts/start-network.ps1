#Requires -Version 5.1
# Start School ERP on your LAN (phones/tablets/other PCs on same Wi-Fi/Ethernet).
# Run PowerShell as Administrator if firewall rules fail.
param([switch]$SkipFirewall)

$ErrorActionPreference = 'Stop'
$RootDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $RootDir

$DockerBin = 'C:\Program Files\Docker\Docker\resources\bin'
$DockerDesktop = 'C:\Program Files\Docker\Docker\Docker Desktop.exe'
if (Test-Path $DockerBin) { $env:Path = "$DockerBin;$env:Path" }

function Test-DockerEngine {
    docker info 2>$null | Out-Null
    return $LASTEXITCODE -eq 0
}

if (-not (Test-DockerEngine)) {
    if (Test-Path $DockerDesktop) {
        Write-Host '==> Starting Docker Desktop...' -ForegroundColor Cyan
        Start-Process $DockerDesktop | Out-Null
    }
    for ($i = 1; $i -le 80; $i++) {
        if (Test-DockerEngine) { break }
        Start-Sleep -Seconds 3
        if ($i -eq 80) { throw 'Docker Desktop did not start. Open it manually and retry.' }
    }
}

$lanIps = @(
    Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object {
        $_.IPAddress -match '^(192\.168\.|10\.|172\.(1[6-9]|2[0-9]|3[01])\.)' -and
        $_.InterfaceAlias -notmatch 'WSL|Hyper-V|Default Switch|Loopback'
    } |
    Select-Object -ExpandProperty IPAddress -Unique
)
if ($lanIps.Count -eq 0) { throw 'No LAN IP found. Connect this PC to Wi-Fi or Ethernet.' }
$lanIp = $lanIps[0]

$corsBase = 'http://localhost:7357,http://localhost:8081,http://localhost:8090,http://127.0.0.1:7357,http://127.0.0.1:8081,http://127.0.0.1:8090'
$lanOrigins = foreach ($ip in $lanIps) {
    "http://${ip}:8090", "http://${ip}:8080", "http://${ip}:8081", "http://${ip}:7357"
}
$env:CORS_ALLOWED_ORIGINS = ($corsBase + ',' + ($lanOrigins -join ','))

if (-not $SkipFirewall) {
    foreach ($port in 8090, 8080) {
        $ruleName = "School ERP port $port"
        $existing = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
        if (-not $existing) {
            try {
                New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -Action Allow -Protocol TCP -LocalPort $port | Out-Null
                Write-Host "==> Firewall: allowed inbound TCP $port" -ForegroundColor Green
            } catch {
                Write-Host "==> Could not add firewall rule for port $port (run as Administrator):" -ForegroundColor Yellow
                Write-Host "    netsh advfirewall firewall add rule name=`"$ruleName`" dir=in action=allow protocol=TCP localport=$port"
            }
        }
    }
}

Write-Host '==> Starting Docker stack (LAN mode)...' -ForegroundColor Cyan
docker compose up -d mysql redis server flutter_web
if ($LASTEXITCODE -ne 0) { throw 'docker compose failed' }

Write-Host '==> Waiting for API...' -ForegroundColor Cyan
for ($i = 1; $i -le 40; $i++) {
    try {
        $r = Invoke-WebRequest -Uri "http://127.0.0.1:8090/health/live" -UseBasicParsing -TimeoutSec 3
        if ($r.StatusCode -eq 200) { break }
    } catch { }
    Start-Sleep -Seconds 2
    if ($i -eq 40) { throw 'API did not become healthy on port 8090' }
}

$webUrl = "http://${lanIp}:8090"

Write-Host ''
Write-Host 'School ERP is on your network:' -ForegroundColor Green
Write-Host "  This PC:     http://localhost:8090"
Write-Host "  LAN (share): $webUrl"
Write-Host "  Login:       $webUrl/login"
Write-Host ''
Write-Host 'Platform owner: owner@kimara.tz / PlatformAdmin1!'
Write-Host ''
Write-Host 'Other devices must be on the same Wi-Fi/LAN. Use the LAN URL above in their browser.'
