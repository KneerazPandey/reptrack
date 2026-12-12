import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/utils/unit_formatter.dart';
import 'package:reptrack/features/main/stats/presentation/widgets/log_bodyweight_sheet.dart';

enum TimeRange { d30, d90, y1 }

class BodyweightScreen extends ConsumerStatefulWidget {
  const BodyweightScreen({super.key});

  @override
  ConsumerState<BodyweightScreen> createState() => _BodyweightScreenState();
}

class _BodyweightScreenState extends ConsumerState<BodyweightScreen> {
  TimeRange _range = TimeRange.d90;

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('bodyweights');
    // Sort all entries oldest to newest for the chart
    final allEntries = box.values.toList()
      ..sort(
        (a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime),
      );

    // Filter based on selected range
    final now = DateTime.now();
    final cutoff = _range == TimeRange.d30
        ? now.subtract(const Duration(days: 30))
        : _range == TimeRange.d90
        ? now.subtract(const Duration(days: 90))
        : now.subtract(const Duration(days: 365));

    final filteredEntries = allEntries
        .where((e) => (e['date'] as DateTime).isAfter(cutoff))
        .toList();

    // Calculate stats
    final currentWeight = allEntries.isNotEmpty
        ? allEntries.last['weight'] as double
        : null;
    double? diff;
    if (filteredEntries.isNotEmpty && currentWeight != null) {
      final oldestInRange = filteredEntries.first['weight'] as double;
      diff = currentWeight - oldestInRange;
    }

    // Chart Data
    final spots = <FlSpot>[];
    for (var i = 0; i < filteredEntries.length; i++) {
      spots.add(FlSpot(i.toDouble(), filteredEntries[i]['weight'] as double));
    }

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Custom Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: context.colors.onSurface,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    'Bodyweight',
                    style: TextStyle(
                      color: context.colors.onSurface,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                children: [
                  // Chart Card
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CURRENT',
                                  style: TextStyle(
                                    color: context.colors.onSurfaceVariant,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      currentWeight != null
                                          ? '$currentWeight'
                                          : '--',
                                      style: TextStyle(
                                        color: context.colors.onSurface,
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      ref.weightUnit,
                                      style: TextStyle(
                                        color: context.colors.onSurfaceVariant,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (diff != null && diff != 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E3A8A), // Dark blue
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)} kg in ${_range == TimeRange.d30
                                      ? '30'
                                      : _range == TimeRange.d90
                                      ? '90'
                                      : '365'} days',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // Chart
                        if (spots.length >= 2)
                          SizedBox(
                            height: 140,
                            child: LineChart(
                              LineChartData(
                                minY:
                                    spots
                                        .map((s) => s.y)
                                        .reduce((a, b) => a < b ? a : b) -
                                    1,
                                maxY:
                                    spots
                                        .map((s) => s.y)
                                        .reduce((a, b) => a > b ? a : b) +
                                    1,
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval: 1,
                                  getDrawingHorizontalLine: (value) => FlLine(
                                    color: context.colors.outline.withValues(
                                      alpha: 0.5,
                                    ),
                                    strokeWidth: 1,
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 30,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          value.toInt().toString(),
                                          style: TextStyle(
                                            color:
                                                context.colors.onSurfaceVariant,
                                            fontSize: 10,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                lineTouchData: const LineTouchData(
                                  enabled: false,
                                ),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: spots,
                                    isCurved: true,
                                    color: const Color(0xFF3B82F6), // Blue line
                                    barWidth: 2,
                                    dotData: FlDotData(
                                      show: true,
                                      getDotPainter:
                                          (spot, percent, barData, index) {
                                            if (index == spots.length - 1) {
                                              return FlDotCirclePainter(
                                                radius: 4,
                                                color: const Color(0xFF3B82F6),
                                                strokeWidth: 0,
                                              );
                                            }
                                            return FlDotCirclePainter(
                                              radius: 0,
                                              color: Colors.transparent,
                                              strokeWidth: 0,
                                            );
                                          },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          Text(
                            'Log at least 2 entries to see chart.',
                            style: TextStyle(
                              color: context.colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),

                        const SizedBox(height: AppSpacing.lg),

                        // Segmented Toggle
                        Container(
                          height: 40,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: context.colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              _buildRangeTab('30d', TimeRange.d30),
                              _buildRangeTab('90d', TimeRange.d90),
                              _buildRangeTab('1y', TimeRange.y1),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Log List
                  Text(
                    'LOG',
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (allEntries.isEmpty)
                    Text(
                      'No entries yet.',
                      style: TextStyle(color: context.colors.onSurfaceVariant),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: allEntries.reversed.take(10).map((e) {
                          final d = e['date'] as DateTime;
                          final isLast = e == allEntries.reversed.take(10).last;
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: 16,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      DateFormat('EEE d MMM').format(d),
                                      style: TextStyle(
                                        color: context.colors.onSurface,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${e['weight']} kg',
                                      style: TextStyle(
                                        color: context.colors.onSurface,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!isLast)
                                Divider(
                                  height: 1,
                                  color: context.colors.surfaceContainerHighest,
                                ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  const SizedBox(height: 100), // Bottom padding
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: context.theme.scaffoldBackgroundColor,
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: () {
                showLogBodyweightSheet(context, () {
                  setState(() {}); // Refresh chart after saving
                });
              },
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Log bodyweight',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRangeTab(String label, TimeRange range) {
    final isSelected = _range == range;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _range = range),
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
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
