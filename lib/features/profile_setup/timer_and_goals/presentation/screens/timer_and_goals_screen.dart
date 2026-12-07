import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/widgets.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/profile_provider.dart';

class TimerAndGoalsScreen extends ConsumerStatefulWidget {
  const TimerAndGoalsScreen({super.key});

  @override
  ConsumerState<TimerAndGoalsScreen> createState() =>
      TimerAndGoalsScreenState();
}

class TimerAndGoalsScreenState extends ConsumerState<TimerAndGoalsScreen> {
  // Default Rest Timer State
  int _selectedRestIndex = 1; // Default to 90s
  final List<int> _restOptions = [60, 90, 120, 180];
  bool _isCustomSelected = false; // by default custom is not selected

  // Weekly Goal State
  int _selectedDays = 5; // Default to 5 days

  final TextEditingController _customRestController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _customRestController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    // Resolve final rest seconds
    final int restSeconds;
    if (_isCustomSelected) {
      final parsed = int.tryParse(_customRestController.text.trim());
      if (parsed == null || parsed < 10 || parsed > 600) {
        context.showError('Rest time must be between 10 and 600 seconds');
        return;
      }
      restSeconds = parsed;
    } else {
      restSeconds = _restOptions[_selectedRestIndex];
    }

    try {
      await ref
          .read(profileProvider.notifier)
          .updateTrainingRhythm(
            defaultRestTime: restSeconds,
            weeklyGoal: _selectedDays,
          );

      if (mounted) {
        context.showSuccess('Training rhythm saved!');
        context.push(AppRoutes.pickSplit); // Next step
      }
    } catch (e) {
      if (mounted) {
        context.showError('Failed to save: $e');
      }
    } finally {}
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

                            // Step Indicator (2 of 4)
                            Row(
                              children: List.generate(4, (index) {
                                final isActive = index == 2; // 2nd dot
                                final isPast = index == 1;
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

                        // ---------- Text Content ----------
                        Text(
                          'STEP 3 OF 4',
                          style: TextStyle(
                            color: context.colors.onSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Your training rhythm',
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
                          'Sets the default rest between sets and your weekly target.',
                          style: TextStyle(
                            color: context.colors.onSurfaceVariant,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xl * 1.5),

                        // ---------- Card 1: Default Rest Timer ----------
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.timer_outlined,
                                        color: context.colors.primary,
                                        size: 20,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Text(
                                        'Default rest timer',
                                        style: TextStyle(
                                          color: context.colors.onSurface,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    _isCustomSelected
                                        ? '${_customRestController.text.isEmpty ? '--' : _customRestController.text}s'
                                        : '${_restOptions[_selectedRestIndex]}s',
                                    style: TextStyle(
                                      color: context.colors.onSurface,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: AppSpacing.md),

                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  _buildRestChip('60s', 0),
                                  _buildRestChip('90s', 1),
                                  _buildRestChip('2 min', 2),
                                  _buildRestChip('3 min', 3),
                                  _buildCustomChip('Custom'),
                                ],
                              ),

                              if (_isCustomSelected) ...[
                                const SizedBox(height: AppSpacing.md),
                                TextField(
                                  controller: _customRestController,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                  style: TextStyle(
                                    color: context.colors.onSurface,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  cursorColor: context.colors.primary,
                                  decoration: InputDecoration(
                                    hintText: 'Enter seconds (10-600)',
                                    hintStyle: TextStyle(
                                      color: context.colors.onSurfaceVariant
                                          .withValues(alpha: 0.5),
                                    ),
                                    filled: true,
                                    fillColor:
                                        context.colors.surfaceContainerHighest,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                      vertical: 14,
                                    ),
                                    suffixIcon: Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: Center(
                                        widthFactor: 1.0,
                                        child: Text(
                                          'sec',
                                          style: TextStyle(
                                            color:
                                                context.colors.onSurfaceVariant,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: context.colors.primary
                                            .withValues(alpha: 0.5),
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
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // ---------- Card 2: Weekly Goal ----------
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        color: context.colors.primary,
                                        size: 20,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Text(
                                        'Weekly goal',
                                        style: TextStyle(
                                          color: context.colors.onSurface,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '$_selectedDays ${_selectedDays == 1 ? 'day' : 'days'}',
                                    style: TextStyle(
                                      color: context.colors.onSurface,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(7, (index) {
                                  final day = index + 1;
                                  final isSelected = _selectedDays == day;
                                  return GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedDays = day),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      width: 38, // Fixed width to ensure circles stay round
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? context.colors.primary
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? Colors.transparent
                                              : context.colors.onSurfaceVariant,
                                          width: 1.5,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        day.toString(),
                                        style: TextStyle(
                                          color: isSelected
                                              ? context.colors.onPrimary
                                              : context.colors.onSurface,
                                          fontSize: 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),

                        Spacer(),

                        RepTrackElevatedButton(
                          onPressed: _handleContinue,
                          name: 'Continue',
                        ),
                        const SizedBox(height: 20),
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

  Widget _buildRestChip(String label, int index) {
    final isSelected = _selectedRestIndex == index;
    return GestureDetector(
      onTap: () => setState(() {
        _isCustomSelected = false;
        _selectedRestIndex = index;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected && !_isCustomSelected
              ? context.colors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected && !_isCustomSelected
                ? Colors.transparent
                : context.colors.onSurfaceVariant,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected && !_isCustomSelected
                ? context.colors.onPrimary
                : context.colors.onSurface,
            fontSize: 14,
            fontWeight: isSelected && !_isCustomSelected
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomChip(String label) {
    return GestureDetector(
      onTap: () => setState(() {
        _isCustomSelected = true;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _isCustomSelected
              ? context.colors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isCustomSelected
                ? Colors.transparent
                : context.colors.onSurfaceVariant,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: _isCustomSelected
                ? context.colors.onPrimary
                : context.colors.onSurface,
            fontSize: 14,
            fontWeight: _isCustomSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
