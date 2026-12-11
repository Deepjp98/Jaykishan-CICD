# iOS CI/CD (GitHub Actions)

Workflow: [`ios-release.yml`](../.github/workflows/ios-release.yml) · PR checks: [`ci.yml`](../.github/workflows/ci.yml) · Flavors: [FLAVORS.md](FLAVORS.md)
Export template: [`ios/ExportOptions.plist.template`](../ios/ExportOptions.plist.template) · Signing helper: [`.github/scripts/ios_configure_signing.rb`](../.github/scripts/ios_configure_signing.rb)

## 1. Status

Everything is implemented. **Only the Apple credentials are pending** (section 5). Until then, pushes run an unsigned compile check, so branches stay green.

| Trigger | Flavor | Mode |
|---|---|---|
| push `develop` | dev | `signed` if `IOS_SIGNING_ENABLED=true`, else `validate` |
| push `uat` | uat | same |
| push `release` | prod | same |
| manual (*Actions → iOS Build → Run workflow*) | choose | `validate` (default) or `signed` |

One job on `macos-26` (Flutter `3.44.2`, Xcode `26.2`). Every run reads version/build from `pubspec.yaml`, runs `flutter analyze` + `flutter test`, and builds `--flavor <f> --dart-define-from-file=.env.<f>`. Bundle ID comes from `.env.<flavor>`; the workflow never rewrites it.

## 2. validate mode
No secrets. Unsigned `flutter build ios --release --no-codesign` for the flavor. Proves the project and flavor configuration compile; uploads nothing.

## 3. signed mode
1. Checks all secrets/variables; fails listing anything missing, before installing anything.
2. Verifies the project bundle ID and scheme match `.env.<flavor>`.
3. Decodes the certificate and profile; checks profile name, team, app ID, App Store type (no device list) and expiry.
4. Imports the certificate into a temporary keychain; requires an **Apple Distribution** identity.
5. Switches `Release-<flavor>` to manual signing **on the runner only** and renders `ExportOptions.plist`.
6. `flutter build ipa`, then verifies bundle ID, version, build number, signature and team.
7. Uploads `ios-<flavor>-appstore-<version>+<build>` (14 days). Always deletes keychain, profile and temp files.

No TestFlight upload; upload the IPA with Transporter.

## 4. Secrets and variables

| Where | Name | Value |
|---|---|---|
| Repo secret | `IOS_CERTIFICATE_BASE64` | Base64 of the Apple Distribution `.p12` |
| Repo secret | `IOS_CERTIFICATE_PASSWORD` | `.p12` password |
| Repo secret | `IOS_KEYCHAIN_PASSWORD` | Any random string |
| Repo variable | `IOS_TEAM_ID` | 10-character Team ID |
| Repo variable | `IOS_SIGNING_ENABLED` | Set to `true` last; makes pushes run `signed` |
| **Per environment** (`dev`, `uat`, `prod`) secret | `IOS_PROVISIONING_PROFILE_BASE64` | Base64 of that flavor's App Store `.mobileprovision` |
| **Per environment** variable | `IOS_PROVISIONING_PROFILE_NAME` | Exact profile name in the portal |

The three GitHub *Environments* (*Settings → Environments*) are created automatically on first run. Each flavor has its own bundle ID, hence its own profile. You can start with PROD only.

## 5. Pending: what to do when the Apple credentials arrive

1. Register the App IDs from `.env.*` (`IOS_BUNDLE_ID`; replace the `com.example...` placeholders first, then run `ruby tool/ios_setup_flavors.rb` and commit).
2. Create an **Apple Distribution** certificate; export a `.p12` with a password.
3. Create an **App Store Connect** provisioning profile per flavor you want to ship.
4. Add the secrets/variables from section 4.
5. Run *iOS Build* manually with `signed` for `prod`; confirm it passes.
6. Set `IOS_SIGNING_ENABLED=true`. From then on, pushes produce signed IPAs and fail if anything is missing.

Base64 helpers (copy to clipboard):
```bash
base64 -i Certificates.p12 | pbcopy             # IOS_CERTIFICATE_BASE64
base64 -i Profile.mobileprovision | pbcopy      # IOS_PROVISIONING_PROFILE_BASE64
openssl rand -base64 24 | pbcopy                # IOS_KEYCHAIN_PASSWORD
```
Delete local `.p12`/`.mobileprovision` copies afterwards; never commit them.

## 6. Common errors
| Error | Fix |
|---|---|
| `Missing: secret:... variable:...` | Credential not configured (section 4). Per-flavor ones belong to the *environment*. |
| `Project bundle id ... != .env.<flavor> bundle id` | Run `ruby tool/ios_setup_flavors.rb` and commit. |
| `Profile name ... != IOS_PROVISIONING_PROFILE_NAME` | Must match the portal exactly. |
| `Profile is a development/ad-hoc profile` | Regenerate as **App Store Connect** distribution. |
| `No 'Apple Distribution' identity` | P12 has another certificate type or no private key. |
| `MAC verification failed` | Wrong `IOS_CERTIFICATE_PASSWORD` or line-wrapped Base64. |
| `doesn't include signing certificate` | Profile was made with a different certificate than the P12. |
