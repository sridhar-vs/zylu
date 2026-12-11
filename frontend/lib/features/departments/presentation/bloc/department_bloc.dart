import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecase/get_departments_usecase.dart';
import 'department_event.dart';
import 'department_state.dart';

class DepartmentBloc extends Bloc<DepartmentEvent, DepartmentState> {
  DepartmentBloc(this._getDepartments) : super(const DepartmentState()) {
    on<DepartmentsRequested>(_onRequested);
  }

  final GetDepartmentsUseCase _getDepartments;

  Future<void> _onRequested(
    DepartmentsRequested event,
    Emitter<DepartmentState> emit,
  ) async {
    if (state.loading) return;

    emit(state.copyWith(loading: true, clearError: true));

    final result = await _getDepartments(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(loading: false, error: failure.message)),
      (departments) => emit(
        state.copyWith(loading: false, loaded: true, departments: departments),
      ),
    );
  }
}
