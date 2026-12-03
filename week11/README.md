# Users app

Practice 13 continues the Practice 11–12 Flutter users app on the
`practice-13` branch. The application still supports sign-in, settings, user
creation and browsing, and cached reads when the connection drops.

## Structure

- `lib/main.dart` wires storage, the API client and the repository into the app.
- `lib/core/` owns the HTTP client, exceptions and secure storage.
- `lib/features/` contains the users, auth, settings and profile features.
- `test/` mirrors the production modules and contains offline fixtures and fakes.
- `NOTES.md` includes the observed failures and the annotated latitude trace.

## Offline demo

In `lib/main.dart`, uncomment the fake import and the
`FakeUserRepository()` line, then comment out the `HttpUserRepository` block
and remove the now-unused Flutter foundation and users-cache imports.
Start the app and sign in normally to see two bundled users without an HTTP
request. Restore the real repository when finished.

## Verification

Run from `week11`. The checks below used cached dependencies and made no
external network requests. Run `flutter pub get --offline` first when setting
up a fresh copy with the packages already cached.

```text
$ flutter analyze --no-pub
Analyzing week11...
No issues found! (ran in 2.7s)

$ dart format .
Formatted 47 files (0 changed) in 0.06 seconds.

$ flutter test --no-pub --reporter expanded
00:01 +12: All tests passed!
Wall time: 2.37 seconds.

$ tool/check_layers.sh
```

The last command exited 0 with empty output.
