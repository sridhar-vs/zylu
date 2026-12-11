import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecase/usecase.dart';
import '../entity/stats.dart';
import '../repository/dashboard_repository.dart';

class GetStatsUseCase implements UseCase<Stats, NoParams> {
  const GetStatsUseCase(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, Stats>> call(NoParams params) =>
      _repository.getStats();
}
