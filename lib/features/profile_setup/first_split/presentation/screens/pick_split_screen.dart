import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/app_snackbar.dart';
import 'package:reptrack/core/widgets/reptrack_elevated_button.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';

class PickSplitScreen extends ConsumerStatefulWidget {
  const PickSplitScreen({super.key});

  @override
  ConsumerState<PickSplitScreen> createState() => _PickSplitScreenState();
}

class _PickSplitScreenState extends ConsumerState<PickSplitScreen> {
  int _selectedSplitIndex = 0;

  // 👇 Templates now carry real exercise IDs
  final List<Map<String, dynamic>> _splitTemplates = [
    {
      'title': 'Push / Pull / Legs',
      'subtitle': '3 days · Push, Pull, Legs',
      'days': [
        {
          'name': 'Push Day',
          'exerciseIds': [
            'ex_bench_press',
            'ex_incline_db_press',
            'ex_cable_crossover',
            'ex_ohp',
            'ex_lateral_raise',
            'ex_tricep_pushdown',
          ],
        },
        {
          'name': 'Pull Day',
          'exerciseIds': [
            'ex_deadlift',
            'ex_barbell_row',
            'ex_lat_pulldown',
            'ex_face_pull',
            'ex_dumbbell_curl',
            'ex_hammer_curl',
          ],
        },
        {
          'name': 'Legs Day',
          'exerciseIds': [
            'ex_squat',
            'ex_rdl',
            'ex_leg_press',
            'ex_leg_curl',
            'ex_calf_raise_standing',
          ],
        },
      ],
    },
    {
      'title': 'Upper / Lower',
      'subtitle': '4 days',
      'days': [
        {
          'name': 'Upper A',
          'exerciseIds': [
            'ex_bench_press',
            'ex_barbell_row',
            'ex_ohp',
            'ex_lat_pulldown',
            'ex_tricep_pushdown',
          ],
        },
        {
          'name': 'Lower A',
          'exerciseIds': [
            'ex_squat',
            'ex_rdl',
            'ex_calf_raise_standing',
            'ex_leg_curl',
          ],
        },
        {
          'name': 'Upper B',
          'exerciseIds': [
            'ex_incline_db_press',
            'ex_one_arm_db_row',
            'ex_lateral_raise',
            'ex_cable_curl',
            'ex_overhead_tricep_ext',
          ],
        },
        {
          'name': 'Lower B',
          'exerciseIds': [
            'ex_front_squat',
            'ex_leg_press',
            'ex_calf_raise_seated',
            'ex_leg_extension',
          ],
        },
      ],
    },
    {
      'title': 'Full Body',
      'subtitle': '3 days',
      'days': [
        {
          'name': 'Full Body A',
          'exerciseIds': [
            'ex_squat',
            'ex_bench_press',
            'ex_barbell_row',
            'ex_ohp',
            'ex_plank',
          ],
        },
        {
          'name': 'Full Body B',
          'exerciseIds': [
            'ex_deadlift',
            'ex_incline_db_press',
            'ex_lat_pulldown',
            'ex_lateral_raise',
            'ex_hanging_leg_raise',
          ],
        },
        {
          'name': 'Full Body C',
          'exerciseIds': [
            'ex_front_squat',
            'ex_dips_chest',
            'ex_seated_cable_row',
            'ex_face_pull',
            'ex_plank',
          ],
        },
      ],
    },
    {
      'title': 'Bro Split',
      'subtitle': '5 days · one muscle group a day',
      'days': [
        {
          'name': 'Chest',
          'exerciseIds': [
            'ex_bench_press',
            'ex_incline_db_press',
            'ex_cable_crossover',
            'ex_pec_deck',
          ],
        },
        {
          'name': 'Back',
          'exerciseIds': [
            'ex_deadlift',
            'ex_barbell_row',
            'ex_lat_pulldown',
            'ex_seated_cable_row',
          ],
        },
        {
          'name': 'Shoulders',
          'exerciseIds': [
            'ex_ohp',
            'ex_seated_db_press',
            'ex_lateral_raise',
            'ex_rear_delt_fly',
          ],
        },
        {
          'name': 'Arms',
          'exerciseIds': [
            'ex_bicep_curl',
            'ex_hammer_curl',
            'ex_tricep_pushdown',
            'ex_skullcrusher',
          ],
        },
        {
          'name': 'Legs',
          'exerciseIds': [
            'ex_squat',
            'ex_rdl',
            'ex_leg_press',
            'ex_calf_raise_standing',
          ],
        },
      ],
    },
    {
      'title': 'Arnold Split',
      'subtitle': '6 days',
      'days': [
        {
          'name': 'Chest & Back A',
          'exerciseIds': [
            'ex_bench_press',
            'ex_incline_db_press',
            'ex_pullup',
            'ex_barbell_row',
          ],
        },
        {
          'name': 'Shoulders & Arms A',
          'exerciseIds': [
            'ex_ohp',
            'ex_lateral_raise',
            'ex_bicep_curl',
            'ex_skullcrusher',
          ],
        },
        {
          'name': 'Legs A',
          'exerciseIds': ['ex_squat', 'ex_rdl', 'ex_calf_raise_standing'],
        },
        {
          'name': 'Chest & Back B',
          'exerciseIds': [
            'ex_incline_bench',
            'ex_db_fly',
            'ex_lat_pulldown',
            'ex_one_arm_db_row',
          ],
        },
        {
          'name': 'Shoulders & Arms B',
          'exerciseIds': [
            'ex_arnold_press',
            'ex_cable_lateral_raise',
            'ex_hammer_curl',
            'ex_overhead_tricep_ext',
          ],
        },
        {
          'name': 'Legs B',
          'exerciseIds': ['ex_front_squat', 'ex_leg_press', 'ex_leg_curl'],
        },
      ],
    },
    {
      'title': 'PHUL',
      'subtitle': '4 days · power and hypertrophy',
      'days': [
        {
          'name': 'Upper Power',
          'exerciseIds': [
            'ex_bench_press',
            'ex_barbell_row',
            'ex_ohp',
            'ex_pullup',
          ],
        },
        {
          'name': 'Lower Power',
          'exerciseIds': ['ex_squat', 'ex_deadlift', 'ex_calf_raise_standing'],
        },
        {
          'name': 'Upper Hypertrophy',
          'exerciseIds': [
            'ex_incline_db_press',
            'ex_lat_pulldown',
            'ex_lateral_raise',
            'ex_dumbbell_curl',
            'ex_tricep_pushdown',
          ],
        },
        {
          'name': 'Lower Hypertrophy',
          'exerciseIds': [
            'ex_leg_press',
            'ex_leg_curl',
            'ex_leg_extension',
            'ex_calf_raise_seated',
          ],
        },
      ],
    },
    {
      'title': '5x5',
      'subtitle': '3 days · strength',
      'days': [
        {
          'name': 'Workout A',
          'exerciseIds': ['ex_squat', 'ex_bench_press', 'ex_barbell_row'],
        },
        {
          'name': 'Workout B',
          'exerciseIds': ['ex_squat', 'ex_ohp', 'ex_deadlift'],
        },
        {
          'name': 'Workout A',
          'exerciseIds': ['ex_squat', 'ex_bench_press', 'ex_barbell_row'],
        },
      ],
    },
  ];

