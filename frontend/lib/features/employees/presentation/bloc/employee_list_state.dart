import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entity/employee.dart';
import '../../domain/entity/employee_query.dart';

class EmployeeListState extends Equatable {
  const EmployeeListState({
    this.query = const EmployeeQuery(),
    this.employees = const [],
    this.loading = false,
    this.loadingMore = false,
    this.failure,
    this.page = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  final EmployeeQuery query;
  final List<Employee> employees;
  final bool loading;
  final bool loadingMore;
  final Failure? failure;
  final int page;
  final int lastPage;
  final int total;

  bool get hasMore => page < lastPage;

  bool get filtersActive => query.filtersActive;

  EmployeeListState copyWith({
    EmployeeQuery? query,
    List<Employee>? employees,
    bool? loading,
    bool? loadingMore,
    Failure? failure,
    bool clearFailure = false,
    int? page,
    int? lastPage,
    int? total,
  }) {
    return EmployeeListState(
      query: query ?? this.query,
      employees: employees ?? this.employees,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      failure: clearFailure ? null : failure ?? this.failure,
      page: page ?? this.page,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
    );
  }

  @override
  List<Object?> get props => [
    query,
    employees,
    loading,
    loadingMore,
    failure,
    page,
    lastPage,
    total,
  ];
}
