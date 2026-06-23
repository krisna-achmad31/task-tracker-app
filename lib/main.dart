import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/constants/app_config.dart';
import 'core/network/api_client.dart';
import 'data/datasources/task_local_data_source.dart';
import 'data/datasources/task_remote_data_source.dart';
import 'data/repositories/task_repository_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final apiClient = ApiClient(baseUrl: AppConfig.apiBaseUrl);

  final repository = TaskRepositoryImpl(
    remote: TaskRemoteDataSource(apiClient),
    local: TaskLocalDataSource(prefs),
  );

  runApp(TaskTrackerApp(repository: repository));
}
