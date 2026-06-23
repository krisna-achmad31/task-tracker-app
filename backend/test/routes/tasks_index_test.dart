import 'dart:convert';

import 'package:backend/src/repositories/task_repository.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

import '../../routes/tasks/index.dart' as route;
import '../fakes/fake_task_repository.dart';

// NOTE: this follows the standard Dart Frog testing pattern of mocking
// RequestContext/Request with mocktail (see README for sources). It has
// not been executed against a real `dart test` run in the environment
// these files were authored in (no Dart SDK available there) - run
// `dart test` locally as the first sanity check after `dart pub get`.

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
  });

  group('GET /tasks', () {
    test('returns empty list with 200 when no tasks exist', () async {
      when(() => request.method).thenReturn(HttpMethod.get);

      final response = await route.onRequest(context);
      final body = jsonDecode(await response.body()) as Map<String, dynamic>;

      expect(response.statusCode, 200);
      expect(body['data'], isEmpty);
      expect(body['meta']['total'], 0);
    });

    test('returns 200 with seeded tasks', () async {
      await repository.create(title: 'Task A', description: 'Desc A');
      when(() => request.method).thenReturn(HttpMethod.get);

      final response = await route.onRequest(context);
      final body = jsonDecode(await response.body()) as Map<String, dynamic>;

      expect(response.statusCode, 200);
      expect((body['data'] as List).length, 1);
      expect(body['data'][0]['title'], 'Task A');
    });
  });

  group('POST /tasks', () {
    test('creates a task and returns 201 with pending status', () async {
      when(() => request.method).thenReturn(HttpMethod.post);
      when(() => request.json()).thenAnswer(
        (_) async => {'title': 'New task', 'description': 'New description'},
      );

      final response = await route.onRequest(context);
      final body = jsonDecode(await response.body()) as Map<String, dynamic>;

      expect(response.statusCode, 201);
      expect(body['data']['status'], 'pending');
      expect(body['data']['title'], 'New task');
    });

    test('returns 400 when title and description are missing', () async {
      when(() => request.method).thenReturn(HttpMethod.post);
      when(() => request.json()).thenAnswer((_) async => <String, dynamic>{});

      final response = await route.onRequest(context);
      final body = jsonDecode(await response.body()) as Map<String, dynamic>;

      expect(response.statusCode, 400);
      expect(body['error']['details']['title'], isNotNull);
      expect(body['error']['details']['description'], isNotNull);
    });
  });

  test('rejects unsupported HTTP methods with 405', () async {
    when(() => request.method).thenReturn(HttpMethod.delete);

    final response = await route.onRequest(context);

    expect(response.statusCode, 405);
  });
}
