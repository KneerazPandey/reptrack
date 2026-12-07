import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/app_snackbar.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';
import 'package:reptrack/features/main/splits/presentation/provider/split_editor_provider.dart';
import 'package:reptrack/features/main/splits/presentation/widgets/split_editor_step1.dart';
import 'package:reptrack/features/main/splits/presentation/widgets/split_editor_step2.dart';
import 'package:reptrack/features/main/splits/presentation/widgets/split_editor_step3.dart';

class SplitEditorScreen extends ConsumerStatefulWidget {
  /// If provided, pre-fills the editor (template mode).
  /// If null, opens blank (custom mode).
  final Map<String, dynamic>? templateData;

  const SplitEditorScreen({super.key, this.templateData});

  @override
  ConsumerState<SplitEditorScreen> createState() => _SplitEditorScreenState();
}

class _SplitEditorScreenState extends ConsumerState<SplitEditorScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  bool _isSaving = false;

  bool get _isCurrentStepValid {
    final draft = ref.read(splitEditorProvider);
    switch (_currentStep) {
      case 0:
        return draft.name.trim().length >= 2 && draft.days.isNotEmpty;
      case 1:
        return draft.days.every((d) => d.name.trim().isNotEmpty);
      case 2:
        return draft.days.every((d) => d.exerciseIds.isNotEmpty);
      default:
        return false;
    }
  }

  String? get _validationMessage {
    final draft = ref.read(splitEditorProvider);
    switch (_currentStep) {
      case 0:
        if (draft.name.trim().length < 2) {
          return 'Give your split a name (at least 2 characters)';
        }
        if (draft.days.isEmpty) {
          return 'Pick how many days you train';
        }
        return null;
      case 1:
        if (draft.days.any((d) => d.name.trim().isEmpty)) {
          return 'Name every day before continuing';
        }
        return null;
      case 2:
        if (draft.days.any((d) => d.exerciseIds.isEmpty)) {
          return 'Add at least one exercise to each day';
        }
        return null;
      default:
        return null;
    }
  }

  @override
  void initState() {
    super.initState();
    // Initialize the draft AFTER the first frame so provider is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(splitEditorProvider.notifier);
      if (widget.templateData != null) {
        notifier.initializeFromTemplate(
          name: widget.templateData!['title'] as String? ?? '',
          daysData: List<Map<String, dynamic>>.from(
            widget.templateData!['days'] as List,
          ),
        );
      } else {
        notifier.initializeBlank();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    setState(() => _currentStep = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _nextStep() {
    if (_currentStep < 2) _goToStep(_currentStep + 1);
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _goToStep(_currentStep - 1);
    } else {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.home);
      }
    }
  }

  Future<void> _save() async {
    final draft = ref.read(splitEditorProvider);
    if (!draft.isValid) {
      context.showError('Please fill in all fields');
      return;
    }

    setState(() => _isSaving = true);
    try {
      // Convert draft → SplitDay model
      final days = draft.days
          .map(
            (d) => SplitDay(id: d.id, name: d.name, exerciseIds: d.exerciseIds),
          )
          .toList();

      await ref
          .read(splitProvider.notifier)
          .createCustomSplit(name: draft.name, days: days, setActive: true);

      // Reset draft
      ref.read(splitEditorProvider.notifier).reset();

      if (mounted) {
        context.showSuccess('Split created! 🎉');
        context.go(AppRoutes.home);
      }
    } catch (e) {
      if (mounted) {
        context.showError('Failed to save: $e');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Top bar with progress
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                child: _buildTopBar(),
              ),

              // Step content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    SplitEditorStep1(),
                    SplitEditorStep2(),
                    SplitEditorStep3(),
                  ],
                ),
              ),

              // Bottom nav
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        GestureDetector(
          onTap: _previousStep,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: context.colors.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: context.colors.onSurface,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Row(
            children: List.generate(3, (index) {
              final isActive = index == _currentStep;
              final isPast = index < _currentStep;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? context.colors.primary
                        : isPast
                        ? context.colors.primary.withValues(alpha: 0.5)
                        : context.colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    // 👇 Watch the draft so the button rebuilds when validation state changes
    ref.watch(splitEditorProvider);

    final isLastStep = _currentStep == 2;
    final isValid = _isCurrentStepValid;
    final message = _validationMessage;

    return Container(
      color: context.theme.scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message != null) ...[
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                // 👇 Disabled when invalid or saving
                onPressed: (_isSaving || !isValid)
                    ? null
                    : (isLastStep ? _save : _nextStep),
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.primary,
                  foregroundColor: context.colors.onPrimary,
                  disabledBackgroundColor:
                      context.colors.surfaceContainerHighest,
                  disabledForegroundColor: context.colors.onSurfaceVariant,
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
                    : Text(
                        isLastStep ? 'Save split' : 'Continue',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
