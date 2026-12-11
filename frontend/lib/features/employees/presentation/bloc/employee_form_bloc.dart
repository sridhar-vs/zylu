import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entity/employee.dart';
import '../../domain/usecase/employee_usecases.dart';
import 'employee_form_event.dart';
import 'employee_form_state.dart';

class EmployeeFormBloc extends Bloc<EmployeeFormEvent, EmployeeFormState> {
  EmployeeFormBloc(
    this._createEmployee,
    this._updateEmployee,
    this._uploadPhoto, {
    this.employee,
  }) : super(const EmployeeFormState()) {
    on<EmployeeFormSubmitted>(_onSubmitted);
  }

  final CreateEmployeeUseCase _createEmployee;
  final UpdateEmployeeUseCase _updateEmployee;
  final UploadPhotoUseCase _uploadPhoto;

  /// `null` when creating a new employee.
  final Employee? employee;

  bool get isEditing => employee != null;

  Future<void> _onSubmitted(
    EmployeeFormSubmitted event,
    Emitter<EmployeeFormState> emit,
  ) async {
    if (state.submitting) return;

    emit(
      state.copyWith(
        submitting: true,
        clearFailure: true,
        clearSaved: true,
        clearPhotoWarning: true,
      ),
    );

    final result = employee == null
        ? await _createEmployee(event.draft)
        : await _updateEmployee(
            UpdateEmployeeParams(id: employee!.id, draft: event.draft),
          );

    switch (result) {
      case Left(value: final failure):
        emit(state.copyWith(submitting: false, failure: failure));
        return;
      case Right(value: final created):
        var saved = created;
        String? photoWarning;

        if (event.photoBytes != null && event.photoName != null) {
          final upload = await _uploadPhoto(
            UploadPhotoParams(
              employeeId: saved.id,
              bytes: event.photoBytes!,
              filename: event.photoName!,
            ),
          );
          switch (upload) {
            case Left(value: final failure):
              photoWarning =
                  'Employee saved, but the photo failed: ${failure.message}';
            case Right(value: final updated):
              saved = updated;
          }
        }

        emit(
          state.copyWith(
            submitting: false,
            saved: saved,
            photoWarning: photoWarning,
          ),
        );
    }
  }

  /// Convenience for views building the initial validators.
  Failure? get failure => state.failure;
}
