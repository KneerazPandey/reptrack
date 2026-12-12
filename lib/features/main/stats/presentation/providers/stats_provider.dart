import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';

enum StatsTimeRange { week, month }

final statsRangeProvider = StateProvider<StatsTimeRange>((ref) {
  return StatsTimeRange.week;
});

// Volume data point for chart
class VolumeDataPoint {
  final String label;
  final double value;
  VolumeDataPoint(this.label, this.value);
}

// Muscle distribution
class MuscleDistribution {
  final String muscle;
  final int sets;
  final double percentage;
  MuscleDistribution(this.muscle, this.sets, this.percentage);
}

// Overall stats
class OverallStats {
  final int workouts;
  final int streak;
  final int sessions;
  final double totalVolume;
  final List<VolumeDataPoint> volumeChart;
  final List<MuscleDistribution> muscleDistribution;
  final String mostTrainedExercise;
  final int mostTrainedSets;

  OverallStats({
    required this.workouts,
    required this.streak,
    required this.sessions,
    required this.totalVolume,
    required this.volumeChart,
    required this.muscleDistribution,
    required this.mostTrainedExercise,
    required this.mostTrainedSets,
  });
}

/// Computes streak based on training days, allowing 1 rest day between workouts.
///
/// Rules:
/// - Each unique calendar day with a session counts as 1 streak day
/// - If the gap between two consecutive training days is 1 day (i.e., only 1 rest day between), the streak continues
/// - If the gap is 2+ days, the streak breaks
int _computeStreak(List<WorkoutSession> sessions) {
  if (sessions.isEmpty) return 0;

  // Get unique training dates (year, month, day) sorted oldest → newest
  final Set<DateTime> uniqueDates = {};
  for (final s in sessions) {
    if (s.endedAt == null) continue;
    final d = s.endedAt!.toLocal();
    uniqueDates.add(DateTime(d.year, d.month, d.day));
  }
  if (uniqueDates.isEmpty) return 0;

  final sorted = uniqueDates.toList()..sort();
  final today = DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);

  // Walk backwards from the most recent training day
  int streak = 0;
  DateTime cursor = sorted.last;

  // If the last workout was 2+ days ago, streak is broken
  final daysSinceLast = todayDate.difference(cursor).inDays;
  if (daysSinceLast > 1) return 0;

  // Walk backward through history
  for (int i = sorted.length - 1; i >= 0; i--) {
    final current = sorted[i];
    final gap = cursor.difference(current).inDays;

    if (i == sorted.length - 1) {
      streak = 1;
    } else {
      // If gap is 1 or 2 days, allow the streak to continue
      // (gap of 1 = consecutive days, gap of 2 = 1 rest day between)
      if (gap <= 2) {
        streak++;
      } else {
        break;
      }
    }
    cursor = current;
  }

  return streak;
}

final overallStatsProvider = Provider<OverallStats>((ref) {
  final range = ref.watch(statsRangeProvider);
  final allSessions = ref
      .watch(sessionProvider)
      .where((s) => s.endedAt != null)
      .toList();

  final now = DateTime.now();
  final cutoff = range == StatsTimeRange.week
      ? now.subtract(const Duration(days: 7))
      : now.subtract(const Duration(days: 30));

  final filtered = allSessions.where((s) {
    final end = s.endedAt!.toLocal();
    return end.isAfter(cutoff);
  }).toList();

  // Basic counts
  final workouts = filtered.length;
  final sessions = filtered.fold(0, (sum, s) => sum + s.totalSetCount);
  final totalVolume = filtered.fold(0.0, (sum, s) => sum + s.totalVolume);

  // 👇 NEW STREAK LOGIC
  final streak = _computeStreak(allSessions);

  // Volume chart (group by day, last 7 days)
  final Map<String, double> dayVolumes = {};
  for (var i = 6; i >= 0; i--) {
    final day = now.subtract(Duration(days: i));
    final key = ['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday - 1];
    dayVolumes[key] = 0;
  }
  for (final s in filtered) {
    final day = s.endedAt!.toLocal();
    final key = ['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday - 1];
    if (dayVolumes.containsKey(key)) {
      dayVolumes[key] = dayVolumes[key]! + s.totalVolume;
    }
  }

  final volumeChart = dayVolumes.entries
      .map((e) => VolumeDataPoint(e.key, e.value))
      .toList();

  // Muscle distribution
  final Map<String, int> muscleSets = {};
  for (final s in filtered) {
    for (final ex in s.exercises) {
      muscleSets[ex.muscleGroup] =
          (muscleSets[ex.muscleGroup] ?? 0) + ex.sets.length;
    }
  }
  final totalMuscleSets = muscleSets.values.fold(0, (a, b) => a + b);

  final distribution = muscleSets.entries.map((e) {
    return MuscleDistribution(
      e.key,
      e.value,
      totalMuscleSets == 0 ? 0 : e.value / totalMuscleSets,
    );
  }).toList()..sort((a, b) => b.sets.compareTo(a.sets));

  // Most trained exercise
  final Map<String, int> exerciseSets = {};
  for (final s in filtered) {
    for (final ex in s.exercises) {
      exerciseSets[ex.exerciseName] =
          (exerciseSets[ex.exerciseName] ?? 0) + ex.sets.length;
    }
  }
  final sortedExercises = exerciseSets.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return OverallStats(
    workouts: workouts,
    streak: streak,
    sessions: sessions,
    totalVolume: totalVolume,
    volumeChart: volumeChart,
    muscleDistribution: distribution,
    mostTrainedExercise: sortedExercises.isNotEmpty
        ? sortedExercises.first.key
        : '',
    mostTrainedSets: sortedExercises.isNotEmpty
        ? sortedExercises.first.value
        : 0,
  );
});
