import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_shared/task_shared.dart';
import 'package:task_tracker_app/core/network/app_exceptions.dart';
import 'package:task_tracker_app/data/datasources/task_local_data_source.dart';
import 'package:task_tracker_app/data/datasources/task_remote_data_source.dart';
import 'package:task_tracker_app/data/repositories/task_repository_impl.dart';

class _MockRemote extends Mock implements TaskRemoteDataSource {}

class _MockLocal extends Mock implements TaskLocalDataSource {}

Task _buildTask({String id = 't1', TaskStatus status = TaskStatus.pending}) {
  final now = DateTime.utc(2026, 6, 1);
  return Task(
    id: id,
    title: 'Title $id',
    description: 'Description',
    status: status,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(<Task>[]);
  });

  late _MockRemote remote;
  late _MockLocal local;
  late TaskRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    repository = TaskRepositoryImpl(remote: remote, local: local);

    when(() => local.cacheTasks(any())).thenAnswer((_) async {});
  });

  group('getTasks', () {
    test('returns and caches remote tasks on success', () async {
      final tasks = [_buildTask()];
      when(() => remote.getTasks()).thenAnswer((_) async => tasks);

      final result = await repository.getTasks();

      expect(result, tasks);
      verify(() => local.cacheTasks(tasks)).called(1);
    });

    test('falls back to cache wrapped in OfflineFallbackException on NetworkException', () async {
      final cached = [_buildTask(id: 'cached')];
      when(() => remote.getTasks()).thenThrow(const NetworkException());
      when(() => local.getCachedTasks()).thenReturn(cached);

      await expectLater(
        repository.getTasks(),
        throwsA(
          isA<OfflineFallbackException>().having(
            (e) => e.cachedTasks,
            'cachedTasks',
            cached,
          ),
        ),
      );
    });

    test('rethrows NetworkException when no cache is available', () async {
      when(() => remote.getTasks()).thenThrow(const NetworkException());
      when(() => local.getCachedTasks()).thenReturn(null);

      await expectLater(repository.getTasks(), throwsA(isA<NetworkException>()));
    });

    test('propagates non-network exceptions without touching the cache', () async {
      when(() => remote.getTasks()).thenThrow(const ServerException());

      await expectLater(repository.getTasks(), throwsA(isA<ServerException>()));
      verifyNever(() => local.getCachedTasks());
    });
  });

  group('createTask', () {
    test('inserts the new task into an existing cache', () async {
      final existing = [_buildTask(id: 'old')];
      final created = _buildTask(id: 'new');
      when(() => remote.createTask(title: 'T', description: 'D'))
          .thenAnswer((_) async => created);
      when(() => local.getCachedTasks()).thenReturn(existing);

      final result = await repository.createTask(title: 'T', description: 'D');

      expect(result, created);
      verify(() => local.cacheTasks([created, ...existing])).called(1);
    });

    test('does not touch the cache when nothing is cached yet', () async {
      final created = _buildTask(id: 'new');
      when(() => remote.createTask(title: 'T', description: 'D'))
          .thenAnswer((_) async => created);
      when(() => local.getCachedTasks()).thenReturn(null);

      await repository.createTask(title: 'T', description: 'D');

      verifyNever(() => local.cacheTasks(any()));
    });
  });

  group('updateTaskStatus', () {
    test('replaces the matching task in the cache', () async {
      final original = _buildTask(id: 't1', status: TaskStatus.pending);
      final updated = _buildTask(id: 't1', status: TaskStatus.done);
      final other = _buildTask(id: 't2');
      when(() => remote.updateTaskStatus('t1', TaskStatus.done)).thenAnswer((_) async => updated);
      when(() => local.getCachedTasks()).thenReturn([original, other]);

      final result = await repository.updateTaskStatus('t1', TaskStatus.done);

      expect(result, updated);
      verify(() => local.cacheTasks([updated, other])).called(1);
    });
  });
}
