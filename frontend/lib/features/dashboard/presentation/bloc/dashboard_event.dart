import 'package:equatable/equatable.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => const [];
}

final class DashboardRequested extends DashboardEvent {
  const DashboardRequested();
}

final class DashboardRefreshed extends DashboardEvent {
  const DashboardRefreshed();
}
