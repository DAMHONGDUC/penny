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

## Fonts

Be Vietnam Pro (regular and semibold), under the SIL Open Font License in `assets/fonts/OFL.txt`.
