import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/exercises/data/repository/exercise_repository.dart';
import 'package:reptrack/features/main/exercises/domain/models/exercise.dart';
import 'package:reptrack/features/main/plan/presentation/widgets/rename_day_dialog.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart'
    as split;
import 'package:reptrack/features/main/splits/presentation/widgets/exercise_picker_sheet.dart';

class DayExercisesScreen extends ConsumerStatefulWidget {
  final String splitName;
  final split.SplitDay day;

  const DayExercisesScreen({
    super.key,
    required this.splitName,
    required this.day,
  });

  @override
  ConsumerState<DayExercisesScreen> createState() => _DayExercisesScreenState();
}

class _DayExercisesScreenState extends ConsumerState<DayExercisesScreen> {
  late String _dayName;
  late List<String> _exerciseIds;

  @override
  void initState() {
    super.initState();
    _dayName = widget.day.name;
    _exerciseIds = List.from(widget.day.exerciseIds);
  }

  split.SplitDay _currentDay() {
    return split.SplitDay(
      id: widget.day.id,
      name: _dayName,
      exerciseIds: List.from(_exerciseIds),
    );
  }

  Future<void> _renameDay() async {
    final newName = await showRenameDayDialog(context, currentName: _dayName);

    if (newName != null && newName.isNotEmpty) {
      setState(() => _dayName = newName);
    }
  }

  Future<void> _addExercises() async {
    final selected = await showExercisePicker(context);
    if (selected == null || selected.isEmpty) return;
    setState(() {
      _exerciseIds = {..._exerciseIds, ...selected.map((e) => e.id)}.toList();
    });
  }

  void _removeExercise(String id) {
    setState(() => _exerciseIds.remove(id));
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final id = _exerciseIds.removeAt(oldIndex);
      _exerciseIds.insert(newIndex, id);
    });
  }

  void _handleBack() {
    // Return the updated day to the parent (editor)
    Navigator.pop(context, _currentDay());
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(exerciseRepositoryProvider);
    final exercises = _exerciseIds
        .map((id) => repo.getById(id))
        .whereType<Exercise>()
        .toList();

    return PopScope(
      onPopInvoked: (didPop) {
        // Handled by leading back button; PopScope just guards
      },
      child: Scaffold(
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
            onPressed: () {
              Navigator.pop(context, _currentDay());
            },
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.splitName.toUpperCase(),
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                _dayName,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- Day name row ----------
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _dayName,
                            style: TextStyle(
                              color: context.colors.onSurface,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _renameDay,
                          child: Icon(
                            Icons.edit_outlined,
                            color: context.colors.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ---------- Exercise count ----------
                  Text(
                    '${exercises.length} ${exercises.length == 1 ? "EXERCISE" : "EXERCISES"}',
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // ---------- Exercise list ----------
                  if (exercises.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.fitness_center_rounded,
                            color: context.colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'No exercises yet. Add some below.',
                              style: TextStyle(
                                color: context.colors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      itemCount: exercises.length,
                      onReorder: _reorder,
                      itemBuilder: (context, index) {
                        final ex = exercises[index];
                        return Padding(
                          key: ValueKey(ex.id),
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: _buildExerciseRow(ex, index),
                        );
                      },
                    ),

                  const SizedBox(height: AppSpacing.lg),

                  // ---------- Add exercise ----------
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: _addExercises,
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text(
                        'Add exercise from library',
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseRow(Exercise ex, int index) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(
                Icons.drag_indicator_rounded,
                color: context.colors.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ex.name,
                    style: TextStyle(
                      color: context.colors.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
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
          GestureDetector(
            onTap: () => _removeExercise(ex.id),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                color: context.colors.onSurface,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
