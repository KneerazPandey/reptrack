import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/utils/unit_formatter.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';

class ExerciseProgressScreen extends ConsumerWidget {
  final String exerciseId;
  final String exerciseName;

  const ExerciseProgressScreen({
    super.key,
    required this.exerciseId,
    required this.exerciseName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allSessions = ref
        .watch(sessionProvider)
        .where((s) => s.endedAt != null)
        .toList();

    // Extract all sets for this exercise
    final List<WorkoutSet> allSets = [];
    for (final s in allSessions) {
      for (final ex in s.exercises) {
        if (ex.exerciseId == exerciseId) {
          allSets.addAll(ex.sets);
        }
      }
    }
    allSets.sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
    if (allSets.isEmpty) {
      return Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        appBar: AppBar(title: Text(exerciseName)),
        body: const Center(child: Text('No data for this exercise yet.')),
      );
    }

    // Calculate PRs
    final bestSet = allSets.reduce((a, b) => a.weight > b.weight ? a : b);
    final bestReps = allSets.reduce((a, b) => a.fullReps > b.fullReps ? a : b);
    final best1RM = allSets.reduce((a, b) {
      final a1 = a.weight * (1 + a.fullReps / 30);
      final b1 = b.weight * (1 + b.fullReps / 30);
      return a1 > b1 ? a : b;
    });
    final max1RM = best1RM.weight * (1 + best1RM.fullReps / 30);

    // Build chart data (weight over time)
    final chartSpots = <FlSpot>[];
    for (var i = 0; i < allSets.length; i++) {
      chartSpots.add(FlSpot(i.toDouble(), allSets[i].weight));
    }

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        title: Text(
          exerciseName,
          style: TextStyle(
            color: context.colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: context.colors.onSurface,
            size: 18,
          ),
          onPressed: () => context.pop(),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chart
            Container(
              height: 220,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (spots) => spots.map((s) {
                        return LineTooltipItem(
                          ref.displayWeight(s.y),
                          TextStyle(
                            color: context.colors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: chartSpots,
                      isCurved: true,
                      color: context.colors.primary,
                      barWidth: 3,
                      dotData: FlDotData(show: chartSpots.length < 15),
                      belowBarData: BarAreaData(
                        show: true,
                        color: context.colors.primary.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // PR Cards
            Row(
              children: [
                Expanded(
                  child: _prCard(
                    context,
                    'Heaviest',
                    ref.displayWeight(bestSet.weight),
                    '${bestSet.fullReps} reps',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _prCard(
                    context,
                    'Most reps',
                    '${bestReps.fullReps}',
                    'at ${ref.displayWeight(bestReps.weight)}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _prCard(
                    context,
                    'Est. 1RM',
                    ref.displayVolume(max1RM),
                    ref.weightUnit,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Recent sets
            Text(
              'RECENT SETS',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ...allSets.reversed.take(10).map((s) {
              final d = s.loggedAt.toLocal();
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${d.day}/${d.month}',
                      style: TextStyle(
                        color: context.colors.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${ref.displayWeightNumber(s.weight)} ${ref.weightUnit} × ${s.fullReps}',
                      style: TextStyle(
                        color: context.colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _prCard(
    BuildContext context,
    String label,
    String value,
    String subtitle,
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
            label,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: context.colors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
