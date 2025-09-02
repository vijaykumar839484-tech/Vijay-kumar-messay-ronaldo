# VijayAI Connect – Ads Ready (Your Real IDs Inside)

This Flutter project is ready to build with your real AdMob IDs.

## Where your AdMob IDs are
- `config/app_config.json` contains your App ID and Ad Unit IDs.
- GitHub Actions workflow will insert the App ID into AndroidManifest automatically before build.

## How to build (GitHub)
1. Upload all files of this ZIP into your GitHub repo (main branch).
2. Go to **Actions** → run **Build Android APK**.
3. After success, download the APK from **Actions → Run → Artifacts → release-apk**.

## Run locally (optional)
```bash
flutter pub get
flutter run
```

> Note: Add your `android/app/google-services.json` only if you link Firebase (optional).