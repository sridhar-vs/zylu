import '../../domain/entity/stats.dart';

class DepartmentStatModel extends DepartmentStat {
  const DepartmentStatModel({
    required super.id,
    required super.name,
    required super.total,
    required super.active,
    required super.highlighted,
  });

  factory DepartmentStatModel.fromJson(Map<String, dynamic> json) =>
      DepartmentStatModel(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '',
        total: (json['total'] as num?)?.toInt() ?? 0,
        active: (json['active'] as num?)?.toInt() ?? 0,
        highlighted: (json['highlighted'] as num?)?.toInt() ?? 0,
      );
}

class StatsModel extends Stats {
  const StatsModel({
    required super.total,
    required super.active,
    required super.inactive,
    required super.onLeave,
    required super.highlighted,
    required super.recentJoiners,
    required super.avgTenureYears,
    required super.byDepartment,
  });

  factory StatsModel.fromJson(Map<String, dynamic> json) => StatsModel(
    total: (json['total'] as num?)?.toInt() ?? 0,
    active: (json['active'] as num?)?.toInt() ?? 0,
    inactive: (json['inactive'] as num?)?.toInt() ?? 0,
    onLeave: (json['on_leave'] as num?)?.toInt() ?? 0,
    highlighted: (json['highlighted'] as num?)?.toInt() ?? 0,
    recentJoiners: (json['recent_joiners'] as num?)?.toInt() ?? 0,
    avgTenureYears: (json['avg_tenure_years'] as num?)?.toDouble() ?? 0,
    byDepartment: (json['by_department'] as List<dynamic>? ?? [])
        .map(
          (item) => DepartmentStatModel.fromJson(item as Map<String, dynamic>),
        )
        .toList(),
  );
}
