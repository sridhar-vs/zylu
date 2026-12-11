import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../injection.dart';
import '../../../dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../../dashboard/presentation/bloc/dashboard_event.dart';
import '../../domain/entity/employee.dart';
import '../bloc/employee_list_bloc.dart';
import '../bloc/employee_list_event.dart';
import '../view/employee_detail_view.dart';
import '../view/employee_form_view.dart';
import 'employee_avatar.dart';
import 'status_badge.dart';
import 'tenure_chip.dart';

class EmployeeCard extends StatelessWidget {
  const EmployeeCard({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final highlighted = employee.isHighlighted;
    final palette = HighlightPalette.of(context);
    final scheme = Theme.of(context).colorScheme;

    final cardColor = highlighted ? palette.background : scheme.surface;
    final borderColor = highlighted
        ? palette.border.withValues(alpha: 0.75)
        : scheme.outlineVariant.withValues(alpha: 0.7);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: highlighted ? 1.3 : 1),
      ),
      child: InkWell(
        onTap: () => _openDetail(context),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: highlighted ? palette.border : Colors.transparent,
                width: 5,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(12, 12, 2, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmployeeAvatar(employee: employee, radius: 25),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            employee.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: highlighted
                                  ? palette.foreground
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        TenureChip(employee: employee),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${employee.designation} · ${employee.departmentName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        StatusBadge(status: employee.status),
                        const SizedBox(width: 8),
                        Text(
                          employee.employeeCode,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (highlighted) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.verified, size: 14, color: palette.border),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Employee actions',
                icon: const Icon(Icons.more_vert, size: 20),
                onSelected: (value) {
                  if (value == 'edit') {
                    _edit(context);
                  } else if (value == 'delete') {
                    _delete(context);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18),
                        SizedBox(width: 10),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openDetail(BuildContext context) async {
    await openEmployeeDetail(context, employee);
    if (!context.mounted) return;
    context.read<EmployeeListBloc>().add(const EmployeeListRefreshed());
    context.read<DashboardBloc>().add(const DashboardRefreshed());
  }

  Future<void> _edit(BuildContext context) async {
    final updated = await openEmployeeForm(context, employee: employee);
    if (updated == null || !context.mounted) return;

    context.read<EmployeeListBloc>().add(const EmployeeListRefreshed());
    context.read<DashboardBloc>().add(const DashboardRefreshed());
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete employee?'),
        content: Text(
          '${employee.fullName} (${employee.employeeCode}) will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final result = await context.read<AppDependencies>().deleteEmployee(
      employee.id,
    );

    if (!context.mounted) return;

    switch (result) {
      case Left(value: final failure):
        messenger.showSnackBar(SnackBar(content: Text(failure.message)));
      case Right():
        context.read<EmployeeListBloc>().add(const EmployeeListRefreshed());
        context.read<DashboardBloc>().add(const DashboardRefreshed());
        messenger.showSnackBar(
          SnackBar(content: Text('${employee.fullName} was deleted.')),
        );
    }
  }
}
