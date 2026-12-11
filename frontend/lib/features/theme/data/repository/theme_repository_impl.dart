import '../../domain/repository/theme_repository.dart';
import '../datasource/theme_local_data_source.dart';

class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl(this._local);

  final ThemeLocalDataSource _local;

  @override
  bool isDark() => _local.readIsDark();

  @override
  Future<void> setDark(bool isDark) => _local.saveIsDark(isDark);
}
