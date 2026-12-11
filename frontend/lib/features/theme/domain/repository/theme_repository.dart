abstract interface class ThemeRepository {
  bool isDark();

  Future<void> setDark(bool isDark);
}
