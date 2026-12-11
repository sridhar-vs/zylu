import '../../domain/entity/employee_draft.dart';

/// Serialises a domain draft for the API. Kept in the data layer so the
/// entity stays free of transport concerns.
extension EmployeeDraftJson on EmployeeDraft {
  Map<String, dynamic> toJson() => {
    'employee_code': employeeCode,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'phone': phone,
    'department_id': departmentId,
    'designation': designation,
    'joining_date': joiningDate,
    'status': status,
    'salary': salary,
  };
}
