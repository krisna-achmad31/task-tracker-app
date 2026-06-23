import 'dart:io';

import 'package:dart_firebase_admin/dart_firebase_admin.dart';
import 'package:dart_firebase_admin/firestore.dart';

/// Builds the [Firestore] client used by the rest of the backend.
///
/// Centralizing this in one place means the *only* thing that changes
/// when moving from "local emulator" to "real Firebase project" (or
/// between two different Firebase projects) is environment variables -
/// no code in routes/ or repositories/ ever needs to know which mode it's
/// running in.
///
/// Recognized environment variables:
/// - FIREBASE_PROJECT_ID        (required) - your Firebase project id.
/// - GOOGLE_APPLICATION_CREDENTIALS (optional) - path to a service-account
///   JSON file. Required when NOT using the emulator and NOT running on
///   Google infrastructure (Cloud Run/Functions) with default credentials.
/// - FIRESTORE_EMULATOR_HOST    (optional) - e.g. "localhost:8080". When
///   set, the backend talks to the local Firestore emulator instead of a
///   real project, and no real credentials are required.
class FirestoreClientFactory {
  FirestoreClientFactory._(this.admin, this.firestore);

  final FirebaseAdminApp admin;
  final Firestore firestore;

  static FirestoreClientFactory? _instance;

  /// Returns a process-wide singleton so we don't open a new Firestore
  /// client per request - Dart Frog's `provider` middleware calls the
  /// factory lazily on first use and reuses the same instance afterwards
  /// (see routes/_middleware.dart).
  static FirestoreClientFactory instance() {
    return _instance ??= _initialize();
  }

  static FirestoreClientFactory _initialize() {
    final projectId = Platform.environment['FIREBASE_PROJECT_ID'];
    if (projectId == null || projectId.isEmpty) {
      throw StateError(
        'FIREBASE_PROJECT_ID is not set. Copy .env.example to .env (or '
        'export the variable directly) before starting the server.',
      );
    }

    final emulatorHost = Platform.environment['FIRESTORE_EMULATOR_HOST'];
    final serviceAccountPath = Platform.environment['GOOGLE_APPLICATION_CREDENTIALS'];

    final Credential credential;
    if (emulatorHost != null && emulatorHost.isNotEmpty) {
      // The emulator does not validate credentials, so Application
      // Default Credentials (which work even with no real GCP setup once
      // FIRESTORE_EMULATOR_HOST is present) are sufficient here. This
      // mirrors the documented behaviour of the official Node/Go/Python
      // Admin SDKs - if the installed dart_firebase_admin version needs
      // an explicit `admin.useEmulator()` call instead of relying on this
      // env var alone, check its CHANGELOG and add that call here.
      credential = Credential.fromApplicationDefaultCredentials();
    } else if (serviceAccountPath != null && serviceAccountPath.isNotEmpty) {
      credential = Credential.fromServiceAccount(File(serviceAccountPath));
    } else {
      throw StateError(
        'Neither FIRESTORE_EMULATOR_HOST nor GOOGLE_APPLICATION_CREDENTIALS '
        'is set. For local development, start the Firestore emulator '
        '(see README) and set FIRESTORE_EMULATOR_HOST=localhost:8080. For '
        'a real project, point GOOGLE_APPLICATION_CREDENTIALS at a '
        'service-account.json file.',
      );
    }

    final admin = FirebaseAdminApp.initializeApp(projectId, credential);
    final firestore = Firestore(admin);
    return FirestoreClientFactory._(admin, firestore);
  }

  Future<void> close() => admin.close();
}
