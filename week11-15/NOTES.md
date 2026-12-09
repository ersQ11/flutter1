# Practice 11 · A Real Server

Проверено через curl на JSONPlaceholder. Все ответы ниже пришли с
`Content-Type: application/json; charset=utf-8`.

| Запрос | Статус | Тело ответа |
|---|---:|---|
| GET /users | 200 | Массив из 10 объектов |
| GET /users/1 | 200 | Один объект, id = 1 |
| GET /users?id=3 | 200 | Массив из одного объекта, id = 3 |
| GET /users/999 | 404 | `{}` |
| POST /users | 201 | Переданные name, username, email и добавленный id = 11 |

JSONPlaceholder имитирует POST. Приложение сохраняет полученную модель в памяти
до следующего запуска и добавляет её в начало списка. При обновлении списка
локальные записи сохраняются.

## User

| Поле | JSON | Dart | Nullable |
|---|---|---|---|
| id | number | int | Нет |
| name | string | String | Нет |
| username | string | String | Нет |
| email | string | String | Нет |
| phone | string | String | Нет |
| website | string | String? | Да, по контракту задания |
| address | object | Address | Нет |
| company | object | Record | Нет |

## Address

| Поле | JSON | Dart | Nullable |
|---|---|---|---|
| street | string | String | Нет |
| suite | string | String | Нет |
| city | string | String | Нет |
| zipcode | string | String | Нет |
| geo | object | Geo | Нет |

## Geo внутри Address

| Поле | JSON | Dart | Nullable |
|---|---|---|---|
| lat | string | double | Нет |
| lng | string | double | Нет |

## Company

| Поле | JSON | Dart | Nullable |
|---|---|---|---|
| name | string | String | Нет |
| catchPhrase | string | String | Нет |
| bs | string | В record по заданию не входит | — |

## Проверки на устройстве

Автоматический тест с имитацией зависшего запроса проверяет, что по истечении
10 секунд клиент отменяет запрос и возвращает `NoConnectionException`.
Отдельный тест интерфейса проверяет Offline → Retry и один POST при повторном
нажатии Save. Ниже предусмотрены замеры на физической сети.

| Сценарий | Время до Offline |
|---|---|
| Авиарежим с выключенным Wi-Fi | Не измерено на устройстве |
| Wi-Fi, где запрос остаётся без ответа | Не измерено на устройстве |

На телефоне или эмуляторе открой Flutter DevTools → Network. В обоих сценариях
потяни список вниз и засеки время от начала запроса до состояния Offline.
Сохрани запрос без HTTP-статуса при таймауте как `screenshot_timeout.png`.
Восстанови сеть, нажми Retry и сохрани ответ GET со статусом 200 и открытым
телом как `screenshot_200.png`.

# Practice 12 · Survive a Restart

## Level 1 · Package review

