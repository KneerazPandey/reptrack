import 'package:hive/hive.dart';

part 'workout_session.g.dart';

// ==========================================
// SET TYPE ENUM
// ==========================================
@HiveType(typeId: 7)
enum SetType {
  @HiveField(0)
  normal,
  @HiveField(1)
  warmup,
  @HiveField(2)
  drop,
  @HiveField(3)
  failure,
}

extension SetTypeDisplay on SetType {
  String get label {
    switch (this) {
      case SetType.normal:
        return 'Normal';
      case SetType.warmup:
        return 'Warm-up';
      case SetType.drop:
        return 'Drop';
      case SetType.failure:
        return 'Failure';
    }
  }
}

// ==========================================
// WORKOUT SET (single set within an exercise)
// ==========================================
@HiveType(typeId: 6)
class WorkoutSet extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final double weight;
  @HiveField(2)
  final int fullReps;
  @HiveField(3)
  final int partialReps;
  @HiveField(4)
  final SetType type;
  @HiveField(5)
  final double? rpe;
  @HiveField(6)
  final String? notes;
  @HiveField(7)
  final DateTime loggedAt;

  WorkoutSet({
    required this.id,
    required this.weight,
    required this.fullReps,
    required this.partialReps,
    this.type = SetType.normal,
    this.rpe,
    this.notes,
    required this.loggedAt,
  });

  /// Total reps including partials
  int get totalReps => fullReps + partialReps;

  /// Volume = weight × full reps (partials don't count toward volume)
  double get volume => weight * fullReps;
}

// ==========================================
// SESSION EXERCISE (one exercise within a session)
// ==========================================
@HiveType(typeId: 5)
class SessionExercise extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String exerciseId; // Reference to Exercise
  @HiveField(2)
  final String exerciseName; // Snapshot
  @HiveField(3)
  final String muscleGroup; // Snapshot
  @HiveField(4)
  final int order;
  @HiveField(5)
  final List<WorkoutSet> sets;
  @HiveField(6)
  final bool skipped;

  SessionExercise({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.order,
    this.sets = const [],
    this.skipped = false,
  });

  SessionExercise copyWith({List<WorkoutSet>? sets, bool? skipped}) {
    return SessionExercise(
      id: id,
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      muscleGroup: muscleGroup,
      order: order,
      sets: sets ?? this.sets,
      skipped: skipped ?? this.skipped,
    );
  }

  /// Total sets logged
  int get setCount => sets.length;

  /// Total volume for this exercise
  double get totalVolume => sets.fold(0.0, (sum, s) => sum + s.volume);
}

// ==========================================
// WORKOUT SESSION (the whole workout)
// ==========================================
@HiveType(typeId: 4)
class WorkoutSession extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String splitId;
  @HiveField(2)
  final String splitName; // Snapshot
  @HiveField(3)
  final String dayId;
  @HiveField(4)
  final String dayName; // Snapshot
  @HiveField(5)
  final DateTime startedAt;
  @HiveField(6)
  DateTime? endedAt;
  @HiveField(7)
  final List<SessionExercise> exercises;

  WorkoutSession({
    required this.id,
    required this.splitId,
    required this.splitName,
    required this.dayId,
    required this.dayName,
    required this.startedAt,
    this.endedAt,
    this.exercises = const [],
  });

  WorkoutSession copyWith({
    DateTime? endedAt,
    List<SessionExercise>? exercises,
  }) {
    return WorkoutSession(
      id: id,
      splitId: splitId,
      splitName: splitName,
      dayId: dayId,
      dayName: dayName,
      startedAt: startedAt,
      endedAt: endedAt ?? this.endedAt,
      exercises: exercises ?? this.exercises,
    );
  }

  // ---------- Computed helpers ----------
  Duration? get duration {
    if (endedAt == null) return null;
    return endedAt!.difference(startedAt);
  }

  Duration get elapsed => DateTime.now().difference(startedAt);

  int get totalSetCount => exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get totalReps => exercises.fold(
    0,
    (sum, e) => sum + e.sets.fold(0, (s, w) => s + w.fullReps),
  );

  double get totalVolume =>
      exercises.fold(0.0, (sum, e) => sum + e.totalVolume);

  /// Next set number for an exercise (for display)
  int nextSetNumber(String exerciseId) {
    final ex = exercises.firstWhere(
      (e) => e.exerciseId == exerciseId,
      orElse: () => exercises.first,
    );
    return ex.sets.length + 1;
  }
}
