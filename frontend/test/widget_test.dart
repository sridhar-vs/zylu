import 'package:employee_app/features/employees/data/model/employee_model.dart';
import 'package:employee_app/features/employees/domain/entity/employee.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> employeeJson({
  required String status,
  required int tenureMonths,
  bool? isHighlighted,
}) {
  return {
    'id': 1,
    'employee_code': 'EMP001',
    'first_name': 'Arjun',
    'last_name': 'Mehta',
    'email': 'arjun@zylu.local',
    'department_id': 1,
    'department_name': 'Engineering',
    'designation': 'Engineering Manager',
    'joining_date': '2018-01-01',
    'status': status,
    'salary': 1000000,
    'tenure_months': tenureMonths,
    'tenure_years': tenureMonths / 12,
    'tenure_label': '${tenureMonths ~/ 12}y',
    'is_highlighted': isHighlighted,
  };
}

void main() {
  group('Employee highlight rule', () {
    test('active employee with more than 5 years is highlighted', () {
      final employee = EmployeeModel.fromJson(
        employeeJson(status: 'active', tenureMonths: 61),
      );
      expect(employee.isHighlighted, isTrue);
    });

    test('active employee with exactly 5 years is not highlighted', () {
      final employee = EmployeeModel.fromJson(
        employeeJson(status: 'active', tenureMonths: 60),
      );
      expect(employee.isHighlighted, isFalse);
    });

    test('inactive employee with long tenure is not highlighted', () {
      final employee = EmployeeModel.fromJson(
        employeeJson(status: 'inactive', tenureMonths: 120),
      );
      expect(employee.isHighlighted, isFalse);
    });

    test('server highlight flag wins over the local fallback', () {
      final employee = EmployeeModel.fromJson(
        employeeJson(status: 'active', tenureMonths: 90, isHighlighted: false),
      );
      expect(employee.isHighlighted, isFalse);
    });

    test('initials come from first and last names', () {
      final employee = EmployeeModel.fromJson(
        employeeJson(status: 'active', tenureMonths: 12),
      );
      expect(employee.initials, 'AM');
    });

    test('domain rule requires active status and more than 60 months', () {
      expect(Employee.deservesHighlight(status: 'active', months: 61), isTrue);
      expect(Employee.deservesHighlight(status: 'active', months: 60), isFalse);
      expect(
        Employee.deservesHighlight(status: 'on_leave', months: 96),
        isFalse,
      );
    });
  });
}
