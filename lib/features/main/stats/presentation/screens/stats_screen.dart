import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/utils/unit_formatter.dart';
import 'package:reptrack/features/main/stats/presentation/providers/stats_provider.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(overallStatsProvider);
    final range = ref.watch(statsRangeProvider);

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Statistics',
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Time Range Toggle
              _buildToggle(context, ref, range),
              const SizedBox(height: AppSpacing.lg),

              // Stats Row
              _buildTopStats(context, stats),
              const SizedBox(height: AppSpacing.xl),

              // Volume Chart
              _buildSectionLabel(
                context,
                'VOLUME (${ref.weightUnit.toUpperCase()})',
              ),
              const SizedBox(height: AppSpacing.md),
              _buildVolumeChart(context, stats),
              const SizedBox(height: AppSpacing.xl),

              // Muscle Distribution
              _buildSectionLabel(context, 'MUSCLE GROUP SPLIT'),
              const SizedBox(height: AppSpacing.md),
              _buildMusclePie(context, stats),
              const SizedBox(height: AppSpacing.xl),

              // Most trained
              _buildMostTrained(context, stats),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggle(
    BuildContext context,
    WidgetRef ref,
    StatsTimeRange current,
  ) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildToggleTab(context, ref, 'Week', StatsTimeRange.week, current),
          _buildToggleTab(context, ref, 'Month', StatsTimeRange.month, current),
        ],
      ),
    );
  }

  Widget _buildToggleTab(
    BuildContext context,
    WidgetRef ref,
    String label,
    StatsTimeRange type,
    StatsTimeRange current,
  ) {
    final isSelected = type == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(statsRangeProvider.notifier).state = type,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? context.colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? context.colors.onPrimary
                  : context.colors.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopStats(BuildContext context, OverallStats stats) {
    return Row(
      children: [
        Expanded(
          child: _statCard(context, '${stats.workouts}', 'Workouts', null),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _statCard(
            context,
            '${stats.streak} days',
            'Streak',
            const Color(0xFFF59E0B),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: _statCard(context, '${stats.sessions}', 'Sets', null)),
      ],
    );
  }

  Widget _statCard(
    BuildContext context,
    String value,
    String label,
    Color? accent,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: accent ?? context.colors.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        color: context.colors.onSurfaceVariant,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildVolumeChart(BuildContext context, OverallStats stats) {
    // 1. Calculate max value safely
    double maxValue = 0;
    for (final p in stats.volumeChart) {
      if (p.value > maxValue) maxValue = p.value;
    }

    // 2. If there's no data, don't show an empty broken chart
    if (maxValue == 0) {
      return Container(
        height: 180,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            'Log a workout to see volume trends.',
            style: TextStyle(color: context.colors.onSurfaceVariant),
          ),
        ),
      );
    }

    // 3. Define interval. maxY is 1.2x the highest value.
    // horizontalInterval should be 25% of the highest value, but never 0.
    final double maxY = maxValue * 1.2;
    final double gridInterval = maxValue > 0 ? maxValue * 0.25 : 10;

    return Container(
      height: 180,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: BarChart(
        BarChartData(
          maxY: maxY,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= stats.volumeChart.length)
                    return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      stats.volumeChart[value.toInt()].label,
                      style: TextStyle(
                        color: context.colors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: gridInterval, // 👈 Safe from being 0
            getDrawingHorizontalLine: (value) => FlLine(
              color: context.colors.outline.withValues(alpha: 0.5),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(stats.volumeChart.length, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: stats.volumeChart[i].value,
                  color: context.colors.primary,
                  width: 18,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildMusclePie(BuildContext context, OverallStats stats) {
    if (stats.muscleDistribution.isEmpty) {
      return Text(
        'No data yet',
        style: TextStyle(color: context.colors.onSurfaceVariant),
      );
    }

    final colors = [
      context.colors.primary,
      const Color(0xFF3B82F6),
      const Color(0xFFF59E0B),
      const Color(0xFFEF4444),
      const Color(0xFF8B5CF6),
      const Color(0xFF22C55E),
      const Color(0xFFEC4899),
    ];

    return Row(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 35,
              sections: List.generate(stats.muscleDistribution.length, (i) {
                final m = stats.muscleDistribution[i];
                return PieChartSectionData(
                  value: m.percentage * 100,
                  color: colors[i % colors.length],
                  radius: 30,
                  showTitle: false,
                );
              }),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(stats.muscleDistribution.length, (i) {
              final m = stats.muscleDistribution[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${m.muscle} ${(m.percentage * 100).toInt()}%',
                      style: TextStyle(
                        color: context.colors.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMostTrained(BuildContext context, OverallStats stats) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.fitness_center_rounded,
              color: context.colors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MOST TRAINED',
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  stats.mostTrainedExercise.isEmpty
                      ? '—'
                      : stats.mostTrainedExercise,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${stats.mostTrainedSets} sets',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
