import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entity/employee_query.dart';
import '../../domain/usecase/employee_usecases.dart';
import 'employee_list_event.dart';
import 'employee_list_state.dart';

class EmployeeListBloc extends Bloc<EmployeeListEvent, EmployeeListState> {
  EmployeeListBloc(this._getEmployees) : super(const EmployeeListState()) {
    on<EmployeeListStarted>(_onStarted);
    on<EmployeeListRefreshed>(_onRefreshed);
    on<EmployeeListLoadMoreRequested>(_onLoadMoreRequested);
    on<EmployeeListSearchChanged>(_onSearchChanged);
    on<EmployeeListDepartmentChanged>(_onDepartmentChanged);
    on<EmployeeListStatusChanged>(_onStatusChanged);
    on<EmployeeListHighlightChanged>(_onHighlightChanged);
    on<EmployeeListSortChanged>(_onSortChanged);
    on<EmployeeListFiltersReset>(_onFiltersReset);
  }

  final GetEmployeesUseCase _getEmployees;

  /// Guards against out-of-order responses when filters change quickly.
  int _requestId = 0;

  Future<void> _onStarted(
    EmployeeListStarted event,
    Emitter<EmployeeListState> emit,
  ) async {
    emit(
      state.copyWith(
        query: const EmployeeQuery(),
        employees: const [],
        page: 1,
        lastPage: 1,
        total: 0,
      ),
    );
    await _loadFirstPage(emit);
  }

  Future<void> _onRefreshed(
    EmployeeListRefreshed event,
    Emitter<EmployeeListState> emit,
  ) => _loadFirstPage(emit);

  Future<void> _onLoadMoreRequested(
    EmployeeListLoadMoreRequested event,
    Emitter<EmployeeListState> emit,
  ) async {
    if (state.loading || state.loadingMore || !state.hasMore) return;

    final requestId = ++_requestId;
    emit(state.copyWith(loadingMore: true, clearFailure: true));

    final result = await _getEmployees(
      state.query.copyWith(page: state.page + 1),
    );
    if (requestId != _requestId) return;

    result.fold(
      (failure) => emit(state.copyWith(loadingMore: false, failure: failure)),
      (page) => emit(
        state.copyWith(
          loadingMore: false,
          employees: [...state.employees, ...page.items],
          page: page.page,
          lastPage: page.lastPage,
          total: page.total,
        ),
      ),
    );
  }

  Future<void> _onSearchChanged(
    EmployeeListSearchChanged event,
    Emitter<EmployeeListState> emit,
  ) async {
    if (event.search == state.query.search) return;
    emit(state.copyWith(query: state.query.copyWith(search: event.search)));
    await _loadFirstPage(emit);
  }

  Future<void> _onDepartmentChanged(
    EmployeeListDepartmentChanged event,
    Emitter<EmployeeListState> emit,
  ) async {
    if (event.departmentId == state.query.departmentId) return;
    emit(
      state.copyWith(
        query: state.query.copyWith(
          departmentId: event.departmentId,
          clearDepartment: event.departmentId == null,
        ),
      ),
    );
    await _loadFirstPage(emit);
  }

  Future<void> _onStatusChanged(
    EmployeeListStatusChanged event,
    Emitter<EmployeeListState> emit,
  ) async {
    if (event.status == state.query.status) return;
    emit(state.copyWith(query: state.query.copyWith(status: event.status)));
    await _loadFirstPage(emit);
  }

  Future<void> _onHighlightChanged(
    EmployeeListHighlightChanged event,
    Emitter<EmployeeListState> emit,
  ) async {
    if (event.onlyHighlighted == state.query.onlyHighlighted) return;
    emit(
      state.copyWith(
        query: state.query.copyWith(onlyHighlighted: event.onlyHighlighted),
      ),
    );
    await _loadFirstPage(emit);
  }

  Future<void> _onSortChanged(
    EmployeeListSortChanged event,
    Emitter<EmployeeListState> emit,
  ) async {
    if (event.sort == state.query.sort) return;
    emit(state.copyWith(query: state.query.copyWith(sort: event.sort)));
    await _loadFirstPage(emit);
  }

  Future<void> _onFiltersReset(
    EmployeeListFiltersReset event,
    Emitter<EmployeeListState> emit,
  ) async {
    emit(state.copyWith(query: const EmployeeQuery()));
    await _loadFirstPage(emit);
  }

  Future<void> _loadFirstPage(Emitter<EmployeeListState> emit) async {
    final requestId = ++_requestId;
    emit(state.copyWith(loading: true, loadingMore: false, clearFailure: true));

    final result = await _getEmployees(state.query.copyWith(page: 1));
    if (requestId != _requestId) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          loading: false,
          failure: failure,
          employees: const [],
          page: 1,
          lastPage: 1,
          total: 0,
        ),
      ),
      (page) => emit(
        state.copyWith(
          loading: false,
          employees: page.items,
          page: page.page,
          lastPage: page.lastPage,
          total: page.total,
          clearFailure: true,
        ),
      ),
    );
  }

  /// Exposed for views that keep a local text controller in sync.
  EmployeeQuery get query => state.query;
}
