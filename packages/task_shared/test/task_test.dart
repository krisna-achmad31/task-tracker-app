import 'package:task_shared/task_shared.dart';
import 'package:test/test.dart';

void main() {
  group('Task.fromJson / toJson', () {
    test('round-trips a valid payload', () {
      final json = {
        'id': 'abc123',
        'title': 'Write README',
        'description': 'Explain architecture decisions',
        'status': 'pending',
        'createdAt': '2026-06-01T10:00:00.000Z',
        'updatedAt': '2026-06-01T10:00:00.000Z',
      };

      final task = Task.fromJson(json);

      expect(task.id, 'abc123');
      expect(task.title, 'Write README');
      expect(task.status, TaskStatus.pending);
      expect(task.toJson(), json);
    });

    test('throws FormatException when status is invalid', () {
      final json = {
        'id': 'abc123',
        'title': 'Write README',
        'description': 'Explain architecture decisions',
        'status': 'archived', // not a valid TaskStatus
        'createdAt': '2026-06-01T10:00:00.000Z',
        'updatedAt': '2026-06-01T10:00:00.000Z',
      };

      expect(() => Task.fromJson(json), throwsFormatException);
    });

    test('throws FormatException when a required field is missing', () {
      final json = {
        'id': 'abc123',
        'description': 'Missing title field',
        'status': 'pending',
        'createdAt': '2026-06-01T10:00:00.000Z',
        'updatedAt': '2026-06-01T10:00:00.000Z',
      };

      expect(() => Task.fromJson(json), throwsFormatException);
    });
  });

  group('Task.validateInput', () {
    test('passes for valid title and description', () {
      final result = Task.validateInput(
        title: 'Buy groceries',
        description: 'Milk, eggs, bread',
      );

      expect(result.hasErrors, isFalse);
    });

    test('flags empty title', () {
      final result = Task.validateInput(title: '  ', description: 'desc');

      expect(result.hasErrors, isTrue);
      expect(result.fieldErrors['title'], isNotNull);
      expect(result.fieldErrors.containsKey('description'), isFalse);
    });

    test('flags empty description', () {
      final result = Task.validateInput(title: 'Title', description: '');

      expect(result.fieldErrors['description'], isNotNull);
    });

    test('flags both when title and description are null', () {
      final result = Task.validateInput(title: null, description: null);

      expect(result.fieldErrors.length, 2);
    });

    test('flags title longer than 120 characters', () {
      final result = Task.validateInput(
        title: 'a' * 121,
        description: 'desc',
      );

      expect(result.fieldErrors['title'], contains('120'));
    });
  });

  group('TaskStatus', () {
    test('fromValue parses known values', () {
      expect(TaskStatus.fromValue('pending'), TaskStatus.pending);
      expect(TaskStatus.fromValue('done'), TaskStatus.done);
    });

    test('fromValue throws on unknown values', () {
      expect(() => TaskStatus.fromValue('archived'), throwsFormatException);
    });

    test('tryFromValue returns null on unknown/null values', () {
      expect(TaskStatus.tryFromValue('archived'), isNull);
      expect(TaskStatus.tryFromValue(null), isNull);
      expect(TaskStatus.tryFromValue('done'), TaskStatus.done);
    });
  });
}
