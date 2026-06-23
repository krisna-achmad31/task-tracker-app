import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  return Response.json(
    body: {
      'service': 'task-tracker-backend',
      'status': 'ok',
      'endpoints': [
        'GET /tasks',
        'POST /tasks',
        'GET /tasks/:id',
        'PATCH /tasks/:id/status',
      ],
    },
  );
}
