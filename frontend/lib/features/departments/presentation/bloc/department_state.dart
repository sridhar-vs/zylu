import 'package:equatable/equatable.dart';

import '../../domain/entity/department.dart';

class DepartmentState extends Equatable {
  const DepartmentState({
    this.departments = const [],
    this.loading = false,
    this.loaded = false,
    this.error,
  });

  final List<Department> departments;
  final bool loading;
  final bool loaded;
  final String? error;

  Department? byId(int? id) {
    if (id == null) return null;
    for (final department in departments) {
      if (department.id == id) return department;
    }
    return null;
  }

  DepartmentState copyWith({
    List<Department>? departments,
    bool? loading,
    bool? loaded,
    String? error,
    bool clearError = false,
  }) {
    return DepartmentState(
      departments: departments ?? this.departments,
      loading: loading ?? this.loading,
      loaded: loaded ?? this.loaded,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [departments, loading, loaded, error];
}
