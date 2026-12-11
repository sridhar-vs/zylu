import '../repository/theme_repository.dart';

class GetThemeIsDarkUseCase {
  const GetThemeIsDarkUseCase(this._repository);

  final ThemeRepository _repository;

  bool call() => _repository.isDark();
}

class SetThemeIsDarkUseCase {
  const SetThemeIsDarkUseCase(this._repository);

  final ThemeRepository _repository;

  Future<void> call(bool isDark) => _repository.setDark(isDark);
}
