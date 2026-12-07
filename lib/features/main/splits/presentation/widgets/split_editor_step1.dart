import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/splits/presentation/provider/split_editor_provider.dart';

class SplitEditorStep1 extends ConsumerStatefulWidget {
  const SplitEditorStep1({super.key});

  @override
  ConsumerState<SplitEditorStep1> createState() => _SplitEditorStep1State();
}

class _SplitEditorStep1State extends ConsumerState<SplitEditorStep1> {
  late final TextEditingController _nameController;
  final FocusNode _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final draft = ref.read(splitEditorProvider);

      _nameController.text = draft.name;
      _nameFocus.addListener(() => setState(() {}));
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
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
            'STEP 1 OF 3',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Name your split',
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
            'Give it a memorable name and choose how many days you train.',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xl * 1.5),

          // Split name field
          Text(
            'SPLIT NAME',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _nameController,
            focusNode: _nameFocus,
            onChanged: (val) =>
                ref.read(splitEditorProvider.notifier).setName(val),
            style: TextStyle(
              color: context.colors.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            cursorColor: context.colors.primary,
            decoration: InputDecoration(
              hintText: 'e.g., My Push Pull Legs',
              hintStyle: TextStyle(
                color: context.colors.onSurfaceVariant.withValues(alpha: 0.5),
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
                  color: _nameFocus.hasFocus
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

          const SizedBox(height: AppSpacing.xl),

          // Day count
          Text(
            'HOW MANY DAYS?',
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: List.generate(7, (index) {
              final count = index + 1;
              final isSelected = draft.days.length == count;
              return GestureDetector(
                onTap: () =>
                    ref.read(splitEditorProvider.notifier).setDayCount(count),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.colors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : context.colors.outline,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: isSelected
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
