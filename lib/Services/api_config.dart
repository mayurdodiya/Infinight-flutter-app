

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
    return _defaultBaseUrl;
  }

  /// Dev-tunnel URL of the backend (forwards to the backend's port 3005).
  static const String _defaultBaseUrl = 'https://951qmdx9-3005.inc1.devtunnels.ms/api';

  static const Duration timeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 3);
}
