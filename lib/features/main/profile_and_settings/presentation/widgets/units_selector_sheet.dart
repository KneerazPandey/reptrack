import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/app_snackbar.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/profile_provider.dart';

Future<void> showUnitsSelector(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => const _UnitsSelectorSheet(),
  );
}

class _UnitsSelectorSheet extends ConsumerWidget {
  const _UnitsSelectorSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUnit = ref.watch(profileProvider)?.weightUnit ?? 'kg';

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colors.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Text(
                  'Weight unit',
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Text(
                  'All your data stays the same — only the display changes.',
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Options
              _buildOption(
                context,
                ref,
                label: 'Kilograms (kg)',
                value: 'kg',
                isSelected: currentUnit == 'kg',
              ),
              _buildOption(
                context,
                ref,
                label: 'Pounds (lbs)',
                value: 'lbs',
                isSelected: currentUnit == 'lbs',
              ),

              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required String value,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () async {
        final profile = ref.read(profileProvider);
        if (profile == null) return;

        // Update the unit — this triggers a rebuild everywhere
        await ref
            .read(profileProvider.notifier)
            .updateUnitsAndBodyweight(
              weightUnit: value,
              bodyweight: profile.bodyweight,
            );

        if (context.mounted) {
          Navigator.pop(context);
          context.showSuccess('Switched to $value');
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: context.colors.primary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
