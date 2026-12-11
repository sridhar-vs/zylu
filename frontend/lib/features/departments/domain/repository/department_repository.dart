import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entity/department.dart';

abstract interface class DepartmentRepository {
  Future<Either<Failure, List<Department>>> getDepartments();
}
