/// Status of a [Task].
///
/// Kept as a closed enum (rather than a raw String) so invalid values are
/// impossible to represent once parsed - the API boundary is the only place
/// that needs to deal with "is this string valid?".
enum TaskStatus {
  pending('pending'),
  done('done');

  const TaskStatus(this.value);

  /// The exact string used on the wire (REST JSON body / Firestore field).
  final String value;

  static TaskStatus fromValue(String value) {
    return TaskStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => throw FormatException('Unknown task status: "$value"'),
    );
  }

  /// Like [fromValue] but returns null instead of throwing, useful for
  /// validating user/API input where you want to produce a friendly error.
  static TaskStatus? tryFromValue(String? value) {
    if (value == null) return null;
    for (final status in TaskStatus.values) {
      if (status.value == value) return status;
    }
    return null;
  }

  bool get isDone => this == TaskStatus.done;
  bool get isPending => this == TaskStatus.pending;

  /// Human readable label for UI usage (Task List / Detail pages).
  String get label => switch (this) {
        TaskStatus.pending => 'Pending',
        TaskStatus.done => 'Done',
      };
}
