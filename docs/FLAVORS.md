# Flavors: DEV / UAT / PROD

All environment config lives in three env files at the project root, the single source of truth for Dart, Android and iOS:

| File | Flavor | Android applicationId | iOS bundle id |
|---|---|---|---|
| `.env.dev` | dev | `com.example.jaykishan_cicd.dev` | `com.example.jaykishanCicd.dev` |
| `.env.uat` | uat | `com.example.jaykishan_cicd.uat` | `com.example.jaykishanCicd.uat` |
| `.env.prod` | prod | `com.example.jaykishan_cicd` | `com.example.jaykishanCicd` |

Keys: `FLAVOR`, `APP_NAME`, `ANDROID_APPLICATION_ID`, `IOS_BUNDLE_ID`, `BASE_URL`, `ENABLE_LOGGING`.
These files are **git-ignored** (not in the repo). Keep a local copy of each, and store the same contents in GitHub as an **`ENV_FILE`** secret in the matching GitHub Environment (`dev`, `uat`, `prod`). The release workflows recreate `.env.<flavor>` from it (`.github/actions/write-env`). Ask a teammate for the files when cloning fresh.

## Run / build

```sh
flutter run --flavor dev  --dart-define-from-file=.env.dev
flutter run --flavor uat  --dart-define-from-file=.env.uat
flutter build apk --release --flavor prod --dart-define-from-file=.env.prod
flutter build ipa --release --flavor prod --dart-define-from-file=.env.prod
```

Always pass both `--flavor X` and `--dart-define-from-file=.env.X`. `--flavor` selects native identity (app id, name); the define file supplies Dart values.

## How each layer reads the env files

- **Dart**: `lib/config/app_config.dart` (`AppConfig.flavor`, `.baseUrl`, ...) reads the dart-defines.
- **Android**: `android/app/build.gradle.kts` defines `dev`/`uat`/`prod` product flavors and reads `.env.<flavor>` for `applicationId` and the launcher label.
- **iOS**: `ios/Flutter/{Debug,Release,Profile}-<flavor>.xcconfig` and schemes `dev`/`uat`/`prod` are **generated** from the env files. After editing an `.env.*` file, run `ruby tool/ios_setup_flavors.rb` and commit the result.

## Adding a value
Add the key to all three env files, then read it with `String.fromEnvironment('KEY')` (or in gradle via `loadEnv`).
Adding a new flavor means updating the list in `build.gradle.kts` and `tool/ios_setup_flavors.rb`.

## CI
Branch → flavor: `develop` → dev, `uat` → uat, `release-android` / `release` → prod (Android / iOS). Manual runs can build any flavor. `ci.yml` runs analyze and tests on every PR (no env files needed). After editing an `.env.*` file, run `ruby tool/ios_setup_flavors.rb` locally and commit; CI no longer checks the iOS sync. Details: [ANDROID_CICD.md](ANDROID_CICD.md), [IOS_CICD.md](IOS_CICD.md).
Bundle/application IDs come straight from `.env.<flavor>`; the only extra setup is the `ENV_FILE` secret per environment.
