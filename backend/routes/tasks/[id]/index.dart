import 'package:backend/src/repositories/task_repository.dart';
import 'package:backend/src/utils/api_error.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  final repository = context.read<TaskRepository>();
  final task = await repository.getById(id);

  if (task == null) {
    return ApiError.notFound('Task with id "$id" was not found').toResponse();
  }

  return Response.json(body: {'data': task.toJson()});
}
