import 'package:equatable/equatable.dart';

import '../../domain/entity/employee.dart';

class EmployeeDetailState extends Equatable {
  const EmployeeDetailState({
    required this.employee,
    this.deleting = false,
    this.deleted = false,
    this.error,
  });

  final Employee employee;
  final bool deleting;
  final bool deleted;
  final String? error;

  EmployeeDetailState copyWith({
    Employee? employee,
    bool? deleting,
    bool? deleted,
    String? error,
    bool clearError = false,
  }) {
    return EmployeeDetailState(
      employee: employee ?? this.employee,
      deleting: deleting ?? this.deleting,
      deleted: deleted ?? this.deleted,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [employee, deleting, deleted, error];
}
