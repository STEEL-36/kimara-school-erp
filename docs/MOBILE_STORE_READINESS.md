# Mobile Store Readiness — School ERP

## Platform folders

`flutter create . --platforms=android,ios,web` generated:

- `school_erp_app/android/`
- `school_erp_app/ios/`

Default Flutter launcher icons and splash screens are in place. Replace with school branding before store submission.

## Firebase Cloud Messaging (FCM)

**Client:** `lib/src/services/notifications/push_notification_service.dart`

- Subscribes to topics: `school_{schoolId}`, `role_{roleCode}`
- Initializes in `main.dart` (graceful no-op when Firebase is not configured)
- Syncs topics on login via `pushNotificationServiceProvider`

### Android setup

1. Create a Firebase project and add an Android app (`com.example.school_erp_app` — change in `android/app/build.gradle.kts` before production).
2. Download `google-services.json` → `android/app/google-services.json`
3. Apply Google Services plugin in `android/settings.gradle.kts` / `android/app/build.gradle.kts` per [FlutterFire docs](https://firebase.flutter.dev/docs/overview).

### iOS setup

1. Add iOS app in Firebase; download `GoogleService-Info.plist` → `ios/Runner/`.
2. Enable Push Notifications capability in Xcode.
3. Upload APNs key to Firebase console.

### Web setup

FCM web uses `firebase_messaging_web` (already in `pubspec.yaml`). Add Firebase web config via `flutterfire configure`.

## Deep links

Configure universal links / app links for login and parent portal routes:

| Path | Use |
|------|-----|
| `/login` | Auth entry |
| `/parent` | Parent portal |
| `/communication-center` | Notifications |

Add intent filters (Android) and Associated Domains (iOS) when a production domain is fixed.

## Release builds

```bash
# Android
flutter build appbundle --dart-define=API_BASE_URL=https://api.yourschool.tz

# iOS
flutter build ipa --dart-define=API_BASE_URL=https://api.yourschool.tz
```

## Pre-submission checklist

- [ ] Replace default app icons (all densities)
- [ ] Custom splash / launch screen
- [ ] Privacy policy URL in store listing
- [ ] FCM `google-services.json` / `GoogleService-Info.plist` committed (not secrets — project-specific)
- [ ] API base URL via `--dart-define=API_BASE_URL=...`
- [ ] Test push on physical Android + iOS devices
- [ ] SSE notifications verified on mobile networks
