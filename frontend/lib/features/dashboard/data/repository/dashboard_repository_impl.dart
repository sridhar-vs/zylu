import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entity/stats.dart';
import '../../domain/repository/dashboard_repository.dart';
import '../datasource/dashboard_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._remote);

  final DashboardRemoteDataSource _remote;

  @override
  Future<Either<Failure, Stats>> getStats() async {
    try {
      return Right(await _remote.fetchStats());
    } catch (error) {
      return Left(mapException(error));
    }
  }
}