  Future<void> _handleStartTraining() async {
    final template = _splitTemplates[_selectedSplitIndex];

    try {
      await ref
          .read(splitProvider.notifier)
          .createFromTemplate(
            name: template['title'] as String,
            // 👇 Changed: pass daysData instead of days
            daysData: List<Map<String, dynamic>>.from(template['days'] as List),
            setActive: true,
          );

      if (mounted) {
        context.showSuccess('Welcome to RepTrack! 🎉');
        context.go(AppRoutes.home);
      }
    } catch (e) {
      if (mounted) {
        context.showError('Failed to save split: $e');
        debugPrint(e.toString());
      }
    }
  }

  void _handleBuildMyOwn() async {
    await ref.read(splitProvider.notifier).clearAllSplits();
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: context.colors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: context.colors.onPrimary,
                                  size: 18,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Row(
                              children: List.generate(4, (index) {
                                final isActive = index == 3;
                                final isPast = index == 2;
                                return Container(
                                  width: isActive ? 24 : 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? context.colors.primary
                                        : isPast
                                        ? context.colors.primary.withValues(
                                            alpha: 0.5,
                                          )
                                        : context.colors.onSurfaceVariant,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.xl * 1.5),

                        Text(
                          'STEP 4 OF 4',
                          style: TextStyle(
                            color: context.colors.onSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Pick a split',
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
                          'Start from a template. Edit it anytime.',
                          style: TextStyle(
                            color: context.colors.onSurfaceVariant,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xl),

                        ...List.generate(_splitTemplates.length, (index) {
                          final isSelected = _selectedSplitIndex == index;
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedSplitIndex = index),
                              child: _buildSplitCard(
                                title: _splitTemplates[index]['title']!,
                                subtitle: _splitTemplates[index]['subtitle']!,
                                isSelected: isSelected,
                              ),
                            ),
                          );
                        }),

                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.xl,
                            top: AppSpacing.xs,
                          ),
                          child: GestureDetector(
                            onTap: _handleBuildMyOwn,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.surface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Build my own',
                                    style: TextStyle(
                                      color: context.colors.onSurface,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Icon(
                                    Icons.add_rounded,
                                    color: context.colors.onSurface,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 30),
                        RepTrackElevatedButton(
                          onPressed: _handleStartTraining,
                          name: 'Start training',
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSplitCard({
    required String title,
    required String subtitle,
    required bool isSelected,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? context.colors.primary
              : context.colors.surfaceContainerHighest,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isSelected ? context.colors.primary : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? context.colors.primary
                    : context.colors.surfaceContainerHighest,
                width: 2,
              ),
            ),
            child: isSelected
                ? Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: context.colors.onPrimary,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
