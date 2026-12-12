import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/utils/unit_formatter.dart';
import 'package:reptrack/features/main/exercises/data/repository/exercise_repository.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/profile_provider.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/active_session_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/next_workout_provider.dart';
import 'package:reptrack/features/main/stats/presentation/providers/stats_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final activeSplit = ref.watch(activeSplitProvider);
    final nextInfo = ref.watch(nextWorkoutProvider);
    final streak = ref.watch(overallStatsProvider).streak;

    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dateString =
        "${weekdays[now.weekday - 1]} ${now.day} ${months[now.month - 1]}";

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.md),

              // ---------- Header ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateString,
                        style: TextStyle(
                          color: context.colors.onSurfaceVariant,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Hi, ${profile?.name ?? 'Athlete'}',
                        style: TextStyle(
                          color: context.colors.onSurface,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  // Replace the hardcoded streak badge with this:
                  if (streak > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A1A00),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xFFF59E0B),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$streak-day streak', // e.g., "5-day streak" or "1-day streak"
                            style: const TextStyle(
                              color: Color(0xFFF59E0B),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: AppSpacing.xl),

              // ---------- Main content ----------
              if (activeSplit == null)
                _buildEmptyState(context, ref)
              else if (ref.watch(hasActiveSessionProvider))
                _buildResumeSessionState(context, ref)
              else if (nextInfo.isDoneToday)
                _buildDoneTodayState(context, nextInfo, ref)
              else if (nextInfo.hasMissedDay) // 👈 NEW
                _buildMultipleOptionsState(context, ref, activeSplit, nextInfo)
              else
                _buildTodayWorkout(context, ref, activeSplit, nextInfo),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // RESUME SESSION
  // ==========================================
  Widget _buildResumeSessionState(BuildContext context, WidgetRef ref) {
    final session = ref.watch(activeSessionProvider)!;
    final elapsed = DateTime.now().difference(session.startedAt);
    final minutes = elapsed.inMinutes;

    return Column(
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.play_circle_outline_rounded,
              color: context.colors.primary,
              size: 64,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Workout in progress',
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'You started ${session.dayName} $minutes min ago',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statItem(context, '$minutes min', 'Elapsed'),
              _statItem(context, '${session.totalSetCount}', 'Sets'),
              _statItem(
                context,
                ref.displayVolume(session.totalVolume),
                'Volume',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton.icon(
            onPressed: () => context.push(AppRoutes.activeSession),
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: const Text(
              'Resume workout',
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
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () async {
              final confirm = await _confirmDiscard(context);
              if (confirm == true) {
                await ref.read(activeSessionProvider.notifier).discardSession();
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Discard workout',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Future<bool?> _confirmDiscard(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.colors.surface,
        title: Text(
          'Discard workout?',
          style: TextStyle(color: context.colors.onSurface),
        ),
        content: Text(
          'This will permanently delete your in-progress session.',
          style: TextStyle(color: context.colors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MULTIPLE OPTIONS (missed day + suggested)
  // ==========================================
  Widget _buildMultipleOptionsState(
    BuildContext context,
    WidgetRef ref,
    dynamic activeSplit,
    NextWorkoutInfo nextInfo,
  ) {
    final missedOption = nextInfo.options.firstWhere((o) => o.isMissed);
    final suggestedOption = nextInfo.options.firstWhere((o) => o.isSuggested);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          margin: const EdgeInsets.only(bottom: AppSpacing.lg),
          decoration: BoxDecoration(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: Color(0xFFF59E0B),
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'You missed ${missedOption.day.name}. Pick one to do today.',
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        _buildWorkoutOptionCard(
          context,
          ref,
          activeSplit,
          option: missedOption,
          label: 'MISSED',
          labelColor: const Color(0xFFF59E0B),
          buttonLabel: 'Do this instead',
          buttonStyle: _OptionButtonStyle.outlined,
        ),

        const SizedBox(height: AppSpacing.md),

        _buildWorkoutOptionCard(
          context,
          ref,
          activeSplit,
          option: suggestedOption,
          label: "TODAY'S ROTATION",
          labelColor: context.colors.primary,
          buttonLabel: 'Start workout',
          buttonStyle: _OptionButtonStyle.filled,
        ),
      ],
    );
  }

  Widget _buildWorkoutOptionCard(
    BuildContext context,
    WidgetRef ref,
    dynamic activeSplit, {
    required WorkoutOption option,
    required String label,
    required Color labelColor,
    required String buttonLabel,
    required _OptionButtonStyle buttonStyle,
  }) {
    final exerciseRepo = ref.watch(exerciseRepositoryProvider);
    final exercises = option.day.exerciseIds
        .map((id) => exerciseRepo.getById(id))
        .whereType<dynamic>()
        .toList();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: option.isSuggested
              ? context.colors.primary
              : context.colors.surfaceContainerHighest,
          width: option.isSuggested ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: labelColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            option.day.name,
            style: TextStyle(
              color: context.colors.onSurface,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${exercises.length} exercises · about 45 min',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: buttonStyle == _OptionButtonStyle.filled
                ? FilledButton.icon(
                    onPressed: () {
                      ref.read(selectedDayProvider.notifier).state = option.day;
                      context.push(AppRoutes.sessionPreview);
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    label: Text(
                      buttonLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.colors.primary,
                      foregroundColor: context.colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () {
                      ref.read(selectedDayProvider.notifier).state = option.day;
                      context.push(AppRoutes.sessionPreview);
                    },
                    icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                    label: Text(
                      buttonLabel,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.colors.onSurface,
                      side: BorderSide(
                        color: context.colors.outline,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EMPTY STATE (no split)
  // ==========================================
  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: context.colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.outline, width: 2),
            ),
            child: Icon(
              Icons.fitness_center_rounded,
              color: context.colors.primary,
              size: 48,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'No active split yet',
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          "Choose a template or build your own.\nThen Today's Workout will show up right here.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 60),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () => context.push(AppRoutes.pickSplit),
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.primary,
              foregroundColor: context.colors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Pick a template',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: () => context.push(AppRoutes.splitEditor),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.colors.onSurface,
              side: BorderSide(color: context.colors.outline, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Create custom split',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // DONE TODAY
  // ==========================================
  Widget _buildDoneTodayState(
    BuildContext context,
    NextWorkoutInfo info,
    WidgetRef ref,
  ) {
    final lastSession = info.lastSession!;
    final minutes = lastSession.duration?.inMinutes ?? 0;

    return Column(
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_rounded,
              color: context.colors.primary,
              size: 64,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Great job today! 🎉',
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'You completed ${lastSession.dayName}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statItem(context, '$minutes min', 'Duration'),
              _statItem(context, '${lastSession.totalSetCount}', 'Sets'),
              _statItem(
                context,
                ref.displayVolume(lastSession.totalVolume),
                'Volume',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Text(
            'Come back tomorrow for your next workout. Rest up! 💪',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TODAY'S WORKOUT (ready to start)
  // ==========================================
  Widget _buildTodayWorkout(
    BuildContext context,
    WidgetRef ref,
    dynamic activeSplit,
    NextWorkoutInfo nextInfo,
  ) {
    final exerciseRepo = ref.watch(exerciseRepositoryProvider);
    final today = nextInfo.today!;

    final exercises = (today.exerciseIds as List<String>)
        .map((id) => exerciseRepo.getById(id))
        .whereType<dynamic>()
        .toList();

    final hasExercises = exercises.isNotEmpty;

    String lastTrainedHint = '';
    if (nextInfo.lastSession != null) {
      final daysAgo = DateTime.now()
          .difference(nextInfo.lastSession!.endedAt!)
          .inDays;
      lastTrainedHint = daysAgo == 1
          ? 'Last trained yesterday'
          : 'Last trained $daysAgo days ago';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.colors.surfaceContainerHighest,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "TODAY'S WORKOUT",
                    style: TextStyle(
                      color: context.colors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    activeSplit.name,
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                today.name,
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                hasExercises
                    ? '${exercises.length} exercises · about 45 min'
                    : 'No exercises added yet',
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
              if (lastTrainedHint.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  lastTrainedHint,
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],

              if (hasExercises) ...[
                const SizedBox(height: AppSpacing.md),
                Divider(color: context.colors.outline, height: 1),
                const SizedBox(height: AppSpacing.md),

                ...exercises
                    .take(3)
                    .map(
                      (ex) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                ex.name,
                                style: TextStyle(
                                  color: context.colors.onSurface,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              ex.muscleGroup,
                              style: TextStyle(
                                color: context.colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                if (exercises.length > 3)
                  Text(
                    '+ ${exercises.length - 3} more',
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () {
                      context.push(AppRoutes.sessionPreview);
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    label: const Text(
                      'Start workout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.colors.primary,
                      foregroundColor: context.colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () {
                      context.push(AppRoutes.splitEditor, extra: activeSplit);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: const Text(
                      'Add exercises',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.colors.primary,
                      foregroundColor: context.colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () {
              context.push(AppRoutes.splitEditor, extra: activeSplit);
            },
            icon: Icon(
              Icons.edit_outlined,
              size: 18,
              color: context.colors.onSurface,
            ),
            label: Text(
              'Edit split',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: context.colors.onSurface,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: context.colors.outline, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// 👇 Enum goes OUTSIDE the class, at file scope
enum _OptionButtonStyle { filled, outlined }
