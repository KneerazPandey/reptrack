import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart'
    as user_split;

class SplitManagerCard extends StatelessWidget {
  final user_split.Split split;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onMenuTap;

  const SplitManagerCard({
    super.key,
    required this.split,
    required this.isActive,
    required this.onTap,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final dayCount = split.days.length;
    final exerciseCount = split.days.fold<int>(
      0,
      (sum, d) => sum + d.exerciseIds.length,
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? context.colors.primary
                : context.colors.surfaceContainerHighest,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          split.name,
                          style: TextStyle(
                            color: context.colors.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.colors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Active',
                            style: TextStyle(
                              color: context.colors.onPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // 👇 Always show the menu, no matter the state
                GestureDetector(
                  onTap: onMenuTap,
                  child: Container(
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

            const SizedBox(height: 4),

            // Subtitle
            Text(
              '$dayCount ${dayCount == 1 ? "day" : "days"} · '
              '$exerciseCount ${exerciseCount == 1 ? "exercise" : "exercises"}',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),

            // Day chips (only for active)
            if (isActive && split.days.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: split.days
                    .map((d) => _buildDayChip(context, d.name))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayChip(BuildContext context, String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: context.colors.onSurface,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
