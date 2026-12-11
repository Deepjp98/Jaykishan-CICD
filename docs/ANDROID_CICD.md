# Android CI/CD (GitHub Actions)

Workflow: [`android-release.yml`](../.github/workflows/android-release.yml) · PR checks: [`ci.yml`](../.github/workflows/ci.yml) · Flavors: [FLAVORS.md](FLAVORS.md)

## 1. How it runs

| Trigger | Flavor | Mode |
|---|---|---|
| push `develop` | dev | release |
| push `uat` | uat | release |
| push `release-android` | prod | release |
| manual (*Actions → Android Build → Run workflow*) | choose | `validate` (default) or `release` |

Each run: reads version from `pubspec.yaml` → `flutter analyze` + `flutter test` → builds with `--flavor <f> --dart-define-from-file=.env.<f>` → verifies → uploads artifacts.

- **validate**: compile check only, nothing uploaded.
- **release**: builds AAB + APK, verifies the package name equals `ANDROID_APPLICATION_ID` in `.env.<flavor>`, uploads `android-<flavor>-<version>+<build>` (14-day retention).
- **Signing**: PROD must be signed with the release keystore and the run **fails** if the secrets are missing. DEV/UAT use the keystore when the secrets exist, otherwise the debug key (internal test builds, not for the store).

No Play Console upload; download the AAB from the run and upload it manually.

## 2. Secrets (only needed for signed builds)

Repo → *Settings → Secrets and variables → Actions* (repo level covers all flavors; environment-level `dev`/`uat`/`prod` can override).

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64 of the release `.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Key alias |
| `ANDROID_KEY_PASSWORD` | Key password |

No variables are needed: application IDs come from `.env.<flavor>`.

Create the keystore **once** and back it up:
```bash
keytool -genkeypair -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
base64 -i upload-keystore.jks | pbcopy        # → ANDROID_KEYSTORE_BASE64
```
Never commit the `.jks` (git-ignored). If the app is already on Play, use the existing upload key.

## 3. Gradle signing
`android/app/build.gradle.kts` reads `android/key.properties` (local) or `ANDROID_KEYSTORE_PATH/_PASSWORD`, `ANDROID_KEY_ALIAS/_PASSWORD` env vars. With neither it uses the debug key, so local `flutter run --release` works. The workflow sets `ANDROID_REQUIRE_RELEASE_SIGNING=true` when credentials exist, so Gradle can never silently fall back.

## 4. Before the first PROD release
- Replace the placeholder `com.example.jaykishan_cicd` in `.env.prod` with the real application ID (and the DEV/UAT ones, which are `<id>.dev` / `<id>.uat`).
- Add the 4 secrets above.
- Run *Android Build* manually with `prod` + `release`.

## 5. Common errors
| Error | Fix |
|---|---|
| `PROD release cannot be built unsigned` | Add the keystore secrets. |
| `Cannot open keystore/alias` | Wrong password/alias, or line-wrapped Base64. |
| `APK package '...' != '...'` | `ANDROID_APPLICATION_ID` in `.env.<flavor>` differs from what Gradle built; they share the file, so check for a stale build. |
| `APK is signed with the debug key` | Keystore wasn't applied; check section 3. |
