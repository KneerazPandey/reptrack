import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/profile_provider.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Get the profile (for the name)
    final profile = ref.watch(profileProvider);

    // 2. Get the active split
    final activeSplit = ref.watch(activeSplitProvider);

    // Formatter for full dates"
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dateString =
        "${weekdays[now.weekday - 1]} ${now.day} ${months[now.month - 1]}";

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.md),

              // ---------- Header ----------
              Text(
                dateString,
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hi, ${profile?.name ?? 'Athlete'}', // 👈 Pulls from Hive!
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // ---------- Conditional Layout ----------
              if (activeSplit == null || !activeSplit.isActive)
                _buildEmptyState(context)
              else
                // We will build this in Phase 2
                Center(
                  child: Text(
                    'Active split: ${activeSplit.name}',
                    style: TextStyle(color: context.colors.onSurface),
                  ),
                ),

              const SizedBox(height: 100), // Bottom nav padding
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // EMPTY STATE UI
  // ==========================================
  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),

        // Circular Icon
        Center(
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color:
                  context.colors.surface, // Dark grey in Dark, White in Light
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.outline, width: 2),
            ),
            child: Icon(
              Icons.fitness_center_rounded,
              color: context.colors.primary, // Neon Lime / Forest Green
              size: 48,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Text
        Text(
          'No active split yet',
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          "Choose a template or build your own.\nThen Today's Workout will show up right\nhere.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 14,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 60),

        // Buttons
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () {
              // Navigate to the Pick Split screen

              context.push(AppRoutes.pickSplit);
            },
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.primary,
              foregroundColor: context.colors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Pick a template',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: () {
              // TODO: Navigate to the Custom Split Builder
              // context.push(AppRoutes.customSplitBuilder);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: context.colors.onSurface,
              side: BorderSide(color: context.colors.outline, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Create custom split',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
