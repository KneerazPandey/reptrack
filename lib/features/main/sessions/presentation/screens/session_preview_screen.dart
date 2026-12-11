import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/app_snackbar.dart';
import 'package:reptrack/features/main/exercises/data/repository/exercise_repository.dart';
import 'package:reptrack/features/main/exercises/domain/models/exercise.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';

class SessionPreviewScreen extends ConsumerWidget {
  const SessionPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSplit = ref.watch(activeSplitProvider);
    final exerciseRepo = ref.watch(exerciseRepositoryProvider);
    final lastSession = ref.watch(lastSessionForActiveDayProvider);

    // Guard against no split

    if (activeSplit == null || activeSplit.days.isEmpty) {
      return Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: context.theme.scaffoldBackgroundColor,
          leading: IconButton(
            icon: Icon(Icons.close_rounded, color: context.colors.onSurface),
            onPressed: () => context.pop(),
          ),
        ),

        body: Center(
          child: Text(
            'No active split found.',
            style: TextStyle(color: context.colors.onSurface),
          ),
        ),
      );
    }

    final today = activeSplit.days.first;
    final exercises = today.exerciseIds
        .map((id) => exerciseRepo.getById(id))
        .whereType<Exercise>()
        .toList();

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: context.colors.onSurface,
            size: 18,
          ),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activeSplit.name.toUpperCase(),
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              today.name,
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];

                    // Find previous sets for this exercise
                    final prevSessionExercise = lastSession?.exercises
                        .where((e) => e.exerciseId == exercise.id)
                        .firstOrNull;
                    final prevSets = prevSessionExercise?.sets ?? [];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _buildExerciseRow(context, exercise, prevSets),
                    );
                  },
                ),
              ),
            ],
          ),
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
            child: FilledButton(
              onPressed: exercises.isEmpty
                  ? null
                  : () {
                      context.push(AppRoutes.activeSession);
                    },
              style: FilledButton.styleFrom(
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                exercises.isEmpty
                    ? 'No exercises — edit split first'
                    : 'Start session',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseRow(
    BuildContext context,
    Exercise exercise,
    List<dynamic> prevSets,
  ) {
    // Format last time string (e.g., "60kg x 8,8,7")
    String? lastTimeStr;
    if (prevSets.isNotEmpty) {
      final weights = prevSets.map((s) => s.weight).toSet();
      final weightStr = weights.length == 1 ? '${weights.first}kg' : 'Mixed';
      final repsStr = prevSets.map((s) => s.fullReps).join(', ');
      lastTimeStr = 'Last: $weightStr × $repsStr';
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lastTimeStr ?? 'No previous data',
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '3 sets', // Placeholder for target sets
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
