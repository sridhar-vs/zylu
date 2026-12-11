import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widget/empty_state.dart';
import '../../domain/entity/stats.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<DashboardBloc>();
      if (bloc.state.stats == null && !bloc.state.loading) {
        bloc.add(const DashboardRequested());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DashboardBloc>().state;

    if (state.loading && state.stats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.failure != null && state.stats == null) {
      final failure = state.failure!;
      final isNetwork = failure is NetworkFailure;

      return EmptyState(
        icon: isNetwork ? Icons.wifi_off_rounded : Icons.insights_outlined,
        title: isNetwork ? 'No network connection' : 'Could not load insights',
        message: isNetwork
            ? 'Check your connection and try again.'
            : failure.message,
        action: FilledButton.icon(
          onPressed: () =>
              context.read<DashboardBloc>().add(const DashboardRefreshed()),
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
        ),
      );
    }

    final stats = state.stats;
    if (stats == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<DashboardBloc>();
        final done = bloc.stream.firstWhere((next) => !next.loading);
        bloc.add(const DashboardRefreshed());
        await done;
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (state.loading) const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 720 ? 4 : 2;
              final spacing = 12.0;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: width,
                    child: _StatCard(
                      icon: Icons.people_alt_outlined,
                      label: 'Total employees',
                      value: '${stats.total}',
                      caption: '${stats.recentJoiners} joined in last 90 days',
                      accent: const Color(0xFF3949AB),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _StatCard(
                      icon: Icons.check_circle_outline,
                      label: 'Active',
                      value: '${stats.active}',
                      caption:
                          '${stats.inactive} inactive · ${stats.onLeave} on leave',
                      accent: const Color(0xFF1E88E5),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _StatCard(
                      icon: Icons.workspace_premium_outlined,
                      label: '5+ year veterans',
                      value: '${stats.highlighted}',
                      caption: 'Active with 5+ years',
                      accent: const Color(0xFF2E7D32),
                      highlighted: true,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _StatCard(
                      icon: Icons.timeline_outlined,
                      label: 'Average tenure',
                      value: '${stats.avgTenureYears.toStringAsFixed(1)} yrs',
                      caption: 'Across the organization',
                      accent: const Color(0xFFEF6C00),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _departmentCard(context, stats),
          const SizedBox(height: 14),
          _veteranBanner(context, stats),
        ],
      ),
    );
  }

  Widget _departmentCard(BuildContext context, Stats stats) {
    final scheme = Theme.of(context).colorScheme;
    final palette = HighlightPalette.of(context);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'By department',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Headcount and active veterans per team',
              style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            for (final department in stats.byDepartment) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            department.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${department.active}/${department.total} active',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.workspace_premium,
                              size: 13,
                              color: palette.border,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${department.highlighted}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.foreground,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        minHeight: 7,
                        value: department.total == 0
                            ? 0
                            : department.active / department.total,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _veteranBanner(BuildContext context, Stats stats) {
    final palette = HighlightPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.workspace_premium, color: palette.border, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${stats.highlighted} long-service employees',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: palette.foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Active employees with more than 5 years in the organization '
                  'are highlighted in green throughout the directory.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: palette.foreground.withValues(alpha: 0.9),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.accent,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final Color accent;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = HighlightPalette.of(context);

    return Container(
      height: 118,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlighted ? palette.background : scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlighted
              ? palette.border.withValues(alpha: 0.6)
              : scheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: highlighted ? palette.foreground : scheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
