import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';

/// A single PR achievement in a session.
class PRRecord {
  final String exerciseName;
  final String type; // 'weight', 'reps', 'volume'
  final double newValue;
  final double previousValue;

  // Extra fields for the celebration screen
  final double weight;
  final int reps;
  final double estimated1RM;
  final double previousWeight;
  final int previousReps;

  const PRRecord({
    required this.exerciseName,
    required this.type,
    required this.newValue,
    required this.previousValue,
    required this.weight,
    required this.reps,
    required this.estimated1RM,
    required this.previousWeight,
    required this.previousReps,
  });

  String get label {
    switch (type) {
      case 'weight':
        return 'Heaviest ${newValue.toStringAsFixed(1)} kg';
      case 'reps':
        return 'Most reps at weight · ${newValue.toInt()} reps';
      case 'volume':
        return 'Best set volume · ${newValue.toStringAsFixed(0)} kg';
      default:
        return '';
    }
  }

  double get improvement => newValue - previousValue;
}

/// Muscle volume data for summary
class MuscleVolume {
  final String name;
  final int sets;
  final double percentage; // 0.0 to 1.0

  const MuscleVolume(this.name, this.sets, this.percentage);
}

/// Summary info for a given session (PRs + stats).
class SessionSummary {
  final WorkoutSession session;
  final List<PRRecord> newPRs;
  final List<MuscleVolume> musclesWorked;

  const SessionSummary({
    required this.session,
    this.newPRs = const [],
    this.musclesWorked = const [],
  });
}

/// Given a session, compute PRs vs all previous sessions in history.
final sessionSummaryProvider = Provider.family<SessionSummary, WorkoutSession>((
  ref,
  session,
) {
  final allSessions = ref.watch(sessionProvider);

  // Get all PREVIOUS sessions (excluding this one)
  final previousSessions = allSessions
      .where(
        (s) =>
            s.id != session.id &&
            s.endedAt != null &&
            s.endedAt!.isBefore(session.startedAt),
      )
      .toList();

  final prs = <PRRecord>[];
  final muscleMap = <String, int>{}; // Muscle -> Set Count

  // For each exercise in this session, compare against history
  for (final exercise in session.exercises) {
    if (exercise.sets.isEmpty) continue;

    // -- Muscle Count --
    muscleMap[exercise.muscleGroup] =
        (muscleMap[exercise.muscleGroup] ?? 0) + exercise.sets.length;

    // Current session stats for this exercise
    final currentMaxWeight = exercise.sets
        .map((s) => s.weight)
        .reduce((a, b) => a > b ? a : b);
    final currentMaxReps = exercise.sets
        .map((s) => s.fullReps)
        .reduce((a, b) => a > b ? a : b);
    final currentMaxVolume = exercise.sets
        .map((s) => s.weight * s.fullReps)
        .reduce((a, b) => a > b ? a : b);

    // Find the heaviest set in this session to calculate 1RM
    final currentBestSet = exercise.sets.reduce(
      (a, b) => a.weight > b.weight ? a : b,
    );
    final current1RM =
        currentBestSet.weight * (1 + currentBestSet.fullReps / 30);

    // Find history for this exercise
    double? prevMaxWeight;
    int? prevMaxReps;
    double? prevMaxVolume;
    double prev1RM = 0;

    // Track the reps done at the previous max weight
    int prevRepsAtMaxWeight = 0;

    for (final prevSession in previousSessions) {
      final prevExercise = prevSession.exercises.firstWhere(
        (e) => e.exerciseId == exercise.exerciseId,
        orElse: () => SessionExercise(
          id: '',
          exerciseId: '',
          exerciseName: '',
          muscleGroup: '',
          order: 0,
        ),
      );

      if (prevExercise.sets.isEmpty) continue;

      // Find the heaviest set in the previous session for this exercise
      final prevBestSet = prevExercise.sets.reduce(
        (a, b) => a.weight > b.weight ? a : b,
      );

      final prevW = prevBestSet.weight;
      final prevR = prevBestSet.fullReps;
      final prevV = prevExercise.sets
          .map((s) => s.weight * s.fullReps)
          .reduce((a, b) => a > b ? a : b);

      if (prevMaxWeight == null || prevW > prevMaxWeight) {
        prevMaxWeight = prevW;
        prevRepsAtMaxWeight = prevR; // Capture reps at this weight
      }
      if (prevMaxReps == null || prevR > prevMaxReps) {
        prevMaxReps = prevR;
      }
      if (prevMaxVolume == null || prevV > prevMaxVolume) {
        prevMaxVolume = prevV;
      }

      // Calculate previous 1RM
      final calc1RM = prevW * (1 + prevR / 30);
      if (calc1RM > prev1RM) prev1RM = calc1RM;
    }

    // Check for PRs
    if (prevMaxWeight != null && currentMaxWeight > prevMaxWeight) {
      prs.add(
        PRRecord(
          exerciseName: exercise.exerciseName,
          type: 'weight',
          newValue: currentMaxWeight,
          previousValue: prevMaxWeight,
          weight: currentBestSet.weight,
          reps: currentBestSet.fullReps,
          estimated1RM: current1RM,
          previousWeight: prevMaxWeight,
          previousReps: prevRepsAtMaxWeight,
        ),
      );
    }
    if (prevMaxReps != null && currentMaxReps > prevMaxReps) {
      prs.add(
        PRRecord(
          exerciseName: exercise.exerciseName,
          type: 'reps',
          newValue: currentMaxReps.toDouble(),
          previousValue: prevMaxReps.toDouble(),
          weight: currentBestSet.weight,
          reps: currentBestSet.fullReps,
          estimated1RM: current1RM,
          previousWeight: prevMaxWeight ?? currentBestSet.weight,
          previousReps: prevMaxReps,
        ),
      );
    }
    if (prevMaxVolume != null && currentMaxVolume > prevMaxVolume) {
      prs.add(
        PRRecord(
          exerciseName: exercise.exerciseName,
          type: 'volume',
          newValue: currentMaxVolume,
          previousValue: prevMaxVolume,
          weight: currentBestSet.weight,
          reps: currentBestSet.fullReps,
          estimated1RM: current1RM,
          previousWeight: prevMaxWeight ?? currentBestSet.weight,
          previousReps: prevRepsAtMaxWeight,
        ),
      );
    }
  }

  // Format Muscle Data
  final totalSets = muscleMap.values.fold(0, (a, b) => a + b);
  final muscles = muscleMap.entries.map((e) {
    return MuscleVolume(
      e.key,
      e.value,
      totalSets == 0 ? 0 : e.value / totalSets,
    );
  }).toList()..sort((a, b) => b.sets.compareTo(a.sets));

  return SessionSummary(session: session, newPRs: prs, musclesWorked: muscles);
});
