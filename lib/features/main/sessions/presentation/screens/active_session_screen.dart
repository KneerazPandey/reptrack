import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/app_snackbar.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/active_session_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/rest_timer_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/widgets/finish_workout_dialog.dart';
import 'package:reptrack/features/main/sessions/presentation/widgets/rest_timer_bar.dart';
import 'package:reptrack/features/main/sessions/presentation/widgets/rest_timer_overlay.dart';
import 'package:reptrack/features/main/sessions/presentation/widgets/set_logger_sheet.dart';
import 'package:reptrack/features/main/splits/presentation/widgets/exercise_picker_sheet.dart';

class ActiveSessionScreen extends ConsumerStatefulWidget {
  const ActiveSessionScreen({super.key});

  @override
  ConsumerState<ActiveSessionScreen> createState() =>
      _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(activeSessionProvider.notifier);
      final current = ref.read(activeSessionProvider);

      // Only start a new session if there's nothing in memory AND nothing on disk
      if (current == null) {
        notifier.startSession();
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  Future<void> _finishSession() async {
    // Check for zero sets BEFORE showing the confirm dialog
    final session = ref.read(activeSessionProvider);
    if (session == null || session.totalSetCount == 0) {
      context.showError('Log at least one set before finishing.');
      return;
    }

    final confirmed = await showFinishWorkoutDialog(context);
    if (!confirmed) return;

    try {
      final finished = await ref
          .read(activeSessionProvider.notifier)
          .finishSession();
      if (mounted) {
        context.showSuccess('Session completed! 🎉');
        context.go(AppRoutes.sessionSummary, extra: finished);
      }
    } catch (e) {
      if (mounted) context.showError('Failed to save: $e');
    }
  }

  Future<void> _addExerciseMidSession() async {
    final selected = await showExercisePicker(context);
    if (selected == null || selected.isEmpty) return;

    for (final ex in selected) {
      ref
          .read(activeSessionProvider.notifier)
          .addExercise(
            exerciseId: ex.id,
            exerciseName: ex.name,
            muscleGroup: ex.muscleGroup,
          );
    }

    if (mounted) {
      context.showSuccess(
        selected.length == 1
            ? 'Added ${selected.first.name}'
            : 'Added ${selected.length} exercises',
      );
    }
  }

  void _showExerciseMenu(SessionExercise exercise) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ExerciseMenuSheet(
        isSkipped: exercise.skipped,
        onToggleSkip: () {
          Navigator.pop(context);
          ref
              .read(activeSessionProvider.notifier)
              .toggleSkip(exercise.exerciseId);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(activeSessionProvider);

    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatDuration(session.elapsed),
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              '${session.totalVolume.toStringAsFixed(0)} kg',
              style: TextStyle(
                color: context.colors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: _finishSession,
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('Finish'),
            ),
          ],
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.xl),
          // 👇 +1 for the "+ Add exercise" button
          itemCount: session.exercises.length + 1,
          itemBuilder: (context, index) {
            // 👇 "+ Add exercise" at the bottom
            if (index == session.exercises.length) {
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _addExerciseMidSession,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'Add exercise',
                      style: TextStyle(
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
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              );
            }

            final exercise = session.exercises[index];
            return _buildExerciseCard(session, exercise);
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: RestTimerBar(onTap: () => showRestTimerOverlay(context)),
      ),
    );
  }

  Widget _buildExerciseCard(WorkoutSession session, SessionExercise exercise) {
    final isSkipped = exercise.skipped;

    return Opacity(
      opacity: isSkipped ? 0.5 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- Header ----------
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                exercise.exerciseName,
                                style: TextStyle(
                                  color: context.colors.onSurface,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  decoration: isSkipped
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ),
                            if (isSkipped) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: context.colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Skipped',
                                  style: TextStyle(
                                    color: context.colors.onSurfaceVariant,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          exercise.muscleGroup,
                          style: TextStyle(
                            color: context.colors.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Menu button
                  GestureDetector(
                    onTap: () => _showExerciseMenu(exercise),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.more_vert_rounded,
                        color: context.colors.onSurfaceVariant,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Sets Table ----------
            if (!isSkipped && exercise.sets.isNotEmpty) ...[
              // Table header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 8,
                ),
                color: context.colors.surfaceContainerHighest,
                child: Row(
                  children: [
                    _colHeader('SET', flex: 1),
                    _colHeader('KG', flex: 2),
                    _colHeader('REPS', flex: 2),
                    _colHeader('TYPE', flex: 2),
                    _colHeader('✓', flex: 1),
                  ],
                ),
              ),
              // Set rows
              ...exercise.sets.asMap().entries.map((entry) {
                final index = entry.key;
                final set = entry.value;
                return GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => SetLoggerSheet(
                        exerciseId: exercise.exerciseId,
                        exerciseName: exercise.exerciseName,
                        muscleGroup: exercise.muscleGroup,
                        setNumber: index + 1,
                        existingSet: set,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        _cellText('${index + 1}', flex: 1),
                        _cellText(
                          set.weight
                              .toStringAsFixed(1)
                              .replaceFirst(RegExp(r'\.?0+$'), ''),
                          flex: 2,
                        ),
                        _cellText('${set.fullReps}', flex: 2),
                        Expanded(
                          flex: 2,
                          child: Text(
                            set.type.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: set.type == SetType.drop
                                  ? context.colors.primary
                                  : context.colors.onSurfaceVariant,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.check_circle_rounded,
                          color: context.colors.primary,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],

            // ---------- Action Buttons ----------
            if (!isSkipped)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    // Add set
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final lastSet = exercise.sets.isNotEmpty
                                ? exercise.sets.last
                                : null;
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => SetLoggerSheet(
                                exerciseId: exercise.exerciseId,
                                exerciseName: exercise.exerciseName,
                                muscleGroup: exercise.muscleGroup,
                                setNumber: exercise.sets.length + 1,
                                previousSet: lastSet,
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text(
                            'Add set',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.colors.onSurface,
                            side: BorderSide(color: context.colors.outline),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Drop set button (only if there's a previous set)
                    if (exercise.sets.isNotEmpty) ...[
                      const SizedBox(width: AppSpacing.sm),
                      SizedBox(
                        height: 44,
                        width: 60,
                        child: OutlinedButton(
                          onPressed: () {
                            final lastSet = exercise.sets.last;
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => SetLoggerSheet(
                                exerciseId: exercise.exerciseId,
                                exerciseName: exercise.exerciseName,
                                muscleGroup: exercise.muscleGroup,
                                setNumber: exercise.sets.length + 1,
                                previousSet: lastSet,
                                isDropSet: true,
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.colors.primary,
                            side: BorderSide(
                              color: context.colors.primary,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Icon(
                            Icons.arrow_downward_rounded,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else
              // Unskip button
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: TextButton.icon(
                    onPressed: () {
                      ref
                          .read(activeSessionProvider.notifier)
                          .toggleSkip(exercise.exerciseId);
                    },
                    icon: Icon(
                      Icons.undo_rounded,
                      size: 18,
                      color: context.colors.primary,
                    ),
                    label: Text(
                      'Unskip exercise',
                      style: TextStyle(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _colHeader(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: context.colors.onSurfaceVariant,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _cellText(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: context.colors.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ==========================================
// Exercise menu bottom sheet
// ==========================================
class _ExerciseMenuSheet extends StatelessWidget {
  final bool isSkipped;
  final VoidCallback onToggleSkip;

  const _ExerciseMenuSheet({
    required this.isSkipped,
    required this.onToggleSkip,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onToggleSkip,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Icon(
                      isSkipped ? Icons.undo_rounded : Icons.skip_next_rounded,
                      color: context.colors.onSurface,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      isSkipped ? 'Unskip exercise' : 'Skip exercise',
                      style: TextStyle(
                        color: context.colors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
