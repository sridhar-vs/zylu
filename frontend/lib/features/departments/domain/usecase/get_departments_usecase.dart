import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entity/department.dart';
import '../repository/department_repository.dart';

class GetDepartmentsUseCase implements UseCase<List<Department>, NoParams> {
  const GetDepartmentsUseCase(this._repository);

  final DepartmentRepository _repository;

  @override
  Future<Either<Failure, List<Department>>> call(NoParams params) =>
      _repository.getDepartments();
}
