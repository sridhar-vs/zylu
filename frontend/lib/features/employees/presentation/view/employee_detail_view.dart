import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/formatters/formatters.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../injection.dart';
import '../../domain/entity/employee.dart';
import '../bloc/employee_detail_bloc.dart';
import '../bloc/employee_detail_event.dart';
import '../bloc/employee_detail_state.dart';
import '../widget/employee_avatar.dart';
import '../widget/status_badge.dart';
import '../widget/tenure_chip.dart';
import 'employee_form_view.dart';

/// Pushes the profile page with its own [EmployeeDetailBloc].
Future<void> openEmployeeDetail(BuildContext context, Employee employee) {
  final dependencies = context.read<AppDependencies>();
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => dependencies.createEmployeeDetailBloc(employee),
        child: EmployeeDetailView(employee: employee),
      ),
    ),
  );
}

class EmployeeDetailView extends StatefulWidget {
  const EmployeeDetailView({super.key, required this.employee});

  final Employee employee;

  @override
  State<EmployeeDetailView> createState() => _EmployeeDetailViewState();
}

class _EmployeeDetailViewState extends State<EmployeeDetailView> {
  Future<void> _edit(Employee current) async {
    final updated = await openEmployeeForm(context, employee: current);
    if (updated == null || !mounted) return;

    context.read<EmployeeDetailBloc>().add(EmployeeDetailUpdated(updated));
  }

  Future<void> _delete(Employee current) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete employee?'),
        content: Text(
          '${current.fullName} (${current.employeeCode}) will be permanently removed.',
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

    if (confirmed != true || !mounted) return;

    context.read<EmployeeDetailBloc>().add(
      const EmployeeDetailDeleteRequested(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EmployeeDetailBloc, EmployeeDetailState>(
      listenWhen: (previous, current) =>
          previous.deleted != current.deleted ||
          previous.error != current.error,
      listener: (context, state) {
        final employee = state.employee;
        final messenger = ScaffoldMessenger.of(context);

        if (state.deleted) {
          Navigator.of(context).pop();
          messenger.showSnackBar(
            SnackBar(content: Text('${employee.fullName} was deleted.')),
          );
        } else if (state.error != null) {
          messenger.showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      child: BlocBuilder<EmployeeDetailBloc, EmployeeDetailState>(
        builder: (context, state) {
          final employee = state.employee;
          final scheme = Theme.of(context).colorScheme;
          final palette = HighlightPalette.of(context);
          final highlighted = employee.isHighlighted;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Employee profile'),
              actions: [
                IconButton(
                  tooltip: 'Edit employee',
                  onPressed: state.deleting ? null : () => _edit(employee),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete employee',
                  onPressed: state.deleting ? null : () => _delete(employee),
                  icon: const Icon(Icons.delete_outline),
                ),
                const SizedBox(width: 4),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: highlighted ? palette.background : scheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: highlighted
                          ? palette.border.withValues(alpha: 0.8)
                          : scheme.outlineVariant.withValues(alpha: 0.6),
                      width: highlighted ? 1.4 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      EmployeeAvatar(employee: employee, radius: 42),
                      const SizedBox(height: 12),
                      Text(
                        employee.fullName,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: highlighted
                              ? palette.foreground
                              : scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        employee.designation,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          StatusBadge(status: employee.status),
                          TenureChip(employee: employee, compact: false),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: scheme.surface.withValues(alpha: 0.75),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: Text(
                              employee.employeeCode,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (highlighted) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: palette.border.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.workspace_premium,
                          color: palette.border,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Veteran employee with ${employee.tenureLabel} of service. '
                            'Highlighted in green because they are active and have '
                            'completed more than 5 years with the organization.',
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: palette.foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                _infoCard(
                  context,
                  title: 'Contact',
                  children: [
                    _infoTile(
                      context,
                      icon: Icons.mail_outline,
                      label: 'Email',
                      value: employee.email,
                    ),
                    _infoTile(
                      context,
                      icon: Icons.phone_outlined,
                      label: 'Phone',
                      value: employee.phone?.isNotEmpty == true
                          ? employee.phone!
                          : 'Not provided',
                    ),
                  ],
                ),
                _infoCard(
                  context,
                  title: 'Employment',
                  children: [
                    _infoTile(
                      context,
                      icon: Icons.apartment_outlined,
                      label: 'Department',
                      value: employee.departmentName,
                    ),
                    _infoTile(
                      context,
                      icon: Icons.badge_outlined,
                      label: 'Employee code',
                      value: employee.employeeCode,
                    ),
                    _infoTile(
                      context,
                      icon: Icons.event_outlined,
                      label: 'Joined on',
                      value: formatDate(employee.joiningDate),
                    ),
                    _infoTile(
                      context,
                      icon: Icons.hourglass_bottom,
                      label: 'Tenure',
                      value: employee.tenureLabel,
                    ),
                    _infoTile(
                      context,
                      icon: Icons.payments_outlined,
                      label: 'Annual salary',
                      value: formatCurrency(employee.salary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: state.deleting ? null : () => _delete(employee),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.error,
                    side: BorderSide(
                      color: scheme.error.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: state.deleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                  label: const Text('Delete employee'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoCard(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _infoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: scheme.onSurfaceVariant),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
