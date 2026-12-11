/// Immutable filter + pagination state for the directory.
class EmployeeQuery {
  const EmployeeQuery({
    this.search = '',
    this.departmentId,
    this.status = '',
    this.onlyHighlighted = false,
    this.sort = 'name',
    this.page = 1,
    this.perPage = 10,
  });

  final String search;
  final int? departmentId;
  final String status;
  final bool onlyHighlighted;
  final String sort;
  final int page;
  final int perPage;

  bool get filtersActive =>
      search.isNotEmpty ||
      departmentId != null ||
      status.isNotEmpty ||
      onlyHighlighted;

  EmployeeQuery copyWith({
    String? search,
    int? departmentId,
    bool clearDepartment = false,
    String? status,
    bool? onlyHighlighted,
    String? sort,
    int? page,
    int? perPage,
  }) {
    return EmployeeQuery(
      search: search ?? this.search,
      departmentId: clearDepartment ? null : departmentId ?? this.departmentId,
      status: status ?? this.status,
      onlyHighlighted: onlyHighlighted ?? this.onlyHighlighted,
      sort: sort ?? this.sort,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }
}
