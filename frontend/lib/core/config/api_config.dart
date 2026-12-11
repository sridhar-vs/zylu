import 'package:flutter/foundation.dart';

/// Base URL of the PHP API.
///
/// The Android emulator reaches the host machine through 10.0.2.2, while the
/// iOS simulator shares the host loopback. A physical device needs the
/// machine's LAN IP:
///
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
class ApiConfig {
  const ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:8000',
      _ => 'http://127.0.0.1:8000',
    };
  }
}
