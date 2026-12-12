import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/provider/theme_notifier.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/services/bootstrap_service.dart';
import 'package:reptrack/core/theme/app_colors.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/exercises/data/repository/exercise_repository.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/profile_provider.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/active_session_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/next_workout_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_summary_provider.dart';
import 'package:reptrack/features/main/stats/presentation/providers/stats_provider.dart';

class ResetDataDialog extends StatefulWidget {
  const ResetDataDialog({super.key});

  @override
  State<ResetDataDialog> createState() => _ResetDataDialogState();
}

class _ResetDataDialogState extends State<ResetDataDialog> {
  final TextEditingController _confirmController = TextEditingController();
  bool _isConfirmed = false;

  // The exact word the user must type
  static const String _confirmWord = 'RESET';

  @override
  void initState() {
    super.initState();
    _confirmController.addListener(() {
      final isMatch =
          _confirmController.text.trim().toUpperCase() == _confirmWord;
      if (isMatch != _isConfirmed) {
        setState(() => _isConfirmed = isMatch);
      }
    });
  }

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Dialog build(BuildContext context) {
    return Dialog(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- Warning Icon ----------
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(
                  alpha: 0.15,
                ), // Faint red background
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger,
                size: 24,
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ---------- Title ----------
            Text(
              'Reset all data?',
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // ---------- Description ----------
            Text(
              'This permanently deletes all splits, sessions, sets and bodyweight entries on this device. Export a backup first if you might need it.',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 14,
                height: 1.5,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // ---------- Input Label ----------
            Text(
              'TYPE RESET TO CONFIRM',
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // ---------- Input Field ----------
            TextField(
              controller: _confirmController,
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              cursorColor: context.colors.error,
              decoration: InputDecoration(
                hintText: _confirmWord, // Using the exact word as a placeholder
                hintStyle: TextStyle(
                  color: context.colors.error.withValues(alpha: .6),
                ),
                filled: true,
                fillColor: context.colors.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 16,
                ),
                // Red border styling
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: _isConfirmed
                        ? AppColors.danger
                        : const Color(0xFF444444),
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.danger,
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ---------- Delete Button ----------
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                // Only active if the correct word is typed
                onPressed: _isConfirmed
                    ? () async {
                        try {
                          // 1. Wipe Hive and re-init
                          await BootstrapService.instance.reset();

                          if (mounted) {
                            // 2. Invalidate ALL Hive-backed providers
                            final container = ProviderScope.containerOf(
                              context,
                            );

                            // Profile
                            container.invalidate(profileRepositoryProvider);
                            container.invalidate(profileProvider);

                            // Splits
                            container.invalidate(splitRepositoryProvider);
                            container.invalidate(splitProvider);
                            container.invalidate(activeSplitProvider);

                            // Exercises
                            container.invalidate(exerciseRepositoryProvider);
                            container.invalidate(
                              allExercisesProvider,
                            ); // or exerciseProvider

                            // Sessions
                            container.invalidate(sessionRepositoryProvider);
                            container.invalidate(sessionProvider);
                            container.invalidate(nextWorkoutProvider);
                            container.invalidate(activeSessionProvider);
                            container.invalidate(hasActiveSessionProvider);

                            // Stats
                            container.invalidate(overallStatsProvider);
                            container.invalidate(
                              sessionSummaryProvider,
                            ); // if it holds state

                            // Settings/Theme (already handled by reset, but be thorough)
                            container.invalidate(themeProvider);

                            // Reset transient state
                            container.read(selectedDayProvider.notifier).state =
                                null;
                            container.read(statsRangeProvider.notifier).state =
                                StatsTimeRange.week;
                          }

                          if (mounted) Navigator.pop(context);
                          if (mounted) context.go(AppRoutes.welcome);
                        } catch (e) {
                          debugPrint('[Reset] Failed: $e');
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to reset: $e')),
                            );
                          }
                        }
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.error,
                  foregroundColor: context.colors.onSurface,
                  disabledBackgroundColor: AppColors.danger.withValues(
                    alpha: 0.4,
                  ),
                  disabledForegroundColor: context.colors.onSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Delete everything',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // ---------- Cancel Button ----------
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.darkTextPrimary,
                  side: const BorderSide(color: Color(0xFF444444), width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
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
