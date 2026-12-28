# Dello School ERP — Android & iOS development setup (Windows host)
# Run in PowerShell:  .\scripts\setup-mobile-dev.ps1

$ErrorActionPreference = 'Stop'

Write-Host '=== Dello mobile dev setup ===' -ForegroundColor Cyan

# --- 1. Verify / install JDK 17 ---
$javaHome = 'C:\Program Files\Microsoft\jdk-17.0.19.10-hotspot'
if (-not (Test-Path $javaHome)) {
    Write-Host 'Installing Microsoft OpenJDK 17...'
    winget install --id Microsoft.OpenJDK.17 --accept-package-agreements --accept-source-agreements
    $javaHome = (Get-ChildItem 'C:\Program Files\Microsoft' -Filter 'jdk-17*' -Directory | Select-Object -First 1).FullName
}
if ($javaHome) {
    [Environment]::SetEnvironmentVariable('JAVA_HOME', $javaHome, 'User')
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $bin = Join-Path $javaHome 'bin'
    if ($userPath -notlike "*$bin*") {
        [Environment]::SetEnvironmentVariable('Path', "$bin;$userPath", 'User')
    }
    Write-Host "JAVA_HOME -> $javaHome" -ForegroundColor Green
}

# --- 2. Android SDK path ---
$androidSdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
[Environment]::SetEnvironmentVariable('ANDROID_HOME', $androidSdk, 'User')
[Environment]::SetEnvironmentVariable('ANDROID_SDK_ROOT', $androidSdk, 'User')

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$androidBins = @(
    (Join-Path $androidSdk 'platform-tools'),
    (Join-Path $androidSdk 'cmdline-tools\latest\bin'),
    (Join-Path $androidSdk 'emulator')
)
foreach ($b in $androidBins) {
    if ((Test-Path $b) -and ($userPath -notlike "*$b*")) {
        $userPath = "$b;$userPath"
    }
}
[Environment]::SetEnvironmentVariable('Path', $userPath, 'User')
Write-Host "ANDROID_HOME -> $androidSdk" -ForegroundColor Green

# --- 3. Flutter Android licenses (after SDK exists) ---
if (Test-Path (Join-Path $androidSdk 'platform-tools\adb.exe')) {
    Write-Host 'Accepting Android SDK licenses...'
    cmd /c "echo y | flutter doctor --android-licenses" 2>$null
} else {
    Write-Host @'

Android SDK not found yet. After Android Studio first launch:
  1. Open Android Studio -> More Actions -> SDK Manager
  2. Install: Android SDK Platform 35 (or latest), SDK Build-Tools, Platform-Tools, Android Emulator
  3. Tools -> Device Manager -> Create Virtual Device (e.g. Pixel 7, API 35)
  4. Re-run this script, then: flutter doctor

'@ -ForegroundColor Yellow
}

# --- 4. FlutterFire CLI ---
dart pub global activate flutterfire_cli
$pubCacheBin = Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin'
if ((Test-Path $pubCacheBin) -and ($userPath -notlike "*$pubCacheBin*")) {
    [Environment]::SetEnvironmentVariable('Path', "$pubCacheBin;$userPath", 'User')
}

# --- 5. Project deps ---
Push-Location (Join-Path $PSScriptRoot '..\school_erp_app')
flutter pub get
Pop-Location

Write-Host ''
Write-Host '=== iOS note (Windows) ===' -ForegroundColor Cyan
Write-Host 'iOS builds require macOS + Xcode. Use a Mac or cloud CI (Codemagic, GitHub macOS runner).'
Write-Host 'On Mac: xcode-select --install; sudo gem install cocoapods; cd ios && pod install'
Write-Host ''
Write-Host '=== Next steps ===' -ForegroundColor Cyan
Write-Host '1. Open a NEW terminal (PATH refresh)'
Write-Host '2. Launch Android Studio once and complete SDK setup'
Write-Host '3. flutter doctor'
Write-Host '4. cd school_erp_app && flutter run -d android'
Write-Host '5. Firebase: flutterfire configure --project=YOUR_PROJECT_ID'
