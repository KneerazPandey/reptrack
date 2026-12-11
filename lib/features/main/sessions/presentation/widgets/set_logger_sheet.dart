import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/profile_provider.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/active_session_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/rest_timer_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/widgets/delete_set_dialog.dart';
import 'package:reptrack/features/main/sessions/presentation/widgets/edit_weight_dialog.dart';
import 'package:uuid/uuid.dart';

class SetLoggerSheet extends ConsumerStatefulWidget {
  final String exerciseId;
  final String exerciseName;
  final String muscleGroup;
  final int setNumber;

  /// Non-null → Edit mode (prefilled + shows Delete button)
  final WorkoutSet? existingSet;

  /// Non-null → Prefill weight/reps from the previous set
  final WorkoutSet? previousSet;

  /// True → Force type to Drop and prefill weight from previous
  final bool isDropSet;

  const SetLoggerSheet({
    super.key,
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.setNumber,
    this.existingSet,
    this.previousSet,
    this.isDropSet = false,
  });

  @override
  ConsumerState<SetLoggerSheet> createState() => _SetLoggerSheetState();
}

class _SetLoggerSheetState extends ConsumerState<SetLoggerSheet> {
  late double _weight;
  late int _fullReps;
  late int _partialReps;
  late SetType _type;
  late final double _maxDropWeight;

  @override
  void initState() {
    super.initState();
    if (widget.isDropSet) {
      _type = SetType.drop;
      // Drop weight by 20% from previous, minimum 5kg
      final prevWeight = widget.previousSet?.weight ?? 20.0;
      _maxDropWeight = prevWeight;
      _weight = (prevWeight * 0.8).clamp(5.0, 999.0);
      _fullReps = widget.previousSet?.fullReps ?? 8;
      _partialReps = 0;
    } else {
      final source = widget.existingSet ?? widget.previousSet;
      _weight = source?.weight ?? 20.0;
      _fullReps = source?.fullReps ?? 10;
      _partialReps = source?.partialReps ?? 0;
      _type = widget.existingSet?.type ?? SetType.normal;
    }
  }

  void _adjustWeight(double delta) {
    HapticFeedback.lightImpact();

    final newWeight = _weight + delta;
    // If it's a drop set, don't allow weight to go above the previous set's weight
    if (widget.isDropSet && newWeight > _maxDropWeight) {
      return; // Do nothing if they try to increase past the max
    }

    setState(() {
      _weight = (_weight + delta).clamp(0, 999);
      _weight = (_weight * 2).round() / 2;
    });
  }

  void _adjustFullReps(int delta) {
    HapticFeedback.mediumImpact();
    setState(() => _fullReps = (_fullReps + delta).clamp(0, 100));
  }

  void _adjustPartialReps(int delta) {
    HapticFeedback.lightImpact();
    setState(() => _partialReps = (_partialReps + delta).clamp(0, 50));
  }

