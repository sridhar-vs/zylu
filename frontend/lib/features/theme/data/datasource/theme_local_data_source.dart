import 'package:shared_preferences/shared_preferences.dart';

/// Persists the light/dark preference on the device.
class ThemeLocalDataSource {
  ThemeLocalDataSource(this._prefs);

  static const String _key = 'theme_mode';

  final SharedPreferences _prefs;

  bool readIsDark() => _prefs.getString(_key) == 'dark';

  Future<void> saveIsDark(bool isDark) =>
      _prefs.setString(_key, isDark ? 'dark' : 'light');
}
