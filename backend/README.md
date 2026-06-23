# Backend - Dart Frog + Cloud Firestore

REST API for the Task Tracker App. Dart Frog handles HTTP routing,
validation, and error shaping; Cloud Firestore is the actual data store.

## Why Dart Frog in front of Firestore (not Flutter -> Firestore directly)

The test brief explicitly evaluates networking, serialization, error
handling, and async flow via REST endpoints. Wiring Flutter directly to
`cloud_firestore` would make all of that invisible - the plugin handles
serialization and transport for you, which is great for shipping fast but
leaves nothing to demonstrate for *this specific test*. A thin REST layer
in front of Firestore keeps the contract the test asks for while still
using the Firebase/Firestore stack already in use elsewhere.

## Why `dart_firebase_admin`, not raw Firestore REST calls

There are three ways a Dart server can talk to Firestore:

1. **`dart_firebase_admin`** (Invertase) - idiomatic client:
   `firestore.collection('tasks').doc(id).get()`. **Used here.**
2. The brand-new **official** `firebase_admin_sdk` package - Google
   announced experimental Dart support for Cloud Functions/Admin SDK
   around mid-2026. Same idiomatic shape, but "Experimental" felt like
   the wrong thing to bet a submission deadline on.
3. **Manual REST calls** to Firestore's REST API via `googleapis` +
   a service-account-issued OAuth token. Most "guaranteed correct" since
   it's Google's own generated client, but verbose, and loses the nice
   collection/document API entirely.

(1) was the choice once it was clear the alternative being discussed
("must it be REST?") was about *this* layer, not about the Flutter<->Dart
Frog contract - `dart_firebase_admin` is a normal method-call client, not
HTTP requests you construct by hand.

## Layout

```
routes/
  index.dart              GET / (health/info)
  _middleware.dart        DI (TaskRepository) + CORS + error handling
  tasks/
    index.dart            GET /tasks, POST /tasks
    [id]/
      index.dart           GET /tasks/:id
      status.dart          PATCH /tasks/:id/status
lib/src/
  firebase/firestore_client_factory.dart   Firestore client bootstrap
  repositories/task_repository.dart        abstract interface
  repositories/firestore_task_repository.dart  Firestore implementation
  utils/api_error.dart                     consistent error -> Response shape
test/
  fakes/fake_task_repository.dart          in-memory repo for tests
  routes/                                  route handler unit tests
```

Routes return `ApiError(...).toResponse()` directly for expected failures
(bad input, not found) rather than throwing - that's a deliberate choice
so every route is unit-testable on its own (see `test/routes/`) without
needing the full middleware chain running. The global `_middleware.dart`
still has an `on ApiError catch` as a safety net, plus a catch-all for
anything genuinely unexpected (turned into a 500 instead of leaking a
stack trace).

## Configuration

All via environment variables (`.env.example` has the full list):

| Variable | Required | Purpose |
|---|---|---|
| `FIREBASE_PROJECT_ID` | Always | Firebase project id (any string works for emulator-only use) |
| `FIRESTORE_EMULATOR_HOST` | For local dev | e.g. `localhost:8080` - routes Firestore calls to the local emulator |
| `GOOGLE_APPLICATION_CREDENTIALS` | For real project | Path to a service-account JSON (never commit this file) |

Dart Frog does not read `.env` files itself - either `export` the
variables in your shell, or use a tool like `direnv`, or pass them
through your IDE's run configuration.

## Firestore document shape

```json
// collection: tasks, document id: Firestore auto-id
{
  "title": "string",
  "description": "string",
  "status": "pending" | "done",
  "createdAt": "ISO-8601 string",
  "updatedAt": "ISO-8601 string"
}
```

`createdAt`/`updatedAt` are stored as plain strings (matching
`Task.toJson()` from `task_shared`) rather than native Firestore
`Timestamp` values - see the doc comment on
`FirestoreTaskRepository` for the reasoning and the trade-off (no native
Firestore range queries on those fields, which this app doesn't need).

## Error response shape

```json
{ "error": { "message": "human-readable message", "details": { "title": "Title is required" } } }
```

`details` is present (and field-keyed) for `400` validation errors, and
`null` otherwise.

## Testing

```bash
dart pub get
dart test
```

Route handlers are tested with `mocktail`-mocked `RequestContext`/
`Request` and a `FakeTaskRepository` (in-memory, no Firestore needed) -
this is the standard documented Dart Frog testing pattern. I could not
actually execute `dart test` while authoring this (no Dart SDK in my
environment) - this is the first thing to run after cloning.

## Known gaps / honest limitations

- Pagination is not implemented on this backend (the earlier Node mock
  in `../backend-node-mock` has `?page=&limit=` if you want to compare).
- `backend/Dockerfile` was hand-written, not generated via
  `dart_frog build` (CLI unavailable in my authoring environment) -
  regenerate and diff if it doesn't build.
- No automated test against a real/emulated Firestore instance - the
  `FirestoreTaskRepository` itself is exercised only by manual testing
  you'll do locally, not by `dart test` (which uses the fake repository
  instead, by design, to stay fast and not require the emulator running
  in CI).
