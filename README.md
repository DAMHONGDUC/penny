# Penny

A personal expense ledger for iOS and Android, built with Flutter. Vietnamese first, English available.

## App IDs

| Platform | ID | Where it is set |
|---|---|---|
| iOS | `app.dd.penny` | `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`) |
| Android | `com.dd.penny` | `android/app/build.gradle.kts` (`applicationId`, `namespace`) |

## Setup

Flutter is pinned with [fvm](https://fvm.app) in `.fvmrc` (3.50.2).

```bash
fvm install
fvm flutter pub get
fvm dart run build_runner build
fvm flutter run
```

`build_runner` writes the drift database code (`*.g.dart`). Localizations are generated on `pub get` from `lib/l10n/*.arb`.

## Checks

```bash
fvm flutter analyze --fatal-infos
fvm flutter test
```

Logic tests sit next to their feature under `test/features/`; widget tests that drive the whole app on an in-memory database are in `test/ui/` (harness: `test/helpers/test_app.dart`).

## Layout

| Folder | Holds |
|---|---|
| `lib/core/` | Bootstrap, database, logging, router, theme tokens, shared widgets, helpers |
| `lib/features/<feature>/` | `domain/` (entities, contracts), `data/` (tables, repositories), `presentation/` (screens), `providers.dart` |
| `lib/l10n/` | `app_vi.arb` (template) and `app_en.arb` |
| `test/` | Mirrors `lib/`: logic tests and widget tests |
| `docs/` | `PLAN.md` (architecture and roadmap) and `design/` (screen designs) |

## Data

Offline first: the app always reads and writes an on-device SQLite database (drift). Signing in with Google or Apple is optional and adds a cloud copy that syncs every 6 hours and on **Sync now** (docs/PLAN.md §2.3); it needs the flavor's `GoogleService-Info.plist` in `env_assets/<flavor>/`, which `make env-<flavor>` installs and the iOS build bundles; without it the app runs phone-only. There is no backup file (removed 2026-12-22): the app is local first, and signing in to sync is the way to keep a copy off the phone.

The shared design system is the `packages/mobile-system-design-kit` submodule: `system_design`, one UI version for every Flutter app. The `App…` names in `lib/core/widgets/` and `lib/core/theme/` are typedefs of the kit's `SD…` classes, or thin wrappers that add the app's strings and router; the colours stay in `AppPalette`, which extends `SDTheme`. A change to how a shared widget looks or behaves is made in the kit. What knows money, dates or Riverpod (amount input, day header, calendar, wheel picker, reorder list, refresh) stays in the app.

## Commands (script-tools)

The shared scripts live in the `packages/script-tools` submodule (clone with `git clone --recursive`, or run `git submodule update --init`). `make help` lists every command; settings are in `script-tools.properties`. Penny has two flavors, `dev` and `prod`, which ship the same bundle id.

The layout of `env_assets/` (none of it is committed) is in the Flutter part of [script-tools' README](packages/script-tools/README.md). `make setup-env` creates it, `make check-env` checks it and prints key names, never a value.

The iOS lanes are imported from script-tools (`ios/fastlane/Fastfile` only declares the team, the app and its share extension): `beta`, `upload`, `preflight`, `certificates`. Signing is fastlane match (`ios/fastlane/Matchfile`). Never archive from Xcode.

`make setup-android-keystore` sets both Android keys up from scratch and asks for the release password (Enter makes a random one; it is never printed). Everything is in `env_assets/keystore/`, and Gradle reads it from there. `make show-android-sha` prints the SHA-1 and SHA-256 Firebase asks for:

| File | What it is |
|---|---|
| `release.keystore` | The release key, one for both flavors since they share the app id |
| `key.properties` | Its path, alias and passwords |
| `debug.keystore` | Penny's own debug key; without it Gradle uses this machine's `~/.android/debug.keystore` |
| `old/` | Keys the command replaced, moved here after a yes |

Back the folder up off the machine: without it nobody can update the app they have. A new key means every phone must uninstall the app signed with the old one, and loses its data. Without a release key, a release build is signed with the debug key.

| Command | Builds | Sends |
|---|---|---|
| `make release-ios-prod` | IPA | |
| `make release-ios-prod testflight` | IPA | TestFlight |
| `make release-android-prod` | APK and AAB, into `Release/` | |
| `make release-android-prod firebase` | APK and AAB, into `Release/` | The APK, to the group `testers` in Firebase App Distribution |

The Android Play upload is still `android/fastlane`: `cd android && bundle exec fastlane internal`, with `PLAY_JSON_KEY` (path to a Play service-account JSON) and the release key above. fastlane is pinned in the root `Gemfile`.

### Firebase on Android

Sign-in, sync, Penny AI and error reports need these; without them the app still builds and keeps everything on the phone.

| Where | What |
|---|---|
| Firebase project of the flavor | An Android app `com.dd.penny` with the SHA-1 and SHA-256 of the release key; its `google-services.json` goes in `env_assets/<flavor>/` |
| Authentication => Apple | A Services ID, team, key id and private key: Android signs in with Apple on a web page |
| App Check, both projects | The Android app on Play Integrity, with "PLAY_RECOGNIZED" off: the APK does not come from Google Play |
| Gemini project | An Android app `com.dd.penny`; its key and app id are `AI_ANDROID_API_KEY` and `AI_ANDROID_APP_ID` in every flavor's `env.json` |

## Sample data

Debug builds only: Settings → Data → **Sample data** switches every screen to a second database, `penny_demo`, filled with three months of spending, two fixed bills, a daily budget and one pending QR payment (`lib/features/demo/data/demo_seeder.dart`). The user's own database is never touched; turning the switch off goes back to it. Home shows a banner while it is on. A release build hides the switch and always opens the real database, even if a debug run left it on.

## App icon

Drawn in code with the app font by `tool/app_icon/render_app_icon_test.dart`, which writes `assets/icon/`. To change it, edit that file, then:

```bash
fvm flutter test tool/app_icon/render_app_icon_test.dart
fvm dart run flutter_launcher_icons
```

The second command also edits `ios/Runner.xcodeproj/project.pbxproj` (`ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`); discard that change.

## Fonts

Be Vietnam Pro (regular and semibold), under the SIL Open Font License in `assets/fonts/OFL.txt`.
