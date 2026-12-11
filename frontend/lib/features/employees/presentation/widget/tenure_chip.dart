import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entity/employee.dart';

class TenureChip extends StatelessWidget {
  const TenureChip({super.key, required this.employee, this.compact = true});

  final Employee employee;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = HighlightPalette.of(context);
    final scheme = Theme.of(context).colorScheme;

    if (employee.isHighlighted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: palette.border,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium, size: 12, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              compact ? '5+ yrs' : '5+ years with us',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history, size: 12, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            employee.tenureLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
