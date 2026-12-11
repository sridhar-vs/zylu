import 'package:equatable/equatable.dart';

import '../../domain/entity/employee_draft.dart';

sealed class EmployeeFormEvent extends Equatable {
  const EmployeeFormEvent();

  @override
  List<Object?> get props => const [];
}

final class EmployeeFormSubmitted extends EmployeeFormEvent {
  const EmployeeFormSubmitted({
    required this.draft,
    this.photoBytes,
    this.photoName,
  });

  final EmployeeDraft draft;
  final List<int>? photoBytes;
  final String? photoName;

  @override
  List<Object?> get props => [draft, photoBytes, photoName];
}
