import '../../domain/entity/department.dart';

class DepartmentModel extends Department {
  const DepartmentModel({
    required super.id,
    required super.name,
    required super.code,
    required super.employeeCount,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) =>
      DepartmentModel(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '',
        code: json['code'] as String? ?? '',
        employeeCount: (json['employee_count'] as num?)?.toInt() ?? 0,
      );
}
