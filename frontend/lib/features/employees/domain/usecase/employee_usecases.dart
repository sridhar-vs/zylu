import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entity/employee.dart';
import '../entity/employee_draft.dart';
import '../entity/employee_page.dart';
import '../entity/employee_query.dart';
import '../repository/employee_repository.dart';

class GetEmployeesUseCase implements UseCase<EmployeePage, EmployeeQuery> {
  const GetEmployeesUseCase(this._repository);

  final EmployeeRepository _repository;

  @override
  Future<Either<Failure, EmployeePage>> call(EmployeeQuery params) =>
      _repository.getEmployees(params);
}

class CreateEmployeeUseCase implements UseCase<Employee, EmployeeDraft> {
  const CreateEmployeeUseCase(this._repository);

  final EmployeeRepository _repository;

  @override
  Future<Either<Failure, Employee>> call(EmployeeDraft params) =>
      _repository.createEmployee(params);
}

final class UpdateEmployeeParams {
  const UpdateEmployeeParams({required this.id, required this.draft});

  final int id;
  final EmployeeDraft draft;
}

class UpdateEmployeeUseCase implements UseCase<Employee, UpdateEmployeeParams> {
  const UpdateEmployeeUseCase(this._repository);

  final EmployeeRepository _repository;

  @override
  Future<Either<Failure, Employee>> call(UpdateEmployeeParams params) =>
      _repository.updateEmployee(params.id, params.draft);
}

class DeleteEmployeeUseCase implements UseCase<Unit, int> {
  const DeleteEmployeeUseCase(this._repository);

  final EmployeeRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int params) =>
      _repository.deleteEmployee(params);
}

final class UploadPhotoParams {
  const UploadPhotoParams({
    required this.employeeId,
    required this.bytes,
    required this.filename,
  });

  final int employeeId;
  final List<int> bytes;
  final String filename;
}

class UploadPhotoUseCase implements UseCase<Employee, UploadPhotoParams> {
  const UploadPhotoUseCase(this._repository);

  final EmployeeRepository _repository;

  @override
  Future<Either<Failure, Employee>> call(UploadPhotoParams params) =>
      _repository.uploadPhoto(
        id: params.employeeId,
        bytes: params.bytes,
        filename: params.filename,
      );
}
