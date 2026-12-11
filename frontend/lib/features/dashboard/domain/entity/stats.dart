class DepartmentStat {
  const DepartmentStat({
    required this.id,
    required this.name,
    required this.total,
    required this.active,
    required this.highlighted,
  });

  final int id;
  final String name;
  final int total;
  final int active;
  final int highlighted;
}

class Stats {
  const Stats({
    required this.total,
    required this.active,
    required this.inactive,
    required this.onLeave,
    required this.highlighted,
    required this.recentJoiners,
    required this.avgTenureYears,
    required this.byDepartment,
  });

  final int total;
  final int active;
  final int inactive;
  final int onLeave;
  final int highlighted;
  final int recentJoiners;
  final double avgTenureYears;
  final List<DepartmentStat> byDepartment;
}
