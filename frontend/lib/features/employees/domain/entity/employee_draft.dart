class EmployeeDraft {
  const EmployeeDraft({
    required this.employeeCode,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.departmentId,
    required this.designation,
    required this.joiningDate,
    required this.status,
    required this.salary,
  });

  final String employeeCode;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final int departmentId;
  final String designation;
  final String joiningDate;
  final String status;
  final double salary;
}
