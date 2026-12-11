import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entity/employee.dart';
import '../../domain/entity/employee_draft.dart';
import '../../domain/entity/employee_page.dart';
import '../../domain/entity/employee_query.dart';
import '../../domain/repository/employee_repository.dart';
import '../datasource/employee_remote_data_source.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  const EmployeeRepositoryImpl(this._remote);

  final EmployeeRemoteDataSource _remote;

  @override
  Future<Either<Failure, EmployeePage>> getEmployees(
    EmployeeQuery query,
  ) async {
    try {
      return Right(await _remote.fetchEmployees(query));
    } catch (error) {
      return Left(mapException(error));
    }
  }

  @override
  Future<Either<Failure, Employee>> createEmployee(EmployeeDraft draft) async {
    try {
      return Right(await _remote.createEmployee(draft));
    } catch (error) {
      return Left(mapException(error));
    }
  }

  @override
  Future<Either<Failure, Employee>> updateEmployee(
    int id,
    EmployeeDraft draft,
  ) async {
    try {
      return Right(await _remote.updateEmployee(id, draft));
    } catch (error) {
      return Left(mapException(error));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteEmployee(int id) async {
    try {
      await _remote.deleteEmployee(id);
      return const Right(unit);
    } catch (error) {
      return Left(mapException(error));
    }
  }

  @override
  Future<Either<Failure, Employee>> uploadPhoto({
    required int id,
    required List<int> bytes,
    required String filename,
  }) async {
    try {
      return Right(await _remote.uploadPhoto(id, bytes, filename));
    } catch (error) {
      return Left(mapException(error));
    }
  }
}
