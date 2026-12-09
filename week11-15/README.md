# Users — a Flutter REST client

Users is a mobile directory for browsing contacts from JSONPlaceholder, with
an offline cache so the last loaded list stays available without a connection.

| Demo list | Offline with a clean cache |
|---|---|
| ![Two users in demo mode](docs/list.png) | ![No connection message and Retry button](docs/offline.png) |

## Run it

Run these commands from `week11-15`.

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/prod.json
```

Demo mode works offline. Sign in using an email in valid format and any
password of at least eight characters. For the signed ARM64 APK, open
[Users 1.0.1+2](https://github.com/ersQ11/flutter1/releases/tag/v1.0.1)
and choose `app-arm64-v8a-release.apk`.

## Architecture

- [features/](lib/features/) groups screens, ChangeNotifiers and repositories by feature.
- [core/api/](lib/core/api/) handles HTTPS requests, a 10-second timeout and sealed API exceptions.
- [user_repository.dart](lib/features/users/user_repository.dart) defines the contract used by the HTTP repository and the offline demo fake.
- [core/storage/](lib/core/storage/) handles secure demo session storage, while settings use preferences and the users list uses a file cache.
- [test/](test/) contains 12 tests for JSON models, repository errors, model state and widget flows.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| Flutter client, tests and Android release | @ersQ11 | Individual submission |

## Decisions

1. Introduce a typed API boundary for HTTP, JSON and errors.
2. Keep preferences, the demo session and cached users in storage suited to each.
3. Inject repositories and clients so demo mode and tests use controlled data.
4. Ship a signed Android APK and document the release checks.

## Practice 15

[Interview questions and stories](INTERVIEW.md) · [Warm-ups](warmups/) · [Practice notes](NOTES.md#practice-15--interview-day)

## Android release and prior setup

### Generate branding assets

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

The source art is in `assets/branding/`. The generated Android and iOS
resources are included in the project.

### Build and package the Android release

Create the keystore outside this repository before building and copy it to an
off-device backup. Create `android/key.properties` locally with
`storePassword`, `keyPassword`, `keyAlias=upload` and the absolute
`storeFile` path. See [NOTES.md](NOTES.md) for key and version details.

```sh
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
./tool/check_layers.sh

flutter build apk --debug
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build appbundle --release --dart-define-from-file=env/prod.json

mkdir -p 'releases/1.0.1+2'
cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk 'releases/1.0.1+2/'
cp -R build/symbols 'releases/1.0.1+2/symbols'
keytool -printcert -jarfile 'releases/1.0.1+2/app-arm64-v8a-release.apk'
```

Use Android SDK `apksigner verify --verbose --print-certs` to check APK
signatures on all schemes. Publish the ARM64 APK in the GitHub Release
`v1.0.1`, titled **Users 1.0.1+2**, with the text **Try it on your phone**.
Keep the symbols with the specific binary in the private release archive.
The output `build/app/outputs/bundle/release/app-release.aab` is for store
upload.

### Pre-release checklist

#### Identity and version

- [x] applicationId and bundle ID are final and reverse-domain — `kz.adil.users`.
- [x] Version name updated as needed and build number always increased — `pubspec.yaml`.
- [x] App name and icon are original — `Users`, `assets/branding/icon.png`.
- [x] Android 12+ splash is configured — `values-v31/styles.xml`.

#### Code and config

- [x] Static analysis, formatting, tests and the layer check pass — `dart analyze`, `dart format`, and 12 Flutter tests from the `test` directory in Android Studio.
- [x] No `print()` calls and logging is debug-only — `api_client.dart`.
- [x] Secrets are absent from the code and Git history. Secret-bearing env files are ignored — `git check-ignore`, `git log`. The tracked env files contain public settings.
- [x] Permissions match app features and iOS usage strings are supplied — `AndroidManifest.xml`, `Info.plist`.
- [x] API uses HTTPS and sets a timeout on every request — `http_user_repository.dart`, `api_client.dart`.

#### Build and test

- [x] Release build uses production `--dart-define` — `env/prod.json`.
- [x] Release uses obfuscation and split debug info, with symbols archived beside the APK — `releases/1.0.1+2/`.
- [ ] APK installed from the file on a real phone over mobile data — physical phone unavailable. Emulator checks are tracked separately below.
- [x] First launch, offline launch, denied permission and rotation verified on the release — Pixel 7 API 35 emulator.
- [x] About shows the correct version and host in the release — `screenshot_about_release.png` (emulator).

### Emulator and submission evidence

- [x] Installed the ARM64 APK from Files on Pixel 7 API 35. Verified the
  launcher icon, cold-start splash, sign-in and online user list.
- [x] After an online load, force-stopped and reopened Users in airplane mode.
  The cached list appeared with **Saved data · no connection**. **Retry**
  refreshed the list after the connection returned.
- [x] Denied camera access in **Settings → Profile → Take photo**. Users
  displayed an explanation and stayed open. The list reflowed in landscape.
- [x] Captured About as `screenshot_about_release.png` after confirming
  `1.0.1 (2)`, `release`, `prod`, and `jsonplaceholder.typicode.com`.
- [x] Published the signed ARM64 APK in [GitHub Release v1.0.1](https://github.com/ersQ11/flutter1/releases/tag/v1.0.1).
  The public APK uses the `Users Release` certificate and matches the tested
  APK payload. See `screenshot_release_page.png`.
