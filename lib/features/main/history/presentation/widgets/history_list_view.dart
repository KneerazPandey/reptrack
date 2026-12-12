import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/utils/unit_formatter.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_summary_provider.dart';

class HistoryListView extends ConsumerWidget {
  const HistoryListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions =
        ref.watch(sessionProvider).where((s) => s.endedAt != null).toList()
          ..sort((a, b) => b.endedAt!.compareTo(a.endedAt!)); // Newest first

    if (sessions.isEmpty) {
      return Center(
        child: Text(
          'No workouts logged yet.',
          style: TextStyle(color: context.colors.onSurfaceVariant),
        ),
      );
    }

    // Group sessions by "This Week" vs "Last Week" vs "Older"
    final now = DateTime.now();

    // Find the start of this week (Monday)
    final startOfThisWeek = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final startOfLastWeek = startOfThisWeek.subtract(const Duration(days: 7));

    final thisWeek = sessions.where((s) {
      final localEnd = s.endedAt!.toLocal();
      return localEnd.isAfter(startOfThisWeek) ||
          localEnd.isAtSameMomentAs(startOfThisWeek);
    }).toList();

    final lastWeek = sessions.where((s) {
      final localEnd = s.endedAt!.toLocal();
      return localEnd.isBefore(startOfThisWeek) &&
          (localEnd.isAfter(startOfLastWeek) ||
              localEnd.isAtSameMomentAs(startOfLastWeek));
    }).toList();

    final older = sessions.where((s) {
      final localEnd = s.endedAt!.toLocal();
      return localEnd.isBefore(startOfLastWeek);
    }).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.sm,
      ),
      children: [
        if (thisWeek.isNotEmpty) ...[
          _sectionLabel(context, 'THIS WEEK'),
          ...thisWeek.map((s) => _buildHistoryCard(context, ref, s)),
        ],
        if (lastWeek.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _sectionLabel(context, 'LAST WEEK'),
          ...lastWeek.map((s) => _buildHistoryCard(context, ref, s)),
        ],
        if (older.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _sectionLabel(context, 'OLDER'),
          ...older.map((s) => _buildHistoryCard(context, ref, s)),
        ],
        const SizedBox(height: 100), // Bottom nav padding
      ],
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: TextStyle(
          color: context.colors.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context,
    WidgetRef ref,
    WorkoutSession session,
  ) {
    // Check if this session had PRs

    final summary = ref.watch(sessionSummaryProvider(session));
    final hasPR = summary.newPRs.isNotEmpty;

    final localDate = session.endedAt!.toLocal();

    final dateStr = DateFormat('EEE d MMM')
        .format(localDate); // e.g., Fri 22 Nov
    final duration = session.duration;
    final durationStr = duration != null
        ? '${duration.inHours > 0 ? '${duration.inHours}h ' : ''}${duration.inMinutes % 60}m'
        : '0m';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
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
              Text(
                session.dayName,
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (hasPR)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.emoji_events_rounded,
                        size: 12,
                        color: context.colors.onPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'PR',
                        style: TextStyle(
                          color: context.colors.onPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$dateStr · $durationStr',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _statItem(
                context,
                ref.displayVolume(session.totalVolume),
                'Volume',
              ),
              const SizedBox(width: AppSpacing.lg),
              _statItem(context, '${session.totalSetCount}', 'sets'),
              const SizedBox(width: AppSpacing.lg),
              _statItem(context, '${session.totalReps}', 'reps'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(BuildContext context, String value, String label) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value,
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
