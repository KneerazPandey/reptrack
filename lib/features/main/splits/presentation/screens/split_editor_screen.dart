import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/app_snackbar.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart'
    as split;
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';
import 'package:reptrack/features/main/splits/presentation/screens/day_exercises_screen.dart';

class SplitEditorScreen extends ConsumerStatefulWidget {
  /// Pass existing split to edit, or null to create new.
  final split.Split? existingSplit;

  const SplitEditorScreen({super.key, this.existingSplit});

  @override
  ConsumerState<SplitEditorScreen> createState() => _SplitEditorScreenState();
}

class _SplitEditorScreenState extends ConsumerState<SplitEditorScreen> {
  late TextEditingController _nameController;
  late List<split.SplitDay> _days;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingSplit?.name ?? '',
    );
    _days = List.from(widget.existingSplit?.days ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addDay() {
    setState(() {
      _days.add(
        split.SplitDay(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: 'Day ${_days.length + 1}',
          exerciseIds: [],
        ),
      );
    });
  }

  void _removeDay() {
    if (_days.isEmpty) return;
    setState(() => _days.removeLast());
  }

  Future<void> _openDay(int index) async {
    final updatedDay = await Navigator.push<split.SplitDay>(
      context,
      MaterialPageRoute(
        builder: (_) => DayExercisesScreen(
          splitName: _nameController.text.trim(),
          day: _days[index],
        ),
      ),
    );
    if (updatedDay != null) {
      setState(() => _days[index] = updatedDay);
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      context.showError('Split name must be at least 2 characters');
      return;
    }
    if (_days.isEmpty) {
      context.showError('Add at least one day');
      return;
    }

    setState(() => _isSaving = true);
    try {
      if (widget.existingSplit != null) {
        await ref
            .read(splitProvider.notifier)
            .updateSplit(
              splitId: widget.existingSplit!.id,
              name: name,
              days: _days,
            );
      } else {
        await ref
            .read(splitProvider.notifier)
            .createCustomSplit(
              name: name,
              days: _days,
              setActive: _days.isNotEmpty,
            );
      }
      if (mounted) {
        context.showSuccess(
          widget.existingSplit != null ? 'Split updated ✅' : 'Split created 🎉',
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) context.showError('Failed: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          widget.existingSplit != null ? 'Edit split' : 'New split',
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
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
                // ---------- Split name ----------
                _label('SPLIT NAME'),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _nameController,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: context.colors.primary,
                  decoration: InputDecoration(
                    hintText: 'e.g., Push Pull Legs',
                    hintStyle: TextStyle(
                      color: context.colors.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    filled: true,
                    fillColor: context.colors.surfaceContainerHighest,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 18,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.colors.primary,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.colors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // ---------- Day count stepper ----------
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Number of days',
                            style: TextStyle(
                              color: context.colors.onSurface,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Rotates in order',
                            style: TextStyle(
                              color: context.colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _removeDay,
                      icon: Icon(
                        Icons.remove_circle_outline_rounded,
                        color: context.colors.onSurface,
                        size: 28,
                      ),
                    ),
                    Text(
                      '${_days.length}',
                      style: TextStyle(
                        color: context.colors.onSurface,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      onPressed: _addDay,
                      icon: Icon(
                        Icons.add_circle_rounded,
                        color: context.colors.primary,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // ---------- Days list ----------
                _label('DAYS'),
                const SizedBox(height: AppSpacing.sm),
                ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: _days.length,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex -= 1;
                      final day = _days.removeAt(oldIndex);
                      _days.insert(newIndex, day);
                    });
                  },
                  itemBuilder: (context, index) {
                    final day = _days[index];
                    return Padding(
                      key: ValueKey(day.id),
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _buildDayCard(day, index),
                    );
                  },
                ),

                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Tap a day to rename it. Drag to reorder.',
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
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
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isSaving
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: context.colors.onPrimary,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      'Save split',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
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

  Widget _buildDayCard(split.SplitDay day, int index) {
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
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Icon(
                Icons.drag_indicator_rounded,
                color: context.colors.onSurfaceVariant,
                size: 20,
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _openDay(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day.name.isEmpty ? 'Untitled' : day.name,
                      style: TextStyle(
                        color: context.colors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${day.exerciseIds.length} exercises',
                      style: TextStyle(
                        color: context.colors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Icon(
              Icons.chevron_right_rounded,
              color: context.colors.onSurfaceVariant,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
