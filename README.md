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

The shared design system is the `packages/flutter-system-design-kit` submodule, one package per generation. Penny renders **v6** (`system_design_v6`), made from its own shared widgets, and no other generation. The `App…` names in `lib/core/widgets/` and `lib/core/theme/` are typedefs of the kit's `Sd…V6` classes, or thin wrappers that add the app's strings and router; the colours stay in `AppPalette`, which extends `SdThemeV6`. A change to how a shared widget looks or behaves is made in the kit. What knows money, dates or Riverpod (amount input, day header, calendar, wheel picker, reorder list, refresh) stays in the app.

## Commands (script-tools)

The shared scripts live in the `packages/script-tools` submodule (clone with `git clone --recursive`, or run `git submodule update --init`). The root `Makefile` gives them short names; `make` lists them. Settings are in `script-tools.properties`: Penny has two flavors, `dev` and `prod`, which ship the same bundle id.

| Command | Does |
|---|---|
| `make setup` / `make setup-deep` | Wipe build outputs, submodules onto their branch, `pub get`, l10n, build_runner (`-deep` also clears DerivedData) |
| `make analyze` / `make test [TEST=<path>]` | `flutter analyze --fatal-infos` / the tests |
| `make pull` / `make push` | Submodules and the project to their latest / pushed, never forced |
| `make check-env` | Checks `env_assets/` (fastlane, dev, prod) and prints key names and verdicts, never a value; the way to check that folder without opening it |
| `make env-dev` / `make env-prod` | Copies the flavor's real config from `env_assets/` (gitignored) into place |
| `make release-ios-dev` / `make release-ios-prod [NOTE="..."]` | `env-<flavor>`, then fastlane `beta`: builds the IPA, uploads to TestFlight |
| `make release-android-<flavor>` | `env-<flavor>`, then the release APK and AAB into `Release/` |
| `make icon` | Launcher icons from `assets/images/app_icon.png` |

`env_assets/` (none of it is committed) holds one folder per flavor and the shared files at the top:

```text
env_assets/
  fastlane.env        shared: ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_FILEPATH, MATCH_GIT_URL, MATCH_PASSWORD
  dev/
    env.json          dart-defines {"FLAVOR": "dev"}, read in place by make run-dev / release-ios-dev; shown in Settings
    Info.plist        -> ios/Runner/Info.plist (a copy of the committed one)
  prod/
    env.json
    Info.plist
```

The iOS lanes are imported from script-tools (`ios/fastlane/Fastfile` only declares the team, the app and its share extension): `beta`, `upload`, `preflight`, `certificates`. Signing is fastlane match (`ios/fastlane/Matchfile`). Never archive from Xcode.

The Android Play upload is still `android/fastlane`: `cd android && bundle exec fastlane internal`, with `PLAY_JSON_KEY` (path to a Play service-account JSON) and `android/key.properties`. fastlane is pinned in the root `Gemfile`.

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
