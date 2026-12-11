import 'package:equatable/equatable.dart';

sealed class EmployeeListEvent extends Equatable {
  const EmployeeListEvent();

  @override
  List<Object?> get props => const [];
}

/// First mount: reset filters and load the first page.
final class EmployeeListStarted extends EmployeeListEvent {
  const EmployeeListStarted();
}

/// Re-fetch page one while keeping the current filters.
final class EmployeeListRefreshed extends EmployeeListEvent {
  const EmployeeListRefreshed();
}

final class EmployeeListLoadMoreRequested extends EmployeeListEvent {
  const EmployeeListLoadMoreRequested();
}

final class EmployeeListSearchChanged extends EmployeeListEvent {
  const EmployeeListSearchChanged(this.search);

  final String search;

  @override
  List<Object?> get props => [search];
}

final class EmployeeListDepartmentChanged extends EmployeeListEvent {
  const EmployeeListDepartmentChanged(this.departmentId);

  final int? departmentId;

  @override
  List<Object?> get props => [departmentId];
}

final class EmployeeListStatusChanged extends EmployeeListEvent {
  const EmployeeListStatusChanged(this.status);

  final String status;

  @override
  List<Object?> get props => [status];
}

final class EmployeeListHighlightChanged extends EmployeeListEvent {
  const EmployeeListHighlightChanged(this.onlyHighlighted);

  final bool onlyHighlighted;

  @override
  List<Object?> get props => [onlyHighlighted];
}

final class EmployeeListSortChanged extends EmployeeListEvent {
  const EmployeeListSortChanged(this.sort);

  final String sort;

  @override
  List<Object?> get props => [sort];
}

final class EmployeeListFiltersReset extends EmployeeListEvent {
  const EmployeeListFiltersReset();
}
