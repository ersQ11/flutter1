# Users · Practice 14

Users is a Flutter directory app with local sign-in, profile photos, city
filtering, and a cache for offline reads. Run the commands below from `week11`.

## Run and build

```sh
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

The sign-in screen accepts a valid email format and any password of at least
eight characters. The fakes build has two bundled users and works in airplane
mode. It uses no network calls to load users.

To exercise the offline error instead of the cached list, start a clean
staging build with an intentionally unreachable HTTPS host.

```sh
flutter run --dart-define=ENV=staging --dart-define=API_HOST=example.invalid
```

About is in Settings. It shows the build version and number, mode, environment
and build host. In a debug build, **Developer: API host** accepts a hostname or
hostname and port for HTTPS. Save an empty field to restore the build host.

The public host settings are in `env/local.json` and `env/prod.json`. Local
overrides can go in an ignored file such as `env/development.local.json`.

## Generate branding assets

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

The source art is in `assets/branding/`. The generated Android and iOS
resources are included in the project.

## Build and package the Android release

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

## Pre-release checklist

### Identity and version

- [x] applicationId and bundle ID are final and reverse-domain — `kz.adil.users`.
- [x] Version name updated as needed and build number always increased — `pubspec.yaml`.
- [x] App name and icon are original — `Users`, `assets/branding/icon.png`.
- [x] Android 12+ splash is configured — `values-v31/styles.xml`.

### Code and config

- [x] Static analysis, formatting, tests and the layer check pass — `dart analyze`, `dart format`, and 12 Flutter tests from the `test` directory in Android Studio.
- [x] No `print()` calls and logging is debug-only — `api_client.dart`.
- [x] Secrets are absent from the code and Git history. Secret-bearing env files are ignored — `git check-ignore`, `git log`. The tracked env files contain public settings.
- [x] Permissions match app features and iOS usage strings are supplied — `AndroidManifest.xml`, `Info.plist`.
- [x] API uses HTTPS and sets a timeout on every request — `http_user_repository.dart`, `api_client.dart`.

### Build and test

- [x] Release build uses production `--dart-define` — `env/prod.json`.
- [x] Release uses obfuscation and split debug info, with symbols archived beside the APK — `releases/1.0.1+2/`.
- [ ] APK installed from the file on a real phone over mobile data — physical phone unavailable. Emulator checks are tracked separately below.
- [x] First launch, offline launch, denied permission and rotation verified on the release — Pixel 7 API 35 emulator.
- [x] About shows the correct version and host in the release — `screenshot_about_release.png` (emulator).

## Emulator and submission evidence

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
