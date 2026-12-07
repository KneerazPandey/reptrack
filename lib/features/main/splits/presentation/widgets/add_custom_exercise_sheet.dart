import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/app_snackbar.dart';
import 'package:reptrack/features/main/exercises/data/repository/exercise_repository.dart';
import 'package:reptrack/features/main/exercises/domain/models/exercise.dart';
import 'package:uuid/uuid.dart';

Future<Exercise?> showAddCustomExercise(BuildContext context) {
  return showModalBottomSheet<Exercise>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddCustomExerciseSheet(),
  );
}

class _AddCustomExerciseSheet extends ConsumerStatefulWidget {
  const _AddCustomExerciseSheet();

  @override
  ConsumerState<_AddCustomExerciseSheet> createState() =>
      _AddCustomExerciseSheetState();
}

class _AddCustomExerciseSheetState
    extends ConsumerState<_AddCustomExerciseSheet> {
  final _nameController = TextEditingController();
  String _muscle = 'Chest';
  String _equipment = 'Barbell';
  bool _saving = false;

  static const List<String> _muscles = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
    'Cardio',
    'Other',
  ];
  static const List<String> _equipmentTypes = [
    'Barbell',
    'Dumbbell',
    'Cable',
    'Machine',
    'Bodyweight',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      context.showError('Please enter an exercise name');
      return;
    }

    setState(() => _saving = true);
    try {
      final exercise = Exercise(
        id: 'ex_custom_${const Uuid().v4()}',
        name: name,
        muscleGroup: _muscle,
        equipment: _equipment,
        isCustom: true,
      );

      await ref.read(exerciseRepositoryProvider).addCustom(exercise);
      // Refresh the exercises provider
      ref.invalidate(allExercisesProvider);

      if (mounted) Navigator.pop(context, exercise);
    } catch (e) {
      if (mounted) {
        context.showError('Failed to save: $e');
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: context.theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Create exercise',
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Name
            Text(
              'NAME',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _nameController,
              style: TextStyle(color: context.colors.onSurface),
              cursorColor: context.colors.primary,
              decoration: InputDecoration(
                hintText: 'e.g., Incline Smith Press',
                hintStyle: TextStyle(color: context.colors.onSurfaceVariant),
                filled: true,
                fillColor: context.colors.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Muscle group
            Text(
              'MUSCLE GROUP',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: _muscles.map((m) {
                final isSelected = _muscle == m;
                return GestureDetector(
                  onTap: () => setState(() => _muscle = m),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.colors.primary
                          : context.colors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      m,
                      style: TextStyle(
                        color: isSelected
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Equipment
            Text(
              'EQUIPMENT',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: _equipmentTypes.map((eq) {
                final isSelected = _equipment == eq;
                return GestureDetector(
                  onTap: () => setState(() => _equipment = eq),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.colors.primary
                          : context.colors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      eq,
                      style: TextStyle(
                        color: isSelected
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.primary,
                  foregroundColor: context.colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _saving
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: context.colors.onPrimary,
                        ),
                      )
                    : const Text(
                        'Create exercise',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
