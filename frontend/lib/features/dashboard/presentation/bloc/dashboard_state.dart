import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entity/stats.dart';

class DashboardState extends Equatable {
  const DashboardState({this.stats, this.loading = false, this.failure});

  final Stats? stats;
  final bool loading;
  final Failure? failure;

  DashboardState copyWith({
    Stats? stats,
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return DashboardState(
      stats: stats ?? this.stats,
      loading: loading ?? this.loading,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [stats, loading, failure];
}
