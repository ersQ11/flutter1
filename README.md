# Users — a Flutter REST client

Users is a mobile directory for browsing JSONPlaceholder contacts with an
offline cache. The Lab 2 app and Practice 15 submission live in [week11-15](week11-15/).

| Demo list | Offline with a clean cache |
|---|---|
| ![Two users in demo mode](week11-15/docs/list.png) | ![No connection message and Retry button](week11-15/docs/offline.png) |

## Run it

```sh
cd week11-15
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/prod.json
```

[Users 1.0.1+2 — download the ARM64 APK from Releases](https://github.com/ersQ11/flutter1/releases/tag/v1.0.1)

## Architecture

- [features/](week11-15/lib/features/) groups screens, ChangeNotifiers and repositories by feature.
- [core/api/](week11-15/lib/core/api/) uses HTTPS, a 10-second timeout and sealed API exceptions.
- [UserRepository](week11-15/lib/features/users/user_repository.dart) has real and fake implementations.
- [core/storage/](week11-15/lib/core/storage/) handles the secure demo token, while settings use preferences and users use a file cache.
- [test/](week11-15/test/) contains 12 model, error-mapping and widget tests.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| Flutter client, tests and Android release | @ersQ11 | Individual submission |

## Practice 15

[Interview questions and stories](week11-15/INTERVIEW.md) · [Warm-ups](week11-15/warmups/) · [Notes and evidence](week11-15/NOTES.md#practice-15--interview-day) · [Project decisions](week11-15/README.md#decisions)
