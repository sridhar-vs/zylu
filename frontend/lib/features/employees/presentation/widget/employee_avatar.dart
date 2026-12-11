import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entity/employee.dart';

class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar({
    super.key,
    required this.employee,
    this.radius = 26,
    this.backgroundColor,
    this.foregroundColor,
  });

  final Employee employee;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final palette = HighlightPalette.of(context);
    final scheme = Theme.of(context).colorScheme;

    final background =
        backgroundColor ??
        (employee.isHighlighted
            ? palette.border.withValues(alpha: 0.16)
            : scheme.primary.withValues(alpha: 0.1));
    final foreground =
        foregroundColor ??
        (employee.isHighlighted ? palette.foreground : scheme.primary);

    Widget fallback() => Text(
      employee.initials,
      style: TextStyle(
        fontSize: radius * 0.7,
        fontWeight: FontWeight.w700,
        color: foreground,
      ),
    );

    return CircleAvatar(
      radius: radius,
      backgroundColor: background,
      child: employee.photoUrl == null
          ? fallback()
          : ClipOval(
              child: Image.network(
                '${ApiConfig.baseUrl}${employee.photoUrl}',
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback(),
              ),
            ),
    );
  }
}
