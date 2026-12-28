# Start School ERP API + web UI on Windows (no Docker required).
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Flutter = Join-Path $env:LOCALAPPDATA 'flutter\bin'
$Dart = Join-Path $env:LOCALAPPDATA 'flutter\bin\cache\dart-sdk\bin\dart.exe'
$env:Path = "$Flutter;$env:Path"

Write-Host '==> Starting API (in-memory mode)...'
$api = Start-Process -FilePath $Dart -ArgumentList 'run','bin/main.dart' -WorkingDirectory (Join-Path $Root 'school_erp_server') -PassThru -WindowStyle Hidden
Start-Sleep -Seconds 4

Write-Host '==> Starting web UI (release)...'
Push-Location (Join-Path $Root 'school_erp_app')
try {
    & "$Flutter\flutter.bat" run -d web-server --release --web-port=7357 --web-hostname=127.0.0.1 --dart-define=API_BASE_URL=http://127.0.0.1:8080
} finally {
    Pop-Location
    if (-not $api.HasExited) { Stop-Process -Id $api.Id -Force -ErrorAction SilentlyContinue }
}
