import 'package:dart_frog/dart_frog.dart';

/// Thrown by repositories/routes to signal an error that should be turned
/// into a specific HTTP status code + JSON body, instead of bubbling up
/// as an unhandled exception (which the error middleware turns into an
/// opaque 500).
class ApiError implements Exception {
  const ApiError(this.statusCode, this.message, [this.details]);

  factory ApiError.notFound(String message) => ApiError(404, message);
  factory ApiError.badRequest(String message, [Map<String, String>? details]) =>
      ApiError(400, message, details);

  final int statusCode;
  final String message;
  final Map<String, String>? details;

  Map<String, dynamic> toJson() => {
        'error': {
          'message': message,
          'details': details,
        },
      };

  @override
  String toString() => 'ApiError($statusCode, $message)';
}

extension ApiErrorResponse on ApiError {
  /// Builds the [Response] this error represents, so route handlers can
  /// `return error.toResponse();` directly - no throw/catch needed for the
  /// common "client sent something invalid" case, which keeps every route
  /// independently unit-testable without spinning up the middleware chain.
  Response toResponse() => Response.json(statusCode: statusCode, body: toJson());
}
