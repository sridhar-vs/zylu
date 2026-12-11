import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entity/employee.dart';

class EmployeeFormState extends Equatable {
  const EmployeeFormState({
    this.submitting = false,
    this.saved,
    this.photoWarning,
    this.failure,
  });

  final bool submitting;
  final Employee? saved;
  final String? photoWarning;
  final Failure? failure;

  Map<String, String> get fieldErrors {
    final failure = this.failure;
    return failure is ServerFailure ? failure.fields : const {};
  }

  EmployeeFormState copyWith({
    bool? submitting,
    Employee? saved,
    String? photoWarning,
    Failure? failure,
    bool clearSaved = false,
    bool clearPhotoWarning = false,
    bool clearFailure = false,
  }) {
    return EmployeeFormState(
      submitting: submitting ?? this.submitting,
      saved: clearSaved ? null : saved ?? this.saved,
      photoWarning: clearPhotoWarning
          ? null
          : photoWarning ?? this.photoWarning,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [submitting, saved, photoWarning, failure];
}
