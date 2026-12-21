import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// Where the Infinight backend lives.
///
/// Override at build/run time without touching code:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3005/api
/// (use your PC's LAN IP when testing on a physical phone).
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // The Android emulator reaches the host machine through 10.0.2.2.
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:3005/api';
    return 'http://localhost:3005/api';
  }

  static const Duration timeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 3);
}
