import '../../../../core/network/api_client.dart';
import '../../domain/entity/department.dart';
import '../model/department_model.dart';

class DepartmentRemoteDataSource {
  const DepartmentRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<Department>> fetchDepartments() async {
    final json = await _api.get('/api/departments');
    return (json['data'] as List<dynamic>)
        .map((item) => DepartmentModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
