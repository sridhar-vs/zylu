import 'package:shared_preferences/shared_preferences.dart';

/// Persists the bearer token on the device.
class AuthLocalDataSource {
  AuthLocalDataSource(this._prefs);

  static const String _tokenKey = 'auth_token';

  final SharedPreferences _prefs;

  String? readToken() {
    final token = _prefs.getString(_tokenKey);
    return token == null || token.isEmpty ? null : token;
  }

  Future<void> saveToken(String token) => _prefs.setString(_tokenKey, token);

  Future<void> clear() => _prefs.remove(_tokenKey);
}
