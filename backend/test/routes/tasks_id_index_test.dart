import 'dart:convert';

import 'package:backend/src/repositories/task_repository.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../routes/tasks/[id]/index.dart' as route;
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
    when(() => request.method).thenReturn(HttpMethod.get);
  });

  test('returns 200 with task detail when found', () async {
    final created = await repository.create(title: 'Find me', description: 'desc');

    final response = await route.onRequest(context, created.id);
    final body = jsonDecode(await response.body()) as Map<String, dynamic>;

    expect(response.statusCode, 200);
    expect(body['data']['id'], created.id);
    expect(body['data']['title'], 'Find me');
  });

  test('returns 404 when task does not exist', () async {
    final response = await route.onRequest(context, 'does-not-exist');
    final body = jsonDecode(await response.body()) as Map<String, dynamic>;

    expect(response.statusCode, 404);
    expect(body['error']['message'], contains('does-not-exist'));
  });

  test('rejects non-GET methods with 405', () async {
    when(() => request.method).thenReturn(HttpMethod.post);

    final response = await route.onRequest(context, 'any-id');

    expect(response.statusCode, 405);
  });
}
