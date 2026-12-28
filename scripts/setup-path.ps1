# Add School ERP toolchain directories to the current user's PATH (idempotent).
$entries = @(
    'C:\Program Files\Git\bin',
    (Join-Path $env:LOCALAPPDATA 'flutter\bin'),
    (Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin'),
    'C:\Program Files\Docker\Docker\resources\bin'
)
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$parts = @()
if ($userPath) { $parts = $userPath -split ';' | Where-Object { $_ } }
foreach ($dir in $entries) {
    if ((Test-Path $dir) -and ($parts -notcontains $dir)) { $parts = @($dir) + $parts }
}
[Environment]::SetEnvironmentVariable('Path', ($parts -join ';'), 'User')
Write-Host 'User PATH updated. Open a new terminal for changes to apply.'
