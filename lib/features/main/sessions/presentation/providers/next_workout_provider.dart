import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';

class WorkoutOption {
  final SplitDay day;
  final bool isMissed;
  final bool isSuggested;

  const WorkoutOption({
    required this.day,
    this.isMissed = false,
    this.isSuggested = false,
  });
}

class NextWorkoutInfo {
  final List<WorkoutOption> options;
  final bool isDoneToday;
  final WorkoutSession? lastSession;

  const NextWorkoutInfo({
    this.options = const [],
    this.isDoneToday = false,
    this.lastSession,
  });

  SplitDay? get today => options.isEmpty
      ? null
      : options
            .firstWhere((o) => o.isSuggested, orElse: () => options.first)
            .day;

  bool get hasMissedDay => options.length > 1;
}

final nextWorkoutProvider = Provider<NextWorkoutInfo>((ref) {
  final activeSplit = ref.watch(activeSplitProvider);
  final sessionRepo = ref.watch(sessionRepositoryProvider);
  ref.watch(sessionProvider);

  if (activeSplit == null || activeSplit.days.isEmpty) {
    return const NextWorkoutInfo();
  }

  final sessions =
      sessionRepo
          .getAll()
          .where((s) => s.splitId == activeSplit.id && s.endedAt != null)
          .toList()
        ..sort((a, b) => b.endedAt!.compareTo(a.endedAt!));

  final lastSession = sessions.isEmpty ? null : sessions.first;

  // ---------- Case 1: Already worked out today ----------
  if (lastSession != null) {
    // 👇 Convert UTC → local before extracting date parts
    final lastDateLocal = lastSession.endedAt!.toLocal();
    final lastDate = DateTime(
      lastDateLocal.year,
      lastDateLocal.month,
      lastDateLocal.day,
    );
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);

    if (lastDate == todayDate) {
      return NextWorkoutInfo(isDoneToday: true, lastSession: lastSession);
    }
  }

  // ---------- Case 2: Determine rotation ----------
  final int lastDayIndex;
  if (lastSession == null) {
    lastDayIndex = -1;
  } else {
    lastDayIndex = activeSplit.days.indexWhere(
      (d) => d.id == lastSession.dayId,
    );
  }

  final suggestedIndex = (lastDayIndex + 1) % activeSplit.days.length;
  final suggestedDay = activeSplit.days[suggestedIndex];

  // ---------- Case 3: Was a day missed? ----------
  if (lastSession != null) {
    // 👇 Convert UTC → local before extracting date parts
    final lastDateLocal = lastSession.endedAt!.toLocal();
    final lastDate = DateTime(
      lastDateLocal.year,
      lastDateLocal.month,
      lastDateLocal.day,
    );
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final daysSince = todayDate.difference(lastDate).inDays;

    if (daysSince >= 2) {
      final missedIndex = suggestedIndex;
      final todaySuggestedIndex = (missedIndex + 1) % activeSplit.days.length;

      return NextWorkoutInfo(
        lastSession: lastSession,
        options: [
          WorkoutOption(day: activeSplit.days[missedIndex], isMissed: true),
          WorkoutOption(
            day: activeSplit.days[todaySuggestedIndex],
            isSuggested: true,
          ),
        ],
      );
    }
  }

  // ---------- Case 4: No miss, just the next workout ----------
  return NextWorkoutInfo(
    lastSession: lastSession,
    options: [WorkoutOption(day: suggestedDay, isSuggested: true)],
  );
});

// ==========================================
// Selected day (user's choice on missed day)
// ==========================================
final selectedDayProvider = StateProvider<SplitDay?>((ref) => null);

final effectiveTodayProvider = Provider<SplitDay?>((ref) {
  final selected = ref.watch(selectedDayProvider);
  if (selected != null) return selected;
  final nextInfo = ref.watch(nextWorkoutProvider);
  return nextInfo.today;
});
