# Practice 15 · Junior Flutter interview

Each answer follows definition, project example, and one deeper detail.
Questions 10 and 14 follow the assignment. The other prompts are a practice
bank reconstructed from project topics while the Lecture 15 slides are
unavailable. Add ★ after a timed answer exceeds 40 seconds or starts with
“it depends”.

## 1. What is a widget?

A widget is an immutable description of a piece of the UI. In [user_tile.dart](lib/features/users/widgets/user_tile.dart), a widget describes how a user row appears. Flutter can update the existing element when the widget's type and key match.

## 2. StatelessWidget versus StatefulWidget

A StatelessWidget builds from its inputs and context, while a StatefulWidget has a separate mutable State object. [login_screen.dart](lib/features/auth/login_screen.dart) and [login_screen_state.dart](lib/features/auth/login_screen_state.dart) split the sign-in screen from its form state and controllers. The same State can survive many replacements of its widget configuration.

## 3. What does setState do?

Calling `setState` runs a synchronous callback and marks the State's element for rebuilding. [profile_screen_state.dart](lib/features/profile/profile_screen_state.dart) calls it when the local avatar changes. Keep asynchronous work outside the callback and check that the State is mounted before applying its result.

## 4. What is BuildContext?

A BuildContext identifies a widget's location in the element tree. In [users_screen.dart](lib/features/users/users_screen.dart), I use it to find the nearest navigator and the providers above the screen. A context only sees inherited values above its location, so a widget can build a provider that its own build context cannot read.

## 5. What happens when you use await?

`await` suspends the current async function until its Future completes. [users_model.dart](lib/features/users/users_model.dart) notifies listeners that loading began, then awaits the repository result. While the Future is pending, the UI isolate can process events, but synchronous computation before or after the await still runs on that isolate.

## 6. Why check mounted?

`mounted` tells you if a State or context is still attached to the widget tree. [user_detail_screen.dart](lib/features/users/user_detail_screen.dart) checks `context.mounted` after an asynchronous launch or clipboard call before showing feedback. The route can be popped while that call is pending, making its old context invalid for ancestor lookup.

## 7. How do you navigate and return data?

The Navigator keeps a stack of routes, and pushing a route returns a Future that completes when the route is popped. [new_user_screen_state.dart](lib/features/users/new_user_screen_state.dart) pops the completed form after saving, and [users_screen.dart](lib/features/users/users_screen.dart) opens the route. For a picker or edit dialog, the caller can await a typed result from `push<T>` that the destination supplies with `pop(result)`.

## 8. How do you validate a Flutter form?

A Form validates its fields through callbacks that return either an error string or null. [login_screen_state.dart](lib/features/auth/login_screen_state.dart) checks the FormState before calling the auth model. Controllers belong to the State lifetime, so a rebuild preserves what the user typed and disposal releases their resources.

## 9. What does ChangeNotifier do?

ChangeNotifier lets consumers subscribe to updates triggered by `notifyListeners`. [users_model.dart](lib/features/users/users_model.dart) notifies subscribers before and after a load so the screen can represent each state. The model also guards late notifications after disposal because its pending repository Future can still finish.

## 10. What is the difference between watch, read, and select?

`watch` subscribes to a provided value, `read` retrieves it without subscribing, and `select` subscribes to a projection of it. The list observes its model in [users_screen.dart](lib/features/users/users_screen.dart), while [main.dart](lib/main.dart) reads dependencies when constructing the repository and selects just the host override. A dark-mode change can notify the settings listeners without rebuilding the host-selection subtree, because the selected host value stays equal.

## 11. Why have a repository interface?

A repository interface defines the data operations the feature can request. In [user_repository.dart](lib/features/users/user_repository.dart), the contract lets UsersModel work with either HTTP or the demo fake. Dependency injection makes loading and failure deterministic in a unit test without starting a server.

## 12. What is REST in this application?

REST organizes an API around resources exchanged through HTTP. [http_user_repository.dart](lib/features/users/http_user_repository.dart) gets `/users/1` and posts drafts to `/users`. The repository expects 200 for reads and 201 for creation, and JSONPlaceholder only simulates persistence on POST.

## 13. How do you handle HTTP errors?

