import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entity/employee.dart';
import '../entity/employee_draft.dart';
import '../entity/employee_page.dart';
import '../entity/employee_query.dart';

abstract interface class EmployeeRepository {
  Future<Either<Failure, EmployeePage>> getEmployees(EmployeeQuery query);

  Future<Either<Failure, Employee>> createEmployee(EmployeeDraft draft);

  Future<Either<Failure, Employee>> updateEmployee(int id, EmployeeDraft draft);

  Future<Either<Failure, Unit>> deleteEmployee(int id);

  Future<Either<Failure, Employee>> uploadPhoto({
    required int id,
    required List<int> bytes,
    required String filename,
  });
}
