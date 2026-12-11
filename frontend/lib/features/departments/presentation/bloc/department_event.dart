import 'package:equatable/equatable.dart';

sealed class DepartmentEvent extends Equatable {
  const DepartmentEvent();

  @override
  List<Object?> get props => const [];
}

final class DepartmentsRequested extends DepartmentEvent {
  const DepartmentsRequested();
}
