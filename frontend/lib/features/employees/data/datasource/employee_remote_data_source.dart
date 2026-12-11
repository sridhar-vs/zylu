import '../../../../core/network/api_client.dart';
import '../../domain/entity/employee.dart';
import '../../domain/entity/employee_draft.dart';
import '../../domain/entity/employee_page.dart';
import '../../domain/entity/employee_query.dart';
import '../model/employee_draft_model.dart';
import '../model/employee_model.dart';

class EmployeeRemoteDataSource {
  const EmployeeRemoteDataSource(this._api);

  final ApiClient _api;

  Future<EmployeePage> fetchEmployees(EmployeeQuery query) async {
    final json = await _api.get(
      '/api/employees',
      query: {
        'search': query.search,
        'department_id': query.departmentId,
        'status': query.status,
        'highlighted': query.onlyHighlighted ? '1' : '',
        'sort': query.sort,
        'page': query.page,
        'per_page': query.perPage,
      },
    );

    final meta = json['meta'] as Map<String, dynamic>;
    return EmployeePage(
      items: (json['data'] as List<dynamic>)
          .map((item) => EmployeeModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: (meta['page'] as num).toInt(),
      lastPage: (meta['last_page'] as num).toInt(),
      total: (meta['total'] as num).toInt(),
    );
  }

  Future<Employee> createEmployee(EmployeeDraft draft) async {
    final json = await _api.post('/api/employees', body: draft.toJson());
    return _employee(json);
  }

  Future<Employee> updateEmployee(int id, EmployeeDraft draft) async {
    final json = await _api.put('/api/employees/$id', body: draft.toJson());
    return _employee(json);
  }

  Future<void> deleteEmployee(int id) async {
    await _api.delete('/api/employees/$id');
  }

  Future<Employee> uploadPhoto(int id, List<int> bytes, String filename) async {
    final json = await _api.uploadPhoto(id, bytes, filename);
    return _employee(json);
  }

  Employee _employee(dynamic json) =>
      EmployeeModel.fromJson(json['data'] as Map<String, dynamic>);
}
