import 'package:dart_firebase_admin/firestore.dart';
import 'package:task_shared/task_shared.dart';

import 'task_repository.dart';

/// Firestore-backed [TaskRepository].
///
/// Deliberate simplification: `createdAt`/`updatedAt` are stored as plain
/// ISO-8601 strings (the same shape `Task.toJson()` already produces),
/// not native Firestore Timestamps. That keeps the Firestore document
/// shape identical to the REST JSON contract - no separate "Firestore
/// model" with its own (de)serialization is needed, and there's no
/// ambiguity about what type comes back out of `doc.data()`. The
/// trade-off: you lose native Firestore range/inequality queries on those
/// fields. For this app's scope (a handful of tasks, sorted client- or
/// query-side by a single `orderBy`) that trade-off is fine; if the app
/// later needs real date-range queries, migrate those two fields to
/// `Timestamp` and update `Task.fromJson`/`toJson` accordingly.
class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository(this._firestore, {this.collectionName = 'tasks'});

  final Firestore _firestore;
  final String collectionName;

  Map<String, dynamic> _docJson(String id, Map<String, dynamic> data) {
    return {...data, 'id': id};
  }

  @override
  Future<List<Task>> getAll() async {
    final collection = _firestore.collection(collectionName);
    final snapshot = await collection.orderBy('createdAt', descending: true).get();

    return snapshot.docs
        .map((doc) => Task.fromJson(_docJson(doc.id, doc.data() ?? const {})))
        .toList();
  }

  @override
  Future<Task?> getById(String id) async {
    final docRef = _firestore.collection(collectionName).doc(id);
    final snapshot = await docRef.get();
    if (!snapshot.exists) return null;

    return Task.fromJson(_docJson(snapshot.id, snapshot.data() ?? const {}));
  }

  @override
  Future<Task> create({required String title, required String description}) async {
    final docRef = _firestore.collection(collectionName).doc();
    final now = DateTime.now().toUtc();

    final task = Task(
      id: docRef.id,
      title: title,
      description: description,
      status: TaskStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    final data = task.toJson()..remove('id');
    await docRef.set(data);
    return task;
  }

  @override
  Future<Task?> updateStatus(String id, TaskStatus status) async {
    final docRef = _firestore.collection(collectionName).doc(id);
    final snapshot = await docRef.get();
    if (!snapshot.exists) return null;

    final updatedAt = DateTime.now().toUtc();
    await docRef.update({
      'status': status.value,
      'updatedAt': updatedAt.toIso8601String(),
    });

    final current = Task.fromJson(_docJson(snapshot.id, snapshot.data() ?? const {}));
    return current.copyWith(status: status, updatedAt: updatedAt);
  }
}