  Future<void> _editWeightByTyping() async {
    final newWeight = await showEditWeightDialog(
      context,
      currentWeight: _weight,
    );

    if (newWeight != null) {
      // If drop set, prevent them from typing a weight higher than the original
      if (widget.isDropSet && newWeight > _maxDropWeight) {
        if (mounted) {
          // Show an error snackbar or just clamp it
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Drop sets cannot exceed $_maxDropWeight kg'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      HapticFeedback.lightImpact();
      setState(() => _weight = newWeight);
    }
  }

  Future<void> _submit() async {
    final newSet = WorkoutSet(
      id: widget.existingSet?.id ?? const Uuid().v4(),
      weight: _weight,
      fullReps: _fullReps,
      partialReps: _partialReps,
      type: _type,
      loggedAt: DateTime.now().toUtc(),
    );

    if (widget.existingSet != null) {
      await ref
          .read(activeSessionProvider.notifier)
          .updateSet(widget.exerciseId, newSet);
    } else {
      await ref
          .read(activeSessionProvider.notifier)
          .logSet(widget.exerciseId, newSet);
    }

    // Auto-start rest timer after logging a NEW set
    final profile = ref.read(profileProvider);
    final restSeconds = profile?.defaultRestTime ?? 90;
    ref.read(restTimerProvider.notifier).start(seconds: restSeconds);

    if (mounted) Navigator.pop(context);
  }

  Future<void> _deleteSet() async {
    final confirmed = await showDeleteSetDialog(
      context,
      setNumber: widget.setNumber,
    );

    if (confirmed != true) return;

    await ref
        .read(activeSessionProvider.notifier)
        .deleteSet(widget.exerciseId, widget.existingSet!.id);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.existingSet != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle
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

                  // Header
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEditMode
                                  ? '${widget.exerciseName} · Edit Set ${widget.setNumber}'
                                  : widget.isDropSet
                                  ? '${widget.exerciseName} · Drop Set'
                                  : '${widget.exerciseName} · Set ${widget.setNumber}',
                              style: TextStyle(
                                color: context.colors.onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.muscleGroup,
                              style: TextStyle(
                                color: context.colors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // WEIGHT
                  _buildLabel('WEIGHT'),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCircleButton(
                          icon: Icons.remove_rounded,
                          onTap: () => _adjustWeight(-2.5),
                          onLongPress: () => _adjustWeight(-10),
                        ),
                        GestureDetector(
                          onTap: _editWeightByTyping,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _weight
                                      .toStringAsFixed(2)
                                      .replaceFirst(RegExp(r'\.?0+$'), ''),
                                  style: TextStyle(
                                    color: widget.isDropSet
                                        ? context.colors.primary
                                        : context.colors.onSurface,
                                    fontSize: 40,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.touch_app_outlined,
                                      color: context.colors.onSurfaceVariant
                                          .withValues(alpha: 0.6),
                                      size: 11,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      'tap to type',
                                      style: TextStyle(
                                        color: context.colors.onSurfaceVariant
                                            .withValues(alpha: 0.6),
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (widget.isDropSet)
                          // For drop sets, show a disabled (+) button OR hide it entirely.
                          // Here, we show it disabled so the UI doesn't jump around.
                          _buildCircleButton(
                            icon: Icons.add_rounded,
                            onTap: () {}, // Do nothing
                            isPrimary: false,
                            isDisabled: true, // We need to add this parameter
                          )
                        else
                          _buildCircleButton(
                            icon: Icons.add_rounded,
                            onTap: () => _adjustWeight(2.5),
                            onLongPress: () => _adjustWeight(10),
                            isPrimary: true,
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // REPS
                  Row(
                    children: [
                      Expanded(
                        child: _buildRepCounter(
                          label: 'FULL REPS',
                          value: _fullReps,
                          onMinus: () => _adjustFullReps(-1),
                          onPlus: () => _adjustFullReps(1),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _buildRepCounter(
                          label: 'PARTIAL',
                          value: _partialReps,
                          onMinus: () => _adjustPartialReps(-1),
                          onPlus: () => _adjustPartialReps(1),
                          isPrimary: false,
                        ),
                      ),
                    ],
                  ),

                  // SET TYPE — hide if drop set is forced
                  if (!widget.isDropSet) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _buildLabel('SET TYPE'),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: SetType.values.map((type) {
                        final isSelected = _type == type;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _type = type);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? context.colors.primary
                                  : context.colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _setTypeLabel(type),
                              style: TextStyle(
                                color: isSelected
                                    ? context.colors.onPrimary
                                    : context.colors.onSurface,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.xl),

                  // Primary action
                  SizedBox(
                    height: 56,
                    child: FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: context.colors.primary,
                        foregroundColor: context.colors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            isEditMode ? 'Update set' : 'Log set',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Delete button (edit mode only)
                  if (isEditMode) ...[
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 48,
                      child: TextButton.icon(
                        onPressed: _deleteSet,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Colors.red,
                        ),
                        label: const Text(
                          'Delete set',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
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

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    bool isPrimary = false,
    bool isDisabled = false,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      onLongPress: isDisabled ? null : onLongPress,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: isDisabled
              ? context.colors.surfaceContainerHighest.withValues(alpha: 0.5)
              : isPrimary
              ? context.colors.primary
              : context.colors.surface,
          shape: BoxShape.circle,
          border: (isDisabled || !isPrimary)
              ? Border.all(color: context.colors.outline, width: 1.5)
              : null,
        ),
        child: Icon(
          icon,
          color: isDisabled
              ? context.colors.onSurfaceVariant.withValues(alpha: 0.3)
              : isPrimary
              ? context.colors.onPrimary
              : context.colors.onSurface,
          size: 26,
        ),
      ),
    );
  }

  Widget _buildRepCounter({
    required String label,
    required int value,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
    bool isPrimary = true,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$value',
            style: TextStyle(
              color: isPrimary
                  ? context.colors.primary
                  : context.colors.onSurface,
              fontSize: 48,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.5,
              height: 1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildMiniCircleButton(
                icon: Icons.remove_rounded,
                onTap: onMinus,
              ),
              _buildMiniCircleButton(
                icon: Icons.add_rounded,
                onTap: onPlus,
                isPrimary: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isPrimary ? context.colors.primary : context.colors.surface,
          shape: BoxShape.circle,
          border: isPrimary
              ? null
              : Border.all(color: context.colors.outline, width: 1.5),
        ),
        child: Icon(
          icon,
          color: isPrimary
              ? context.colors.onPrimary
              : context.colors.onSurface,
          size: 20,
        ),
      ),
    );
  }

  String _setTypeLabel(SetType type) {
    switch (type) {
      case SetType.normal:
        return 'Normal';
      case SetType.warmup:
        return 'Warm-up';
      case SetType.drop:
        return 'Drop';
      case SetType.failure:
        return 'Failure';
    }
  }
}
