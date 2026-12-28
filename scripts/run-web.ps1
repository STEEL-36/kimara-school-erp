# Build and serve School ERP web (release = fast load, fewer network requests).
param(
    [int]$Port = 7357,
    [string]$ApiUrl = 'http://127.0.0.1:8080'
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$App = Join-Path $Root 'school_erp_app'
$Flutter = Join-Path $env:LOCALAPPDATA 'flutter\bin\flutter.bat'
if (-not (Test-Path $Flutter)) { throw 'Flutter not found. Run scripts\bootstrap.ps1 first.' }

$env:Path = "$(Split-Path $Flutter);$env:Path"

$BuildWeb = Join-Path $App 'build\web\main.dart.js'
if (-not (Test-Path $BuildWeb)) {
    Write-Host '==> Building web (release)...'
    Push-Location $App
    try {
        & $Flutter build web --release --dart-define=API_BASE_URL=$ApiUrl
    } finally { Pop-Location }
} else {
    Write-Host '==> Using existing release build (delete build\web to force rebuild)'
}

$DartExe = Join-Path (Split-Path $Flutter) 'cache\dart-sdk\bin\dart.exe'
Write-Host "==> Serving http://127.0.0.1:$Port (Ctrl+C to stop)"
Push-Location $App
try {
    & $DartExe tool\serve_web.dart $Port
} finally { Pop-Location }
