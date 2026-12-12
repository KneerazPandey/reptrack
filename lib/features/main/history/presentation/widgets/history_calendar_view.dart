import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/utils/unit_formatter.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';

class HistoryCalendarView extends ConsumerStatefulWidget {
  const HistoryCalendarView({super.key});

  @override
  ConsumerState<HistoryCalendarView> createState() =>
      _HistoryCalendarViewState();
}

class _HistoryCalendarViewState extends ConsumerState<HistoryCalendarView> {
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(sessionProvider);

    // Map dates to sessions for quick lookup
    final Map<DateTime, List<dynamic>> sessionsByDate = {};
    for (final s in sessions) {
      if (s.endedAt == null) continue;
      final localEnd = s.endedAt!.toLocal();
      final dateKey = DateTime(localEnd.year, localEnd.month, localEnd.day);
      sessionsByDate.putIfAbsent(dateKey, () => []).add(s);
    }

    // Filter sessions for the selected date
    final selectedDateKey = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final selectedSessions = sessionsByDate[selectedDateKey] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () => setState(() {
                  _focusedMonth = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month - 1,
                  );
                }),
              ),
              Text(
                DateFormat('MMMM yyyy').format(_focusedMonth),
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => setState(() {
                  _focusedMonth = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month + 1,
                  );
                }),
              ),
            ],
          ),
        ),

        // Weekday Headers
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map(
                  (d) => Text(
                    d,
                    style: TextStyle(
                      color: context.colors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .toList(),
          ),
        ),

        // Calendar Grid
        _buildCalendarGrid(context, sessionsByDate),

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildLegendDot(context, label: 'Trained', filled: true),
              const SizedBox(width: AppSpacing.lg),
              _buildLegendDot(context, label: 'Rest', filled: false),
            ],
          ),
        ),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Divider(height: 30, color: context.colors.primary),
        ),

        // Selected Date Details
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEE d MMM').format(_selectedDate).toUpperCase(),
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (selectedSessions.isEmpty)
                Text(
                  'Rest day. No sessions logged.',
                  style: TextStyle(color: context.colors.onSurfaceVariant),
                )
              else
                ...selectedSessions.map(
                  (s) => _buildCalendarSessionCard(context, s),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarGrid(
    BuildContext context,
    Map<DateTime, List<dynamic>> sessionsByDate,
  ) {
    // Determine grid boundaries
    final firstDayOfMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      1,
    );
    final daysInMonth = DateUtils.getDaysInMonth(
      _focusedMonth.year,
      _focusedMonth.month,
    );
    // Weekday of the 1st (Mon=1, Sun=7) -> Adjust to 0-indexed grid (Mon=0)
    final firstWeekday = firstDayOfMonth.weekday - 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: firstWeekday + daysInMonth,
        itemBuilder: (context, index) {
          if (index < firstWeekday)
            return const SizedBox.shrink(); // Empty days

          final dayNumber = index - firstWeekday + 1;
          final date = DateTime(
            _focusedMonth.year,
            _focusedMonth.month,
            dayNumber,
          );
          final isTrained = sessionsByDate.containsKey(date);
          final isSelected = DateUtils.isSameDay(date, _selectedDate);
          final isToday = DateUtils.isSameDay(date, DateTime.now());

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? context.colors.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: isToday && !isSelected
                    ? Border.all(color: context.colors.primary, width: 1)
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    '$dayNumber',
                    style: TextStyle(
                      color: isSelected
                          ? context.colors.onPrimary
                          : isTrained
                          ? context.colors.primary
                          : context.colors.onSurface,
                      fontWeight: isTrained || isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                  if (isTrained && !isSelected)
                    Positioned(
                      bottom: 6,
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: context.colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCalendarSessionCard(BuildContext context, dynamic session) {
    final duration = session.duration;
    final durationStr = duration != null ? '${duration.inMinutes}m' : '0m';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.dayName,
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$durationStr · ${ref.displayVolume(session.totalVolume)} · ${session.totalSetCount} sets',
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(
    BuildContext context, {
    required String label,
    required bool filled,
  }) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: filled ? context.colors.primary : Colors.transparent,
            shape: BoxShape.circle,
            border: filled
                ? null
                : Border.all(color: context.colors.onSurfaceVariant, width: 1),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
