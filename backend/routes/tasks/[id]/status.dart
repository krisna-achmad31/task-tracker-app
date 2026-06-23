import 'package:backend/src/repositories/task_repository.dart';
import 'package:backend/src/utils/api_error.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:task_shared/task_shared.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  if (context.request.method != HttpMethod.patch) {
    return Response(statusCode: 405);
  }

  final body = await context.request.json();
  if (body is! Map) {
    return ApiError.badRequest('Request body must be a JSON object').toResponse();
  }

  final rawStatus = body['status'] as String?;
  final status = TaskStatus.tryFromValue(rawStatus);
  if (status == null) {
    return ApiError.badRequest(
      'Validation failed',
      {'status': 'status must be one of: pending, done'},
    ).toResponse();
  }

  final repository = context.read<TaskRepository>();
  final updated = await repository.updateStatus(id, status);

  if (updated == null) {
    return ApiError.notFound('Task with id "$id" was not found').toResponse();
  }

  return Response.json(body: {'data': updated.toJson()});
}
