import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/exercises/data/repository/exercise_repository.dart';
import 'package:reptrack/features/main/exercises/domain/models/exercise.dart';
import 'package:reptrack/features/main/splits/presentation/provider/split_editor_provider.dart';
import 'package:reptrack/features/main/splits/presentation/widgets/exercise_picker_sheet.dart';

class SplitEditorStep3 extends ConsumerStatefulWidget {
  const SplitEditorStep3({super.key});

  @override
  ConsumerState<SplitEditorStep3> createState() => _SplitEditorStep3State();
}

class _SplitEditorStep3State extends ConsumerState<SplitEditorStep3> {
  int _activeDayIndex = 0;

  Future<void> _addExercises() async {
    final selected = await showExercisePicker(context);
    if (selected == null || selected.isEmpty) return;

    ref
        .read(splitEditorProvider.notifier)
        .addExercisesToDay(_activeDayIndex, selected.map((e) => e.id).toList());
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(splitEditorProvider);

    final exerciseRepo = ref.watch(exerciseRepositoryProvider);

    if (draft.days.isEmpty) {
      return const Center(child: Text('No days'));
    }

    // Guard against stale index
    if (_activeDayIndex >= draft.days.length) {
      _activeDayIndex = 0;
    }

    final day = draft.days[_activeDayIndex];
    final exercises = day.exerciseIds
        .map((id) => exerciseRepo.getById(id))
        .whereType<Exercise>()
        .toList();

    return Column(
      children: [
        // Day tabs
        SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: draft.days.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final isActive = index == _activeDayIndex;
                return GestureDetector(
                  onTap: () => setState(() => _activeDayIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isActive
                          ? context.colors.primary
                          : context.colors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      draft.days[index].name.isEmpty
                          ? 'Day ${index + 1}'
                          : draft.days[index].name,
                      style: TextStyle(
                        color: isActive
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STEP 3 OF 3',
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Add exercises',
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${day.name} · ${exercises.length} exercises',
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                if (exercises.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.fitness_center_rounded,
                          color: context.colors.primary,
                          size: 48,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No exercises yet',
                          style: TextStyle(
                            color: context.colors.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Add exercises to ${day.name}',
                          style: TextStyle(
                            color: context.colors.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...List.generate(exercises.length, (i) {
                    final ex = exercises[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Container(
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
                                    ex.name,
                                    style: TextStyle(
                                      color: context.colors.onSurface,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${ex.muscleGroup} · ${ex.equipment}',
                                    style: TextStyle(
                                      color: context.colors.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                color: context.colors.onSurfaceVariant,
                                size: 20,
                              ),
                              onPressed: () => ref
                                  .read(splitEditorProvider.notifier)
                                  .removeExerciseFromDay(
                                    _activeDayIndex,
                                    ex.id,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: AppSpacing.md),
                GestureDetector(
                  onTap: _addExercises,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: context.colors.primary,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          color: context.colors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Add exercise',
                          style: TextStyle(
                            color: context.colors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
