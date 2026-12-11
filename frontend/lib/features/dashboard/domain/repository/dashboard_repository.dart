import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entity/stats.dart';

abstract interface class DashboardRepository {
  Future<Either<Failure, Stats>> getStats();
}
