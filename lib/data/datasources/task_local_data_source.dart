import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_shared/task_shared.dart';

/// Persists the last successfully fetched task list so the app has
/// something to show when offline. Deliberately simple - one JSON blob
/// under one key, not a per-task cache - because the only read pattern
/// this app needs is "get the whole list", and a real local database
/// (sqflite/drift/Hive) would be overkill for that at this app's scale.
class TaskLocalDataSource {
  TaskLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  static const _cacheKey = 'cached_tasks_v1';

  Future<void> cacheTasks(List<Task> tasks) async {
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await _prefs.setString(_cacheKey, encoded);
  }

  /// Returns null if there is no cache yet, or if the cached payload is
  /// corrupt/unparseable (defensive - app version skew, manual tampering,
  /// etc. should degrade to "no cache" rather than crash).
  List<Task>? getCachedTasks() {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw) as List;
      return decoded.map((json) => Task.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCache() => _prefs.remove(_cacheKey);
}
