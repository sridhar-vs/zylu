import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entity/employee.dart';
import '../../domain/usecase/employee_usecases.dart';
import 'employee_detail_event.dart';
import 'employee_detail_state.dart';

class EmployeeDetailBloc
    extends Bloc<EmployeeDetailEvent, EmployeeDetailState> {
  EmployeeDetailBloc(this._deleteEmployee, Employee employee)
    : super(EmployeeDetailState(employee: employee)) {
    on<EmployeeDetailDeleteRequested>(_onDeleteRequested);
    on<EmployeeDetailUpdated>(_onUpdated);
  }

  final DeleteEmployeeUseCase _deleteEmployee;

  Future<void> _onDeleteRequested(
    EmployeeDetailDeleteRequested event,
    Emitter<EmployeeDetailState> emit,
  ) async {
    if (state.deleting) return;

    emit(state.copyWith(deleting: true, clearError: true));

    final result = await _deleteEmployee(state.employee.id);
    switch (result) {
      case Left(value: final failure):
        emit(state.copyWith(deleting: false, error: failure.message));
      case Right():
        emit(state.copyWith(deleting: false, deleted: true));
    }
  }

  void _onUpdated(
    EmployeeDetailUpdated event,
    Emitter<EmployeeDetailState> emit,
  ) {
    emit(state.copyWith(employee: event.employee, clearError: true));
  }
}
