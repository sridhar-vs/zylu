import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/usecase/theme_usecases.dart';

/// Applies and persists the user's light/dark preference.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._getIsDark, this._setIsDark)
    : super(_getIsDark() ? ThemeMode.dark : ThemeMode.light);

  final GetThemeIsDarkUseCase _getIsDark;
  final SetThemeIsDarkUseCase _setIsDark;

  bool get isDark => state == ThemeMode.dark;

  Future<void> toggle() async {
    final next = !_getIsDark();
    await _setIsDark(next);
    emit(next ? ThemeMode.dark : ThemeMode.light);
  }
}
