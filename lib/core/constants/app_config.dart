import 'dart:io';

import 'package:flutter/foundation.dart';

/// Resolves which backend the app talks to.
///
/// Priority order:
/// 1. `--dart-define=API_BASE_URL=https://your-host` at build/run time -
///    use this for pointing at a deployed backend or a teammate's machine.
/// 2. Platform-aware localhost default, for local development against
///    `dart_frog dev` running on the same machine as the emulator/device:
///    - Android emulator can't reach the host's `localhost` directly; it
///      needs the special alias `10.0.2.2`.
///    - iOS simulator, web, and desktop all share the host's network
///      namespace, so plain `localhost` works.
///
/// NOTE: a physical device (real phone, not an emulator/simulator) is on
/// its own network and can't reach a `localhost` running on your laptop
/// at all - in that case pass your machine's LAN IP via API_BASE_URL,
/// e.g. `--dart-define=API_BASE_URL=http://192.168.1.23:8080`.
class AppConfig {
  const AppConfig._();

  static const String _envOverride = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_envOverride.isNotEmpty) return _envOverride;

    if (kIsWeb) return 'http://localhost:8080';
    if (Platform.isAndroid) return 'http://10.0.2.2:8080';
    return 'http://localhost:8080';
  }
}