An API boundary maps low-level failures into outcomes that the rest of the app can handle. [api_client.dart](lib/core/api/api_client.dart) maps status and transport errors, and [users_screen.dart](lib/features/users/users_screen.dart) renders a message for each supported type. A request timeout has no HTTP status, so its handling starts in the transport path rather than the status switch.

## 14. How can JSON integers and doubles differ?

Dart's JSON decoder can return an `int` or `double` for a JSON number, and a quoted numeric value decodes as a String. In [user.dart](lib/features/users/user.dart) the ID must be an int, and in [geo.dart](lib/features/users/geo.dart) the API's coordinate strings are parsed into doubles. For a contract that permits either numeric representation I would use `(value as num).toDouble()`, while this repository deliberately rejects a numeric latitude because the endpoint contract specifies a string.

## 15. How does the offline cache work?

An offline cache keeps a local copy of a successful response for later use. [http_user_repository.dart](lib/features/users/http_user_repository.dart) falls back to the file from [users_cache.dart](lib/features/users/users_cache.dart) after a connection failure and marks the result as cached. The cache writes to a temporary file before renaming it, so an incomplete write does not replace the previous copy.

## 16. When should you use preferences and secure storage?

Preferences hold ordinary settings, and secure storage is intended for sensitive values such as session tokens. [settings_model.dart](lib/features/settings/settings_model.dart) stores theme and city preferences, while [secure_store.dart](lib/core/storage/secure_store.dart) reads and writes the local demo token. The sign-out path deletes the secure value explicitly so app startup cannot restore that session.

## 17. What is a fake compared to a mock HTTP client?

A fake is a working stand-in for a dependency, while a mock HTTP client lets a test script responses at the network boundary. [users_model_test.dart](test/features/users/users_model_test.dart) uses the fake repository and [user_repository_test.dart](test/features/users/user_repository_test.dart) scripts HTTP status codes with MockClient. These seams check different layers, so a passing model test does not verify how a 404 response is mapped.

## 18. What is a widget test?

A widget test builds a Flutter widget tree and drives it through interactions in the test host. [users_screen_test.dart](test/features/users/users_screen_test.dart) checks the error view and the loading state after Retry. A controlled dependency lets the test hold the second response pending long enough to assert the intermediate spinner.

## 19. How does a release build receive configuration?

Compile-time Dart defines supply environment values to the build. [env.dart](lib/core/env.dart) reads the host and fake-data flag, while [prod.json](env/prod.json) supplies the production build values. Dart defines are part of the compiled app, so production secrets belong behind a server boundary.

## 20. What do version numbers and Android signing do?

The version name is user-facing, and the Android version code decides whether an APK can be an update. [pubspec.yaml](pubspec.yaml) defines `1.0.1+2`, and [build.gradle.kts](android/app/build.gradle.kts) uses Flutter's version properties and release signing config. Android also checks the signing identity, so a higher build number signed with an unrelated key cannot replace an APK with the same app ID.

## Bug story

During the Practice 13 trace exercise, I fed the app a numeric latitude and
the loading flow failed with a type error. My first place to investigate would
have been the asynchronous load because that was where the failure surfaced.
The first app frame in the captured trace was `Geo.fromJson`, where the code
expected a string and got a double. I validated the contract at the HTTP
repository boundary and added the regression test in commit `180ede6`, so
the UI can display a bad-response message. My habit is to read the first app
frame, save the smallest failing payload, and reproduce it in a test before
changing the parser.

## Design decision

I gave ApiClient an injectable HTTP client. One option was to instantiate the
client inside every API method. That would hide construction from callers
but move the test seam to the network, where it would be harder to simulate a
404, a socket failure, or a timeout consistently. With one client dependency,
`main.dart` owns production wiring and tests can supply controlled responses.
The trade-off is that its owner also needs a clear place to close it.

## What I would change

I would write the fake repository and four list-state examples before the
first integration with JSONPlaceholder. I would use fixed loading, error,
empty, and data inputs for the UI, then cover the server schema with two
fixtures: a valid response and a payload with a bad coordinate. That would make
the offline case available on the first demo and catch parser problems before
they appeared as screen failures.
