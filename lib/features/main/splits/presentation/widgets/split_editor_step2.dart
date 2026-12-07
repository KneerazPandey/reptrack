import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/splits/presentation/provider/split_editor_provider.dart';

class SplitEditorStep2 extends ConsumerStatefulWidget {
  const SplitEditorStep2({super.key});

  @override
  ConsumerState<SplitEditorStep2> createState() => _SplitEditorStep2State();
}

class _SplitEditorStep2State extends ConsumerState<SplitEditorStep2> {
  final Map<int, TextEditingController> _controllers = {};

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(int index, String initial) {
    if (!_controllers.containsKey(index)) {
      _controllers[index] = TextEditingController(text: initial);
    } else if (_controllers[index]!.text != initial &&
        !_controllers[index]!.text.contains(initial)) {
      // Keep in sync when coming back to the step
      _controllers[index]!.text = initial;
    }
    return _controllers[index]!;
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(splitEditorProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STEP 2 OF 3',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Name your days',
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
            '${draft.days.length} days selected. Give each a name.',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          ...List.generate(draft.days.length, (index) {
            final day = draft.days[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DAY ${index + 1}',
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: _controllerFor(index, day.name),
                    onChanged: (val) => ref
                        .read(splitEditorProvider.notifier)
                        .setDayName(index, val),
                    style: TextStyle(
                      color: context.colors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    cursorColor: context.colors.primary,
                    decoration: InputDecoration(
                      hintText: 'e.g., Push Day',
                      hintStyle: TextStyle(
                        color: context.colors.onSurfaceVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      filled: true,
                      fillColor: context.colors.surfaceContainerHighest,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: day.name.trim().isNotEmpty
                              ? context.colors.primary
                              : Colors.transparent,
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
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
