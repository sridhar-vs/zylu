import 'employee.dart';

/// One page of the employee directory.
class EmployeePage {
  const EmployeePage({
    required this.items,
    required this.page,
    required this.lastPage,
    required this.total,
  });

  final List<Employee> items;
  final int page;
  final int lastPage;
  final int total;

  bool get hasMore => page < lastPage;
}
