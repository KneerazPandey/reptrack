import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/history/presentation/providers/history_view_provider.dart';
import 'package:reptrack/features/main/history/presentation/widgets/history_calendar_view.dart';
import 'package:reptrack/features/main/history/presentation/widgets/history_list_view.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewType = ref.watch(historyViewProvider);

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(
                'History',
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),

            // Segmented Toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _buildToggleTab(
                      context,
                      ref,
                      'List',
                      HistoryViewType.list,
                      viewType,
                    ),
                    _buildToggleTab(
                      context,
                      ref,
                      'Calendar',
                      HistoryViewType.calendar,
                      viewType,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // View Content
            Expanded(
              child: viewType == HistoryViewType.list
                  ? const HistoryListView()
                  : const HistoryCalendarView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleTab(
    BuildContext context,
    WidgetRef ref,
    String label,
    HistoryViewType type,
    HistoryViewType current,
  ) {
    final isSelected = type == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(historyViewProvider.notifier).state = type,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? context.colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? context.colors.onPrimary
                  : context.colors.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
