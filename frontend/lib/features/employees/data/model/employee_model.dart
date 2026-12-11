import '../../domain/entity/employee.dart';

class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.employeeCode,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.departmentId,
    required super.departmentName,
    required super.designation,
    required super.joiningDate,
    required super.status,
    required super.salary,
    required super.tenureMonths,
    required super.tenureYears,
    required super.tenureLabel,
    required super.isHighlighted,
    super.phone,
    super.photoUrl,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? 'inactive';
    final tenureMonths = (json['tenure_months'] as num?)?.toInt() ?? 0;
    final derivedHighlight = Employee.deservesHighlight(
      status: status,
      months: tenureMonths,
    );

    return EmployeeModel(
      id: (json['id'] as num).toInt(),
      employeeCode: json['employee_code'] as String? ?? '',
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      departmentId: (json['department_id'] as num?)?.toInt() ?? 0,
      departmentName: json['department_name'] as String? ?? '',
      designation: json['designation'] as String? ?? '',
      joiningDate: DateTime.parse(json['joining_date'] as String),
      status: status,
      salary: (json['salary'] as num?)?.toDouble() ?? 0,
      photoUrl: json['photo_url'] as String?,
      tenureMonths: tenureMonths,
      tenureYears: (json['tenure_years'] as num?)?.toDouble() ?? 0,
      tenureLabel: json['tenure_label'] as String? ?? '',
      isHighlighted: json['is_highlighted'] as bool? ?? derivedHighlight,
    );
  }
}
