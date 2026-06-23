/// REST endpoint paths exposed by the Dart Frog backend (see
/// ../../backend/routes/). Centralized so a path never gets typo'd
/// differently in two data sources.
class ApiEndpoints {
  const ApiEndpoints._();

  static const String tasks = '/tasks';

  static String taskById(String id) => '/tasks/$id';
  static String taskStatus(String id) => '/tasks/$id/status';
}
