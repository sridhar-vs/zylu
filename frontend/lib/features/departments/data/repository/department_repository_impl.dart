import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entity/department.dart';
import '../../domain/repository/department_repository.dart';
import '../datasource/department_remote_data_source.dart';

class DepartmentRepositoryImpl implements DepartmentRepository {
  const DepartmentRepositoryImpl(this._remote);

  final DepartmentRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Department>>> getDepartments() async {
    try {
      return Right(await _remote.fetchDepartments());
    } catch (error) {
      return Left(mapException(error));
    }
  }
}