- **shared_preferences 2.5.6** — verified publisher flutter.dev, October 2026, Android/iOS/Linux/macOS/web/Windows, 160 pub points, open Flutter issues tagged `p: shared_preferences` alongside recent commits in flutter/packages, Flutter plus federated preference implementations, BSD-3-Clause. [Package and example](https://pub.dev/packages/shared_preferences)
- **flutter_secure_storage 11.2.0** — verified publisher steenbakker.dev, September 2026, Android/iOS/Linux/macOS/web/Windows, 160 pub points, 12 open issues at the time of review and recent release commits, Flutter, meta and secure-storage platform packages, BSD-3-Clause. [Package and example](https://pub.dev/packages/flutter_secure_storage) · [Issues](https://github.com/juliansteenbakker/flutter_secure_storage/issues)
- **path_provider 2.1.6** — verified publisher flutter.dev, June 2026, Android/iOS/Linux/macOS/Windows, 160 pub points, open Flutter issues tagged `p: path_provider` alongside recent commits in flutter/packages, Flutter plus federated filesystem implementations, BSD-3-Clause. [Package and example](https://pub.dev/packages/path_provider)
- **image_picker 1.2.4** — verified publisher flutter.dev, October 2026, Android/iOS/Linux/macOS/web/Windows, 160 pub points, open Flutter issues tagged `p: image_picker` alongside recent commits in flutter/packages, Flutter plus federated picker implementations, Apache-2.0 and BSD-3-Clause. [Package and example](https://pub.dev/packages/image_picker)
- **permission_handler 13.0.2** — verified publisher baseflow.com, September 2026, Android/iOS/web/Windows, 160 pub points, roughly 130 open issues at the time of review with recent Android and Apple implementation releases, Flutter, meta and federated permission implementations, MIT. [Package and example](https://pub.dev/packages/permission_handler) · [Issues](https://github.com/Baseflow/flutter-permission-handler/issues)
- **url_launcher 6.3.3** — verified publisher flutter.dev, October 2026, Android/iOS/Linux/macOS/web/Windows, 160 pub points, open Flutter issues tagged `p: url_launcher` alongside recent commits in flutter/packages, Flutter plus federated launch implementations, BSD-3-Clause. [Package and example](https://pub.dev/packages/url_launcher)

The [Flutter packages commit log](https://github.com/flutter/packages/commits/main/)
shows activity across the monorepo. Package-specific issues live in the
[Flutter issue tracker](https://github.com/flutter/flutter/issues).

`^1.2.0` means `>=1.2.0 <2.0.0`. It admits stable versions such as 1.2.0,
1.2.1 and 1.6.0. It refuses 1.1.9 and 2.0.0. The Practice 11 constraint
`http: ^1.6.0` is used here, and `pubspec.lock` resolves it to **1.6.0**.
The lockfile records exact direct and transitive versions and their checksums,
so classmates and CI can build the app with the same dependencies.

Pub selected `cross_file 0.3.5+5` even though 0.4.0 was present.
`image_picker_platform_interface` and `file_selector_platform_interface`
both constrain it to 0.3.x. Upgrading it requires upstream compatibility.

## Levels 2–4 · Preferences, session and offline users

- The first Flutter frame uses the stored dark mode and city filter, read in
  `main()` before `runApp()`. The settings model updates the screen immediately
  and then persists each change.
- `prefs.setString('token', ...)` stores readable data in preferences. The legacy
  Android backend uses an XML preferences file, and Apple uses an NSUserDefaults
  plist. Android's default `SharedPreferencesAsync` backend uses DataStore.
  Access can depend on the OS and configuration, for example through a backup,
  root, or a connected debugging host for a debuggable app.
- On iOS, a Keychain entry may survive uninstall/reinstall. On Android, removing
  the secure screen lock can invalidate auth-bound Keystore keys. This depends on
  the key's options and is distinct from the plugin's default storage mode.
  Sign out explicitly deletes this app's token.
- The users repository writes the last successful GET to `Documents/users.json`.
  An offline request can return that list with its source marked as cache.
  A first offline request without a saved response displays Offline.

## Level 5 · Platform permissions

- On Android 11+, the first camera refusal can return `denied`. After the
  second refusal, further requests return `permanentlyDenied` without a system
  prompt. The app's dialog opens its own system settings page.
- On iOS, one refusal is enough for `permanentlyDenied`. The additional Photos
  access state is `limited`, meaning access to selected photos. A system
  restriction is represented by `restricted`.
- Photo selection may return null when canceled. The profile keeps the
  existing photo and stores a selected photo in Documents as `avatar.jpg`.
- User details launch `mailto:`, `tel:`, and `https:` URLs. Each launcher result
  is checked and a missing handler shows a message.

# Practice 13 · Where Things Go

## Baseline and file moves

The Practice 12 commit already grouped users, auth, settings and profile by
feature. The 15 move commits give the existing classes and tests their own files
inside that structure. The starting analyzer run passed. The inherited flow test
failed because the widget test host had no async shared-preferences backend.
The flow test now uses the screen's default unfiltered state and still verifies
Retry, single POST and navigation to the saved user.

Adding a direct HTTP import to the screen made `tool/check_layers.sh` print
`lib/features/users/users_screen.dart` and exit 1. The import was removed.

## Dependency seam and offline demo

The first line I cannot write when the model constructs its own repository is
the arrange step, `UsersModel(FakeUserRepository(fail: true))`, because the
constructor offers no seam for the test.

`main.dart` chooses the repository. The normal run uses `HttpUserRepository`
with the Practice 12 cache on supported platforms. The commented fake
composition was checked with the analyzer, and a headless widget run rendered
Leanne Graham and Ervin Howell with the same fake and no HTTP client.

## Widgets and deliberate failures

Extracted widgets can be const and rebuild as separate elements.
They appear by name in DevTools and can be pumped in isolation.

The headless run enabled Flutter's widget rebuild diagnostics and showed
`UsersHeader`, `UsersList` and `UserTile` by name. The city filter stays in
Settings, where it was in Practice 12. The longest `build()` is 57 lines.

Removing the error assignment made `NoConnection sets error` fail with an
expected `NoConnectionException` and actual `null`. Renaming Retry to
Try again made the screen test expect exactly one candidate and find zero.
Both changes were reverted.

## Numeric latitude crash

The planted fake passed user 1 (Leanne Graham) through the real JSON parser with
`address.geo.lat` set to the numeric value `-37.3159`.

1. Message — `double` could not be cast to `String`.
2. First application frame — #0, `Geo.fromJson` in `geo.dart:9:37`.
3. Path — `UsersModel.load` awaited the fake after an asynchronous suspension.
   The fake called `User.fromJson`, then `Address.fromJson`, then `Geo.fromJson`.

The Flutter test host reported this trace. Local paths are shown relative to
the project.

```text
The following _TypeError was thrown running a test:
type 'double' is not a subtype of type 'String' in type cast

When the exception was thrown, this was the stack:
#0      new Geo.fromJson (package:week11/features/users/geo.dart:9:37)
#1      new Address.fromJson (package:week11/features/users/address.dart:24:16)
#2      new User.fromJson (package:week11/features/users/user.dart:39:24)
#3      _MalformedFake.getAll (file:test/planted_lat_trace_test.dart:19:26)
<asynchronous suspension>
#4      UsersModel.load (package:week11/features/users/users_model.dart:26:22)
<asynchronous suspension>
#5      main.<anonymous closure> (file:test/planted_lat_trace_test.dart:30:5)
<asynchronous suspension>
#6      testWidgets.<anonymous closure>.<anonymous closure> (package:flutter_test/src/widget_tester.dart:192:15)
<asynchronous suspension>
#7      TestWidgetsFlutterBinding._runTestBody (package:flutter_test/src/binding.dart:1953:5)
<asynchronous suspension>
<asynchronous suspension>
(elided one frame from package:stack_trace)
```

Frame #0 is the right place to enforce the DTO's string contract. The HTTP
repository is the right place to translate an invalid server payload for the
model. The JSON regression keeps the strict cast, and the HTTP regression
expects `BadResponseException('users: lat is not a String')`. The latter test
failed on the previous generic detail and passed once the repository returned
the precise detail. The screen uses its generic response-error text.

# Practice 14 · Ship It

## Identity and build number

`1.0.0+1` is the starting version. The release is `1.0.1+2`. People see
`1.0.1` as the version name. Android and the store use `2` as the version
code to order updates. Every store upload needs a higher version code.
Both numbers come from `pubspec.yaml`. Gradle uses Flutter's minSdk, targetSdk,
versionCode and versionName. The split APKs use the pubspec version code so
About shows the same number in the bundle and ARM64 APK.

A native rebuild and reinstall are required for a changed Android version
because package metadata is written into the installed APK. A Dart hot restart
alone keeps the installed version. The hard-coded versionCode experiment
should be done in a scratch copy and verified on two separate installs.

## Signing

The local upload certificate uses the alias `upload`, RSA 2048, and a
10,000-day validity period. The keystore is outside the repository for this
session. The off-device backup location is pending. The release configuration
uses `android/key.properties`, which is excluded along with `*.jks`,
`*.keystore`, `env/*.local.json` and `releases/`. The history check
found no signing key or properties file.

On a machine without the key, generate it once outside the repo and keep both
the keystore and the password in durable private storage.

```sh
keytool -genkeypair -v -keystore ~/upload-keystore.jks -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

A holder of the private signing key could sign a fake update with
`kz.adil.users` for sideloaded installs. With Play App Signing, Google
verifies uploads with the upload certificate and signs delivered builds
with a separate app-signing key. A leaked upload key can be reset in Play
Console.

If signing material ever appears in Git, rotate the exposed key first.
For an agreed rewrite in a fresh clone, the two commands are:

```sh
git filter-repo --invert-paths --path path/to/upload-keystore.jks \
  --path week11/android/key.properties \
  --path week11-15/android/key.properties
git push --force --all origin && git push --force --tags origin
```

Restore the verified origin if `git filter-repo` removed it. Coordinate the
rewrite so collaborators reclone. The previous key should be treated as
exposed even after Git history is rewritten.

## Environments and diagnostics

`String.fromEnvironment` and `bool.fromEnvironment` read constants at
compilation. Shared preferences handle runtime changes. The debug override
recreates the users repository with the chosen HTTPS host. Each alternate
host has its own cache. The default host retains the Practice 12 cache.
Release and profile builds skip loading the override, and the Settings
control is guarded by `kDebugMode`.

Release without the prod file would report `local` and use the public default
host for this project. The staging invalid host gives a separate offline error
test. Removing `INTERNET` is a separate negative experiment to conduct on a
temporary release build and restore before any release is shared.

## Verification and symbols

- `flutter analyze --no-pub` reported no issues. Dart reported 49 files with
  zero formatting changes. `tool/check_layers.sh` exited successfully with
  empty output.
- `flutter test --no-pub` could not start its local runner in the workspace.
  The socket bind failed at `127.0.0.1` before any test ran.
- The launcher icon and native splash generators ran successfully.
- The direct split APK command did not reach compilation in the workspace.
  Gradle could not open its file-lock coordination socket. Android Studio
  successfully built the three split production APKs with the same flags.
- Android package metadata reports `kz.adil.users`, versionName `1.0.1`,
  versionCode `2`, minSdk 24, targetSdk 36 and the INTERNET permission.
- `apksigner verify --verbose` verified one signer and a valid APK Signature
  Scheme v2 signature on the ARM64 APK. The upload key uses RSA 2048.
  `keytool -printcert -jarfile` reported `Not a signed jar file` because the
  APK has a v2 signature with no JAR/v1 signature.
- The release ARM64 APK and all three symbol files are archived under
  `releases/1.0.1+2/`.

Without the symbols, a Dart AOT crash trace may only contain program
addresses and obfuscated function names. Use the exact same build and ABI
when restoring file names and frames.

```sh
flutter symbolize -i crash.txt \
  -d 'releases/1.0.1+2/symbols/app.android-arm64.symbols'
```

# Practice 15 · Interview Day

## Profile and repository

Signed-out review on December 9 in a separate browser session. A visitor sees
the name, existing avatar, KBTU bio, public Users project and GitStudy pins.
The repository description identifies the app and the ARM64 APK is in
[Users 1.0.1+2](https://github.com/ersQ11/flutter1/releases/tag/v1.0.1).
The public graph showed activity on several days, including in October and
November. Git history on the course branch also records work in batches.
A reviewer would see work across the semester, with more day-to-day detail in
the branch log. The exact 90-second student review and the classmate comparison
remain open. A classmate's profile URL was not provided.

Evidence: [list](docs/list.png) and [offline](docs/offline.png) are screenshots
rendered by Flutter from the actual Users screen. The demo repository supplied
two users for the first image and a simulated connection exception for the
second. The SHA audit of added filenames in local Git history found no
`key.properties`, `.jks`, `.keystore` or tracked `build/` paths.

## CV

[One-page CV (private PDF)](https://chatgpt.com/library?file_id=libfile_95cdd944bafc81918eb641fce7412b50&account_id=personal).
Authorized readers may need the PDF sent to them separately. LinkedIn was not
provided. The project claims are backed by [main.dart](lib/main.dart),
[user.dart](lib/features/users/user.dart), [users_cache.dart](lib/features/users/users_cache.dart),
[secure_store.dart](lib/core/storage/secure_store.dart), [test/](test/) and the release.

The hiring reviewer and the non-hiring reviewer have yet to answer
“What would you ask me first?” No feedback has been recorded.

## Interview and story practice

[INTERVIEW.md](INTERVIEW.md) contains the 20 answer drafts and three stories.
Only questions 10 and 14 were available verbatim in the task description.
The Lecture 15 slide check, ten timed rounds per person, five recorded answers
with two playback observations, and the group telling remain open.
Add stars after measuring spoken answers. The corridor questions are 10 and 14.

## Live-coding warm-ups

The three runnable examples came from empty Flutter scaffolds and were built for
web. First successful web compilations took 11.4 s, 8.5 s and 10.0 s respectively.
These are compiler timings. The Dart email and name rules also passed five
direct checks. The original 12-test project count comes from the Practice 14
run. The current environment prevented the Flutter test runner from opening
its loopback socket, so the previous suite and the new `flutter test` case
have no fresh runner result here.

| Warm-up | Working example | At minute 18, I would say |
|---|---|---|
| 1 | Shared count, two screens, and buttons on both | “I would verify that incrementing on the second screen also updates the first after Back.” |
| 2 | Injected fake, loading, failure and Retry, empty, and data | “I would exercise fail, retry, and empty, then check that an older request cannot overwrite a newer one.” |
| 3 | Two validators, controller disposal, and a plain validation test | “I would exercise a bad email first, then submit with valid input and verify the confirmation.” |

The table records implemented examples. Individual twenty-minute live
attempts and stalling points still need to be recorded. Repeat warm-up 2
two days after the timed first attempt, without opening the example, and
record both elapsed times and the difference.
