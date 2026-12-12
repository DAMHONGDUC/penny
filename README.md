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

Phone-only mode keeps everything in an on-device SQLite database (drift). Backups are `.penny` files: AES-256-GCM, with the key derived from the user's password by Argon2id. Cloud sync needs the Firebase projects and is not wired yet.

## Release (fastlane)

Lanes live in `ios/fastlane/` and `android/fastlane/`; fastlane is pinned in the root `Gemfile`. Run them from the platform folder, e.g. `cd android && bundle exec fastlane build`. `FLUTTER` overrides the Flutter command (default `fvm flutter`).

| Lane | Does | Needs |
|---|---|---|
| `ios check`, `android check` | `analyze --fatal-infos` and all tests | — |
| `ios build` | Signed `.ipa` in `build/ios/ipa/` | Distribution signing for team `WNG5UWNJ6H` in Xcode |
| `ios beta` | Build with the next TestFlight number, upload | `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_PATH` (App Store Connect API key `.p8`) |
| `android build` | `.aab` in `build/app/outputs/bundle/release/` | `android/key.properties` (copy `key.properties.example`); without it the bundle is debug-signed |
| `android internal` | Build with the next internal version code, upload as a draft | `PLAY_JSON_KEY` (path to a Play service-account JSON) |

`build_number:42` on `build` sets the number by hand. Keys, `.p8` files and the service-account JSON stay out of git.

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
