import 'package:dio/dio.dart';
import 'package:task_shared/task_shared.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/network/app_exceptions.dart';

/// Only class in the app that knows what an HTTP response from *this*
/// specific backend looks like (the `{"data": ..., "error": {...}}`
/// envelope - see backend/lib/src/utils/api_error.dart on the server
/// side). Everything above this layer works with [Task] objects and
/// [AppException]s, never raw JSON or [DioException].
class TaskRemoteDataSource {
  TaskRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<Task>> getTasks() async {
    try {
      final response = await _client.get(ApiEndpoints.tasks);
      final list = _extractList(response.data);
      return list.map((json) => Task.fromJson(json)).toList();
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException {
      throw const ServerException('Received malformed task data from the server.');
    }
  }

  Future<Task> getTaskById(String id) async {
    try {
      final response = await _client.get(ApiEndpoints.taskById(id));
      final json = _extractObject(response.data);
      return Task.fromJson(json);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException {
      throw const ServerException('Received malformed task data from the server.');
    }
  }

  Future<Task> createTask({required String title, required String description}) async {
    try {
      final response = await _client.post(
        ApiEndpoints.tasks,
        data: {'title': title, 'description': description},
      );
      final json = _extractObject(response.data);
      return Task.fromJson(json);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException {
      throw const ServerException('Received malformed task data from the server.');
    }
  }

  Future<Task> updateTaskStatus(String id, TaskStatus status) async {
    try {
      final response = await _client.patch(
        ApiEndpoints.taskStatus(id),
        data: {'status': status.value},
      );
      final json = _extractObject(response.data);
      return Task.fromJson(json);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException {
      throw const ServerException('Received malformed task data from the server.');
    }
  }

  List<Map<String, dynamic>> _extractList(dynamic body) {
    if (body is Map && body['data'] is List) {
      return (body['data'] as List).cast<Map<String, dynamic>>();
    }
    throw const FormatException('Expected {"data": [...]} envelope');
  }

  Map<String, dynamic> _extractObject(dynamic body) {
    if (body is Map && body['data'] is Map) {
      return (body['data'] as Map).cast<String, dynamic>();
    }
    throw const FormatException('Expected {"data": {...}} envelope');
  }

  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException();

      case DioExceptionType.badResponse:
        return _mapBadResponse(error.response);

      case DioExceptionType.cancel:
        return const UnknownException('Request was cancelled.');

      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const NetworkException();
    }
  }

  AppException _mapBadResponse(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final body = response?.data;

    final errorBody = (body is Map && body['error'] is Map) ? body['error'] as Map : null;
    final message = errorBody?['message']?.toString();

    if (statusCode == 404) {
      return NotFoundException(message ?? 'The requested task could not be found.');
    }

    if (statusCode == 400) {
      final details = errorBody?['details'];
      if (details is Map && details.isNotEmpty) {
        return ValidationException(
          details.map((key, value) => MapEntry(key.toString(), value.toString())),
          message ?? 'Please check the form and try again.',
        );
      }
      return ServerException(message ?? 'Invalid request.');
    }

    return ServerException(message ?? 'Something went wrong on the server.');
  }
}
