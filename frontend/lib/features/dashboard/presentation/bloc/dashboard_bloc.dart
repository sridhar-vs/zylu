import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecase/get_stats_usecase.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._getStats) : super(const DashboardState()) {
    on<DashboardRequested>(_onRequested);
    on<DashboardRefreshed>(_onRequested);
  }

  final GetStatsUseCase _getStats;

  Future<void> _onRequested(
    DashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state.loading) return;

    emit(state.copyWith(loading: true, clearFailure: true));

    final result = await _getStats(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: failure)),
      (stats) => emit(state.copyWith(loading: false, stats: stats)),
    );
  }
}
