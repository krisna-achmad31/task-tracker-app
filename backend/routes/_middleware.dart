import 'dart:io';

import 'package:backend/src/firebase/firestore_client_factory.dart';
import 'package:backend/src/repositories/firestore_task_repository.dart';
import 'package:backend/src/repositories/task_repository.dart';
import 'package:backend/src/utils/api_error.dart';
import 'package:dart_frog/dart_frog.dart';

/// Applies to every route in this app (root `_middleware.dart` is global).
///
/// Responsibilities, in order:
/// 1. CORS headers - harmless for native mobile clients, but means this
///    same backend can also be hit from a browser (e.g. while poking at
///    it with a REST client or a Flutter Web build) without extra setup.
/// 2. Dependency injection - a single [TaskRepository] instance is created
///    lazily on first use and handed to every route handler via
///    `context.read<TaskRepository>()`. Routes never import Firestore
///    directly, which is what makes them testable with a fake repository.
/// 3. Error handling - routes mostly return [ApiError] as a [Response]
///    directly via `error.toResponse()` (see routes/tasks/), which keeps
///    them unit-testable in isolation. The `on ApiError catch` below is a
///    safety net for the rare case something still throws one (e.g. a
///    future repository method), and any other uncaught exception
///    (unexpected, "something broke" errors - a Firestore outage, a bug)
///    is turned into a consistent JSON 500 instead of an opaque error or a
///    leaked stack trace.
Handler middleware(Handler handler) {
  return handler
      .use(_errorHandlingMiddleware)
      .use(_corsMiddleware)
      .use(provider<TaskRepository>((context) {
        final firestore = FirestoreClientFactory.instance().firestore;
        return FirestoreTaskRepository(firestore);
      }));
}

Middleware get _corsMiddleware => (handler) {
      return (context) async {
        if (context.request.method == HttpMethod.options) {
          return Response(headers: _corsHeaders);
        }
        final response = await handler(context);
        return response.copyWith(headers: {...response.headers, ..._corsHeaders});
      };
    };

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PATCH, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
};

Middleware get _errorHandlingMiddleware => (handler) {
      return (context) async {
        try {
          return await handler(context);
        } on ApiError catch (error) {
          return Response.json(statusCode: error.statusCode, body: error.toJson());
        } on FormatException catch (error) {
          // Thrown by Task.fromJson / TaskStatus.fromValue on bad payloads.
          return Response.json(
            statusCode: 400,
            body: {
              'error': {'message': 'Malformed request body: ${error.message}'},
            },
          );
        } catch (error, stackTrace) {
          stderr.writeln('Unhandled error: $error\n$stackTrace');
          return Response.json(
            statusCode: 500,
            body: {
              'error': {'message': 'Internal server error'},
            },
          );
        }
      };
    };
