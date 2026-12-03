# Five-pass verification — Pass 4: Build Verification

**Date:** 2026-12-03
**Status:** SUCCESS (local builds), no GitHub/web deployment claimed

## Pre-build checks

- `flutter analyze`: **No issues found**.
- `flutter test`: **16 tests passed**.
- `dart format .` applied.
- Dependency resolution verified.

## Android APK

- Failed attempt 1: Gradle wrapper `gradle-9.5.0-all.zip` cache had `zip END header not found`; corrupted cached zip was preserved as `.corrupt`, not silently trusted. Not a successful check.
- Failed attempt 2/3: `shared_preferences_android:compileReleaseKotlin` could not close incremental caches; removed generated `build/shared_preferences_android`, no source work lost.
- Fix: `kotlin.incremental=false` in `android/gradle.properties`.
- Successful command: `flutter build apk --release`.
- Built `build/app/outputs/flutter-apk/app-release.apk`, **50,231,063 bytes**; Gradle reported ~47.9 MB.
- Preserved copy `build/apk/app-release.apk`. Artifact existence verified. Not uploaded; no signing-for-store claim; no physical Android runtime claim.
- No source artifacts were deleted.

## Flutter Web

- Successful command: `flutter build web --release`.
- `build/web` exists with `index.html`, `main.dart.js`, `flutter_bootstrap.js`, `flutter.js`, `flutter_service_worker.js`, `manifest.json`, `version.json`, `assets`, `canvaskit`, icons.
- Production output verified. No GitHub Pages/Web deployment claimed; no browser screenshot/runtime claim.
- Web Wasm dry run succeeded; no `--wasm` production claim.

## Honest scope

- Local Android/Web builds succeeded. Not tested on every device/browser. No physical Android emulator runtime check in this run. No GitHub upload. Publication PENDING unless separately verified.
