# PanStick

PanStick is an original, private, offline-first Flutter app for **pan sticking-event triage**. It helps a cook record observable pan, heat, fat, food, cleaning, technique, and surface facts, then returns ranked *possible* causes and conservative safe next steps. It is not a clone, not AI diagnosis, not a cast-iron-only tracker, not a warranty manager, and not medical/food-safety advice.

## Originality

Existing cookware-care articles explain sticking; cast-iron apps track seasoning; appliance trackers track warranty/service; PanPilot requires smart thermal hardware. PanStick focuses on a single sticking event, conservative safe retry vs permanent damage, and local repeat-pattern memory. See `docs/originality-research.md` for actual research sources and limitations. No unprecedentedness claim is made.

## Features

- **Diagnose:** validated form for pan name/type, surface condition, heat, fat/spray, food, cleaning/storage, technique, sticking stage, retry result, notes.
- **Deterministic offline triage:** `StickingTriageEngine` ranks possible causes with evidence and explanations; no AI, no certainty, no external API.
- **Surface safety gate:** peeling/flaking/bare metal recommends stop/replace; permanent damage is not treated as residue; no food-safety promise.
- **Safe retry vs replacement:** conservative checklists; manufacturer instructions always apply.
- **Repeat-pattern memory:** counts earlier local events for same pan name.
- **History:** search, pan-type filter, retry status update, delete, empty/filtered states.
- **Care guide:** safe retry, replacement signs, scope/privacy.
- **Settings:** dark mode, reduced motion, replacement warnings, copy local JSON backup, confirmed clear local events.
- **Local persistence:** `shared_preferences`; no account, cloud, analytics, network calls, camera, microphone, secrets, or external keys.
- **Responsive premium Material 3 UI:** mobile `NavigationBar`, wide `NavigationRail`, large targets, semantic labels, readable contrast, reduced motion.
- **Loading/error/empty states:** local load retry, save error, no-events, no-results, delete confirmation, clear confirmation.
- **Android APK + Flutter Web:** same shared codebase.

## Architecture

```text
lib/
  main.dart                 Flutter binding + controller load
  app.dart                  Material 3 theme + responsive shell
  models/                   StickingEvent enums + JSON + AppSettings
  services/
    app_controller.dart     ChangeNotifier state + safe mutations
    local_store.dart        shared_preferences persistence + error handling
    sticking_triage_engine.dart  pure Dart deterministic triage
  screens/                  Diagnose / History / Care guide / Settings
  widgets/                  AppShell + TriageResultCard
test/                       unit + widget + persistence tests
android/                    Android configuration
web/                        Flutter Web configuration
assets/                     local assets directory
```

No backend is required. No secrets are committed. `shared_preferences` stores non-secret local app data. Export is user-initiated copy to clipboard. Clearing local events is confirmed and cannot recover unexported data.

## Requirements

- Flutter `3.50.1` stable or compatible later stable.
- Dart `^3.14.0`.
- Android SDK for APK; Chrome for Web; no additional service for Android/Web.

## Install / run

```sh
cd daily-flutter-apps/apps/2026-12-02-pan-stick
flutter pub get
flutter run -d android   # Android device/emulator
flutter run -d chrome    # Flutter Web
```

## Quality checks

```sh
dart format .
flutter analyze
flutter test
```

## Build locally

```sh
# Android release APK
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
# PanStick also preserves a copy at build/apk/app-release.apk after verification

# Production Flutter Web
flutter build web --release
# output: build/web

# GitHub Pages project path
flutter build web --release --base-href /pan-stick/
# publish build/web to gh-pages root; https://light1755.github.io/pan-stick/
```

## Persistence and privacy

- Events JSON key: `pan_stick.events.v1`.
- Settings keys: `pan_stick.settings.*`.
- Corrupt saved data is reported and not silently overwritten.
- No network calls, telemetry, secrets, tokens, accounts, cloud sync, or external APIs.
- Clearing events requires confirmation. Copy backup first if needed.
- App does not ask for camera, microphone, location, contacts, storage, or phone permissions.

## Safety scope

General cookware guidance only. **Not medical, legal, warranty, or food-safety advice.** Stop using damaged pans; do not eat flaked coating; check manufacturer instructions; no guarantee of no sticking or safe food.

## Publishing

GitHub repository: `https://github.com/Light1755/pan-stick`.

Source branch `master`; Web branch `gh-pages`; Web URL `https://light1755.github.io/pan-stick/`; Android release `https://github.com/Light1755/pan-stick/releases/tag/v1.0.0`; APK `https://github.com/Light1755/pan-stick/releases/download/v1.0.0/app-release.apk`. Remote source, Web `200`, Pages `built`, release asset `200`, and asset size `50231063` were verified. No secrets committed.

## Known limitations

- Triage is deterministic from user-entered observations; it cannot inspect hidden coating, verify manufacturer warranty, measure actual temperature, identify food safety, or guarantee outcome.
- Unknown pan/manufacturer details reduce confidence.
- No cloud sync, notifications, camera scanning, accounts, multilingual UI, or hardware integration.
- Web persistence depends on browser local storage; clearing browser data may remove records.
- Android runtime checked only where available; no claim of testing on every Android device/emulator.
