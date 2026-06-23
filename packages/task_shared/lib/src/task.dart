import 'task_status.dart';

/// Validation result for inputs going into [Task.validateInput].
///
/// Returned instead of thrown so both the Flutter form layer and the
/// backend controller can render field-level errors the same way, instead
/// of re-implementing the rules twice (which is how client/server
/// validation usually drifts apart).
class TaskValidationError {
  const TaskValidationError(this.fieldErrors);

  final Map<String, String> fieldErrors;

  bool get hasErrors => fieldErrors.isNotEmpty;
}

/// Core Task entity shared between the Flutter client and the Dart Frog
/// server. Intentionally framework-agnostic (no Flutter, no Firestore
/// imports) so it can be unit tested and reused on both sides.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Task copyWith({
    String? title,
    String? description,
    TaskStatus? status,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Parses a Task out of a JSON map as returned by the REST API.
  ///
  /// Throws [FormatException] on malformed payloads rather than silently
  /// producing a half-populated object - callers (repositories) are
  /// expected to catch this and translate it into a domain-level failure.
  factory Task.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final status = json['status'];
    final createdAt = json['createdAt'];
    final updatedAt = json['updatedAt'];

    if (id is! String || id.isEmpty) {
      throw const FormatException('Task.fromJson: "id" is missing or not a String');
    }
    if (title is! String) {
      throw const FormatException('Task.fromJson: "title" is missing or not a String');
    }
    if (description is! String) {
      throw const FormatException('Task.fromJson: "description" is missing or not a String');
    }
    if (status is! String) {
      throw const FormatException('Task.fromJson: "status" is missing or not a String');
    }
    if (createdAt is! String || updatedAt is! String) {
      throw const FormatException('Task.fromJson: "createdAt"/"updatedAt" must be ISO-8601 strings');
    }

    return Task(
      id: id,
      title: title,
      description: description,
      status: TaskStatus.fromValue(status),
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Validates raw user/API input for creating a task.
  ///
  /// Lives here (not duplicated in the Flutter form AND the backend
  /// controller) so "title is required" can never quietly disagree between
  /// client and server.
  static TaskValidationError validateInput({
    required String? title,
    required String? description,
  }) {
    final errors = <String, String>{};

    final trimmedTitle = title?.trim() ?? '';
    final trimmedDescription = description?.trim() ?? '';

    if (trimmedTitle.isEmpty) {
      errors['title'] = 'Title is required';
    } else if (trimmedTitle.length > 120) {
      errors['title'] = 'Title must be 120 characters or fewer';
    }

    if (trimmedDescription.isEmpty) {
      errors['description'] = 'Description is required';
    } else if (trimmedDescription.length > 1000) {
      errors['description'] = 'Description must be 1000 characters or fewer';
    }

    return TaskValidationError(errors);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(id, title, description, status, createdAt, updatedAt);

  @override
  String toString() => 'Task(id: $id, title: $title, status: ${status.value})';
}
