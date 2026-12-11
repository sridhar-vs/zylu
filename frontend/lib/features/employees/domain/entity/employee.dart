class Employee {
  const Employee({
    required this.id,
    required this.employeeCode,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.departmentId,
    required this.departmentName,
    required this.designation,
    required this.joiningDate,
    required this.status,
    required this.salary,
    required this.tenureMonths,
    required this.tenureYears,
    required this.tenureLabel,
    required this.isHighlighted,
    this.phone,
    this.photoUrl,
  });

  final int id;
  final String employeeCode;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final int departmentId;
  final String departmentName;
  final String designation;
  final DateTime joiningDate;
  final String status;
  final double salary;
  final String? photoUrl;
  final int tenureMonths;
  final double tenureYears;
  final String tenureLabel;
  final bool isHighlighted;

  String get fullName => '$firstName $lastName'.trim();

  bool get isActive => status == 'active';

  String get statusLabel => switch (status) {
    'active' => 'Active',
    'inactive' => 'Inactive',
    'on_leave' => 'On leave',
    _ => status,
  };

  String get initials {
    final first = firstName.trim();
    final last = lastName.trim();
    if (first.isEmpty && last.isEmpty) return '?';
    if (first.isEmpty) return last[0].toUpperCase();
    if (last.isEmpty) return first[0].toUpperCase();
    return (first[0] + last[0]).toUpperCase();
  }

  /// Business rule: active and strictly more than five years of service.
  ///
  /// The API returns [isHighlighted] as the source of truth; this helper keeps
  /// the rule in the domain for local fallbacks and tests.
  static bool deservesHighlight({required String status, required int months}) {
    return status == 'active' && months > 60;
  }
}
