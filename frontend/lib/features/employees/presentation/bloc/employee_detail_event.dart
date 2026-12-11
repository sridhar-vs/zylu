import 'package:equatable/equatable.dart';

import '../../domain/entity/employee.dart';

sealed class EmployeeDetailEvent extends Equatable {
  const EmployeeDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class EmployeeDetailDeleteRequested extends EmployeeDetailEvent {
  const EmployeeDetailDeleteRequested();
}

/// Keeps the profile in sync after the edit form returns.
final class EmployeeDetailUpdated extends EmployeeDetailEvent {
  const EmployeeDetailUpdated(this.employee);

  final Employee employee;

  @override
  List<Object?> get props => [employee];
}
