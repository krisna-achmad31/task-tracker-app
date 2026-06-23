import 'package:backend/src/repositories/task_repository.dart';
import 'package:backend/src/utils/api_error.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:task_shared/task_shared.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.get => await _getTasks(context),
    HttpMethod.post => await _createTask(context),
    _ => Response(statusCode: 405),
  };
}

Future<Response> _getTasks(RequestContext context) async {
  final repository = context.read<TaskRepository>();
  final tasks = await repository.getAll();

  return Response.json(
    body: {
      'data': tasks.map((task) => task.toJson()).toList(),
      'meta': {'total': tasks.length},
    },
  );
}

Future<Response> _createTask(RequestContext context) async {
  final body = await context.request.json();
  if (body is! Map) {
    return ApiError.badRequest('Request body must be a JSON object').toResponse();
  }

  final title = body['title'] as String?;
  final description = body['description'] as String?;

  final validation = Task.validateInput(title: title, description: description);
  if (validation.hasErrors) {
    return ApiError.badRequest('Validation failed', validation.fieldErrors).toResponse();
  }

  final repository = context.read<TaskRepository>();
  final task = await repository.create(
    title: title!.trim(),
    description: description!.trim(),
  );

  return Response.json(statusCode: 201, body: {'data': task.toJson()});
}
