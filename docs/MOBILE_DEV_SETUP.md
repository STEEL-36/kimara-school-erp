# Mobile development setup — Dello School ERP

## Windows (Android)

### Installed automatically

| Component | Status |
|-----------|--------|
| Flutter 3.44.1 | Already present |
| Microsoft OpenJDK 17 | Installed via winget |
| Android Studio | Installing via winget (~1.4 GB) |
| Android SDK cmdline tools | Installing to `%LOCALAPPDATA%\Android\Sdk` |
| FlutterFire CLI | `dart pub global activate flutterfire_cli` |

### One-time manual steps (after downloads finish)

1. **Open a new terminal** (refreshes PATH for Java + Android SDK).

2. **Run the setup script:**
   ```powershell
   cd e:\dello
   .\scripts\setup-mobile-dev.ps1
   ```

3. **Launch Android Studio once** and complete the setup wizard:
   - Standard install
   - Download any missing SDK components (API 35 recommended)
   - **Tools → Device Manager → Create Device** (e.g. Pixel 7, API 35)

4. **Verify:**
   ```powershell
   flutter doctor
   flutter devices
   ```

5. **Run the app on Android:**
   ```powershell
   cd school_erp_app
   flutter run -d android --dart-define=API_BASE_URL=http://10.0.2.2:8080
   ```
   (`10.0.2.2` is the emulator's alias for your PC's localhost.)

6. **Physical device:** Enable USB debugging, connect via USB, accept the RSA prompt, then:
   ```powershell
   flutter run -d <device-id>
   ```

### Firebase (push notifications)

Templates exist; run after you have a Firebase project:

```powershell
dart pub global activate flutterfire_cli
cd school_erp_app
flutterfire configure --project=YOUR_FIREBASE_PROJECT
```

Copy examples if needed:
- `android/app/google-services.json.example` → `google-services.json`
- `ios/Runner/GoogleService-Info.plist.example` → `GoogleService-Info.plist`

### Release Android build

```powershell
cd school_erp_app
flutter build apk --release --dart-define=API_BASE_URL=https://api.yourschool.tz
```

Signing: see `android/key.properties.example` and `docs/NATIVE_PLATFORM_READINESS_REPORT.md`.

---

## iOS — requires macOS

**You cannot build or run the iOS simulator on Windows.** Options:

| Option | Use when |
|--------|----------|
| Mac with Xcode | Local iOS dev & App Store |
| Codemagic / GitHub Actions (macOS runner) | CI builds without a Mac |
| Cloud Mac (MacStadium, etc.) | Occasional iOS testing |

### On a Mac (one-time)

```bash
# Xcode from App Store, then:
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch

# CocoaPods
sudo gem install cocoapods

# Project
cd school_erp_app
flutter pub get
cd ios && pod install && cd ..

flutterfire configure --project=YOUR_FIREBASE_PROJECT

flutter doctor
flutter run -d ios
```

### iOS simulator

```bash
open -a Simulator
flutter devices
flutter run -d ios
```

### Release iOS build

```bash
flutter build ipa --release --dart-define=API_BASE_URL=https://api.yourschool.tz
```

Open `ios/Runner.xcworkspace` in Xcode for signing & Archive → App Store Connect.

---

## Environment variables (set by `setup-mobile-dev.ps1`)

| Variable | Value |
|----------|-------|
| `JAVA_HOME` | `C:\Program Files\Microsoft\jdk-17.*` |
| `ANDROID_HOME` | `%LOCALAPPDATA%\Android\Sdk` |
| `ANDROID_SDK_ROOT` | same as `ANDROID_HOME` |

PATH additions: `platform-tools`, `cmdline-tools\latest\bin`, `emulator`, `Pub\Cache\bin`.
