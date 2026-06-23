# Flutter App - Task Tracker

## Features

- **Task List** - title, truncated description, status badge; pull to
  refresh; quick status toggle right from the list item.
- **Add Task** - form with client-side validation (instant) backed by the
  same rules the server enforces (`task_shared.Task.validateInput`).
- **Task Detail** - full description, timestamps, mark Done/Pending.
- Loading / empty / error states handled explicitly everywhere data is
  fetched - see `lib/core/widgets/`.
- Offline fallback: if the last successful task list is cached and a
  fetch fails due to connectivity, the cached list is shown with a
  banner instead of a blank error screen.

## Architecture

```
lib/
  core/          network client, typed exceptions, theme, reusable widgets
  domain/        TaskRepository interface + thin usecases
  data/          Dio-based remote source, SharedPreferences local cache,
                 TaskRepositoryImpl (orchestrates both + offline fallback)
  presentation/  Cubits (one per screen-level concern) + Pages + Widgets
  app.dart       composition root (DI wiring)
  main.dart      entrypoint (constructs the repository, calls runApp)
```

Dependency direction: `presentation -> domain -> data`. Presentation
never imports `dio`, `shared_preferences`, or anything from `data/`
directly - it only knows about usecases and the typed exceptions in
`core/network/app_exceptions.dart`. This is what makes the Cubits
testable with mocked usecases instead of a real network stack (see
`test/presentation/cubit/`).

`Task` and `TaskStatus` are not redefined here - they come from
`../packages/task_shared`, the same package the Dart Frog backend uses.
Same for the title/description validation rule.

## State management: Cubit (flutter_bloc)

See the root `README.md` "State management" section for the full
comparison against Riverpod/Provider. Short version: Cubit's explicit
state classes map directly onto the test's "handle loading/empty/error"
requirement, and `bloc_test` makes the trickier flows in this app
(optimistic update + rollback, offline-cache fallback) easy to assert on
as a sequence of emitted states.

Three Cubits, scoped deliberately differently:
- `TaskListCubit` - provided at the app root (`app.dart`), because the
  list page sits at the bottom of the navigation stack for the whole
  session.
- `AddTaskCubit`, `TaskDetailCubit` - provided per-page (inside
  `AddTaskPage`/`TaskDetailPage`'s own `build()`), since they're only
  relevant while that specific screen is open.

## Networking

`ApiClient` (thin Dio wrapper, no app-specific knowledge) ->
`TaskRemoteDataSource` (knows this backend's JSON envelope and maps
`DioException` -> typed `AppException`s) -> `TaskRepositoryImpl`
(combines remote + local cache).

Typed exceptions (`core/network/app_exceptions.dart`):
`NetworkException`, `ServerException`, `NotFoundException`,
`ValidationException` (carries field errors), `OfflineFallbackException`
(carries cached data), `UnknownException`. Presentation code switches on
these, never on raw Dio types - Dio is fully contained in `data/`.

## Pointing at a backend

Default: `http://10.0.2.2:8080` on Android emulators,
`http://localhost:8080` everywhere else (iOS simulator/web/desktop) -
both assume `dart_frog dev` running on the same machine.

Override at build/run time:
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.23:8080
```
(needed for a physical device, which can't reach your laptop's
`localhost` - use your machine's LAN IP instead).

See `lib/core/constants/app_config.dart`.

## Testing

```bash
flutter pub get
flutter test
```

Coverage:
- `test/domain/usecases/` - usecases delegate correctly to the repository
- `test/data/repositories/` - `TaskRepositoryImpl`, including the offline
  fallback and cache-sync-on-write paths
- `test/presentation/cubit/` - all three Cubits, via `bloc_test`
- `test/presentation/pages/task_list_page_test.dart` - widget test for
  loading/empty/populated/error states

I could not run `flutter test` myself while writing this (no Flutter SDK
in my authoring environment) - this is the first thing to run locally.

## Known gaps / honest limitations

- No pagination/infinite scroll in the UI (backend doesn't support it
  either on the Dart Frog side - see backend README).
- Offline support is read-only: a failed `getTasks()` falls back to
  cache; a failed create/update just fails (no write queue/sync). Said
  out loud so it isn't oversold as more than it is.
- `CardThemeData` in `core/theme/app_theme.dart` assumes a Flutter
  version with that (relatively recent) rename from `CardTheme` - revert
  if your SDK predates it.
