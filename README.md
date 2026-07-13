# Coop Sprint

Casual arcade runner for Android. You play a cheerful farmer chasing runaway chickens across a colorful farm — collect eggs and coins, catch chickens, chain long streaks and beat your best score.

## Highlights

- Vertical portrait gameplay, 60 FPS `CustomPaint` rendering with preloaded `ui.Image` sprites.
- Orientation-aware loading screen (portrait / landscape) with animated `Loading...` and horizontal progress bar that fills fully only right before the game starts.
- WebView-hosted [Privacy Policy](https://coopsprrint.com/privacy-policy.html) and [Support](https://coopsprrint.com/support.html).
- Custom launcher icon and Android 12+ splash — identical adaptive-icons, no clipping under Pixel-circle, squircle or teardrop masks.
- Best score persisted with `shared_preferences`.
- Runs fully offline.

## Build

```bash
flutter pub get
flutter build apk --release       # signed APK
flutter build appbundle --release # signed AAB for Play Store
```

Signing config expects `android/key.properties` and `android/keystore/coopsprint-release.jks` (both git-ignored).

## Package

- Application ID: `com.coopsprint.coopsprintgame`
- Version: `1.0.0+1`
- Min SDK: 21, target: Flutter default
