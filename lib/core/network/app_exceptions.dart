import 'package:task_shared/task_shared.dart';

/// Base type for every recoverable error this app knows how to handle.
///
/// Routes/Cubits switch on the concrete subtype (or just read [message])
/// rather than inspecting raw [DioException]s - that keeps Dio an
/// implementation detail of the data layer, never leaking into
/// presentation code.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// No connectivity, DNS failure, connection refused, timeouts, etc.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection. Please check your network and try again.',
  ]);
}

/// 5xx, or any response we genuinely didn't expect the shape of.
class ServerException extends AppException {
  const ServerException([
    super.message = 'Something went wrong on the server. Please try again later.',
  ]);
}

/// 404 - the task no longer exists (e.g. deleted by another client).
class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'The requested task could not be found.',
  ]);
}

/// 400 with field-level validation errors from the backend. Kept distinct
/// from [ServerException] because the UI renders [fieldErrors] inline on
/// the form instead of a generic error banner.
class ValidationException extends AppException {
  const ValidationException(
    this.fieldErrors, [
    super.message = 'Please check the form and try again.',
  ]);

  final Map<String, String> fieldErrors;
}

/// Anything that doesn't fit the above - kept narrow on purpose so new
/// failure modes get a real type instead of being silently swallowed here.
class UnknownException extends AppException {
  const UnknownException([super.message = 'An unexpected error occurred.']);
}

/// Network call failed, but a previous successful fetch was cached - the
/// repository throws this so the Cubit can show the cached data with an
/// "offline" indicator instead of a blank error screen. See
/// TaskRepositoryImpl.getTasks().
class OfflineFallbackException extends AppException {
  const OfflineFallbackException(
    this.cachedTasks, [
    super.message = "You're offline. Showing previously loaded tasks.",
  ]);

  final List<Task> cachedTasks;
}
