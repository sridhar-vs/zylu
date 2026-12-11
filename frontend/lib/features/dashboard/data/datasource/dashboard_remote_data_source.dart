import '../../../../core/network/api_client.dart';
import '../../domain/entity/stats.dart';
import '../model/stats_model.dart';

class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Stats> fetchStats() async {
    final json = await _api.get('/api/stats');
    return StatsModel.fromJson(json['data'] as Map<String, dynamic>);
  }
}
