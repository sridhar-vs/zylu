import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widget/empty_state.dart';
import '../../../departments/presentation/bloc/department_bloc.dart';
import '../../../departments/presentation/bloc/department_event.dart';
import '../../../departments/presentation/bloc/department_state.dart';
import '../bloc/employee_list_bloc.dart';
import '../bloc/employee_list_event.dart';
import '../bloc/employee_list_state.dart';
import '../widget/employee_card.dart';

class EmployeeListView extends StatefulWidget {
  const EmployeeListView({super.key});

  @override
  State<EmployeeListView> createState() => _EmployeeListViewState();
}

class _EmployeeListViewState extends State<EmployeeListView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EmployeeListBloc>().add(const EmployeeListStarted());
      final departments = context.read<DepartmentBloc>();
      if (!departments.state.loaded && !departments.state.loading) {
        departments.add(const DepartmentsRequested());
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 320) {
      context.read<EmployeeListBloc>().add(
        const EmployeeListLoadMoreRequested(),
      );
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<EmployeeListBloc>().add(
        EmployeeListSearchChanged(value.trim()),
      );
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    context.read<EmployeeListBloc>().add(const EmployeeListSearchChanged(''));
    setState(() {});
  }

  Future<void> _refresh() async {
    final bloc = context.read<EmployeeListBloc>();
    final loading = bloc.stream.firstWhere((state) => state.loading);
    bloc.add(const EmployeeListRefreshed());
    await loading;
    await bloc.stream.firstWhere((state) => !state.loading);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EmployeeListBloc>().state;
    final departments = context.watch<DepartmentBloc>().state;

    return Column(
      children: [
        _buildToolbar(context, state, departments),
        Expanded(child: _buildBody(context, state)),
      ],
    );
  }

  Widget _buildToolbar(
    BuildContext context,
    EmployeeListState state,
    DepartmentState departments,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final palette = HighlightPalette.of(context);
    final query = state.query;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search name, code, email or role',
              prefixIcon: const Icon(Icons.search, size: 21),
              isDense: true,
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: _clearSearch,
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _departmentFilter(context, state, departments)),
              const SizedBox(width: 8),
              _sortButton(context, state),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final option in const [
                  ('', 'All'),
                  ('active', 'Active'),
                  ('on_leave', 'On leave'),
                  ('inactive', 'Inactive'),
                ]) ...[
                  ChoiceChip(
                    label: Text(option.$2),
                    selected: query.status == option.$1,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => context.read<EmployeeListBloc>().add(
                      EmployeeListStatusChanged(option.$1),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                FilterChip(
                  avatar: Icon(
                    Icons.workspace_premium,
                    size: 15,
                    color: query.onlyHighlighted
                        ? palette.foreground
                        : scheme.onSurfaceVariant,
                  ),
                  label: const Text('5+ years'),
                  selected: query.onlyHighlighted,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  selectedColor: palette.background,
                  side: BorderSide(
                    color: query.onlyHighlighted
                        ? palette.border
                        : scheme.outlineVariant,
                  ),
                  onSelected: (value) => context.read<EmployeeListBloc>().add(
                    EmployeeListHighlightChanged(value),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Active & 5+ years highlighted in green',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                '${state.total} employee${state.total == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _departmentFilter(
    BuildContext context,
    EmployeeListState state,
    DepartmentState departments,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final selected = departments.byId(state.query.departmentId);

    return PopupMenuButton<int>(
      tooltip: 'Filter by department',
      onSelected: (value) => context.read<EmployeeListBloc>().add(
        EmployeeListDepartmentChanged(value == 0 ? null : value),
      ),
      itemBuilder: (_) => [
        const PopupMenuItem(value: 0, child: Text('All departments')),
        ...departments.departments.map(
          (department) =>
              PopupMenuItem(value: department.id, child: Text(department.name)),
        ),
      ],
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(
              Icons.apartment_outlined,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                selected?.name ?? 'All departments',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sortButton(BuildContext context, EmployeeListState state) {
    final scheme = Theme.of(context).colorScheme;
    final labels = {
      'name': 'Name',
      'tenure': 'Tenure',
      'joining': 'Joining date',
      'salary': 'Salary',
    };

    return PopupMenuButton<String>(
      tooltip:
          'Sort employees (${labels[state.query.sort] ?? state.query.sort})',
      onSelected: (value) =>
          context.read<EmployeeListBloc>().add(EmployeeListSortChanged(value)),
      itemBuilder: (_) => [
        for (final entry in labels.entries)
          CheckedPopupMenuItem(
            value: entry.key,
            checked: state.query.sort == entry.key,
            child: Text(entry.value),
          ),
      ],
      child: Container(
        height: 42,
        width: 42,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Icon(Icons.swap_vert, size: 20, color: scheme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildBody(BuildContext context, EmployeeListState state) {
    final scheme = Theme.of(context).colorScheme;

    if (state.loading && state.employees.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.failure != null && state.employees.isEmpty) {
      final failure = state.failure!;
      final isNetwork = failure is NetworkFailure;

      return EmptyState(
        icon: isNetwork ? Icons.wifi_off_rounded : Icons.cloud_off_outlined,
        title: isNetwork ? 'No network connection' : 'Could not load employees',
        message: isNetwork
            ? 'Check your connection and try again.'
            : failure.message,
        action: FilledButton.icon(
          onPressed: () => context.read<EmployeeListBloc>().add(
            const EmployeeListRefreshed(),
          ),
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
        ),
      );
    }

    if (state.employees.isEmpty) {
      return EmptyState(
        icon: Icons.person_search_outlined,
        title: state.filtersActive
            ? 'No matching employees'
            : 'No employees yet',
        message: state.filtersActive
            ? 'Try a different search, department or status filter.'
            : 'Use the Add employee button below to build your team.',
        action: state.filtersActive
            ? OutlinedButton(
                onPressed: () {
                  _debounce?.cancel();
                  _searchController.clear();
                  context.read<EmployeeListBloc>().add(
                    const EmployeeListFiltersReset(),
                  );
                  setState(() {});
                },
                child: const Text('Clear filters'),
              )
            : null,
      );
    }

    return Column(
      children: [
        if (state.loading) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              itemCount: state.employees.length + 1,
              itemBuilder: (context, index) {
                if (index == state.employees.length) {
                  if (state.loadingMore) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  }
                  if (!state.hasMore) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Center(
                        child: Text(
                          'Showing all ${state.total} employees',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox(height: 40);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: EmployeeCard(employee: state.employees[index]),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
