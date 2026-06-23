import 'dart:convert';

import 'package:backend/src/repositories/task_repository.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../routes/tasks/[id]/status.dart' as route;
import '../fakes/fake_task_repository.dart';

class _MockRequestContext extends Mock implements RequestContext {}

class _MockRequest extends Mock implements Request {}

void main() {
  late _MockRequestContext context;
  late _MockRequest request;
  late FakeTaskRepository repository;

  setUp(() {
    context = _MockRequestContext();
    request = _MockRequest();
    repository = FakeTaskRepository();

    when(() => context.request).thenReturn(request);
    when(() => context.read<TaskRepository>()).thenReturn(repository);
    when(() => request.method).thenReturn(HttpMethod.patch);
  });

  test('updates status to done and returns 200', () async {
    final created = await repository.create(title: 'Task', description: 'desc');
    when(() => request.json()).thenAnswer((_) async => {'status': 'done'});

    final response = await route.onRequest(context, created.id);
    final body = jsonDecode(await response.body()) as Map<String, dynamic>;

    expect(response.statusCode, 200);
    expect(body['data']['status'], 'done');
  });

  test('returns 400 for an invalid status value', () async {
    final created = await repository.create(title: 'Task', description: 'desc');
    when(() => request.json()).thenAnswer((_) async => {'status': 'archived'});

    final response = await route.onRequest(context, created.id);
    final body = jsonDecode(await response.body()) as Map<String, dynamic>;

    expect(response.statusCode, 400);
    expect(body['error']['details']['status'], isNotNull);
  });

  test('returns 404 when task does not exist', () async {
    when(() => request.json()).thenAnswer((_) async => {'status': 'done'});

    final response = await route.onRequest(context, 'does-not-exist');

    expect(response.statusCode, 404);
  });

  test('rejects non-PATCH methods with 405', () async {
    when(() => request.method).thenReturn(HttpMethod.get);

    final response = await route.onRequest(context, 'any-id');

    expect(response.statusCode, 405);
  });
}
