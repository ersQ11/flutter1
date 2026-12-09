# Flutter live-coding warm-ups

Each folder is a standalone Flutter web app generated with `flutter create`.
To try one, open that folder and run `flutter pub get`, then
`flutter run -d chrome`. All three were verified with `flutter build web`.

| Folder | What to try |
|---|---|
| [counter](counter/) | Increment, open details, increment again, and return. Both screens read the same `ChangeNotifier`. |
| [shared_list](shared_list/) | Loading appears before data, **Simulate error** opens the Retry state, **Empty** shows no users, and **Retry** or **Load** restores the list. |
| [validated_form](validated_form/) | Submit blank or malformed fields to see errors, then correct both and save. Run `flutter test` for the plain email-validation rule. |

The [practice record](../NOTES.md#practice-15--interview-day) records the
build checks and the outstanding timed attempts.
