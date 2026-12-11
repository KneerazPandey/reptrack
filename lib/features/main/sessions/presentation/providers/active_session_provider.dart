import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/features/main/exercises/data/repository/exercise_repository.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/next_workout_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_provider.dart';
import 'package:uuid/uuid.dart';

class ActiveSessionNotifier extends StateNotifier<WorkoutSession?> {
  final Ref _ref;

  ActiveSessionNotifier(this._ref) : super(null) {
    _restoreFromDisk();
  }

  Box<WorkoutSession> get _activeBox =>
      Hive.box<WorkoutSession>('active_session');

  // ---------- Restore in-progress session from disk ----------
  void _restoreFromDisk() {
    final saved = _activeBox.get('current');
    if (saved == null) return;

    // Check if the session is stale (>24 hours old)
    final age = DateTime.now().difference(saved.startedAt);
    if (age.inHours >= 24) {
      debugPrint(
        '[ActiveSession] Discarding stale session (${age.inHours}h old): ${saved.dayName}',
      );
      _activeBox.delete('current');
      return;
    }

    state = saved;
    debugPrint('[ActiveSession] Restored: ${saved.dayName}');
  }

  // ---------- Persist current state to disk ----------
  Future<void> _persist() async {
    if (state == null) {
      await _activeBox.delete('current');
    } else {
      await _activeBox.put('current', state!);
    }
  }

  // ---------- Start a new session ----------
  Future<void> startSession() async {
    final activeSplit = _ref.read(activeSplitProvider);
    final today = _ref.read(
      effectiveTodayProvider,
    ); // 👈 respects user's choice

    if (activeSplit == null || today == null) {
      debugPrint('[ActiveSession] Cannot start: split or day is null');
      return;
    }

    final exerciseRepo = _ref.read(exerciseRepositoryProvider);

    final sessionExercises = <SessionExercise>[];
    int order = 0;

    for (final exId in today.exerciseIds) {
      final exercise = exerciseRepo.getById(exId);
      if (exercise == null) continue;

      sessionExercises.add(
        SessionExercise(
          id: const Uuid().v4(),
          exerciseId: exercise.id,
          exerciseName: exercise.name,
          muscleGroup: exercise.muscleGroup,
          order: order++,
          sets: [],
        ),
      );
    }

    if (sessionExercises.isEmpty) {
      debugPrint('[ActiveSession] Cannot start: no exercises in ${today.name}');
      return;
    }

    state = WorkoutSession(
      id: const Uuid().v4(),
      splitId: activeSplit.id,
      splitName: activeSplit.name,
      dayId: today.id,
      dayName: today.name,
      startedAt: DateTime.now().toUtc(),
      exercises: sessionExercises,
    );

    await _persist();
  }

  Future<void> deleteSet(String exerciseId, String setId) async {
    if (state == null) return;

    final updated = state!.exercises.map((ex) {
      if (ex.exerciseId == exerciseId) {
        final newSets = ex.sets.where((s) => s.id != setId).toList();
        return ex.copyWith(sets: newSets);
      }
      return ex;
    }).toList();

    state = state!.copyWith(exercises: updated);
    await _persist();
  }

  // ---------- Log a new set ----------
  Future<void> logSet(String exerciseId, WorkoutSet newSet) async {
    if (state == null) return;

    final updated = state!.exercises.map((ex) {
      if (ex.exerciseId == exerciseId) {
        if (ex.skipped) return ex;
        return ex.copyWith(sets: [...ex.sets, newSet]);
      }
      return ex;
    }).toList();

    state = state!.copyWith(exercises: updated);
    await _persist();
  }

  // ---------- Update an existing set ----------
  Future<void> updateSet(String exerciseId, WorkoutSet updatedSet) async {
    if (state == null) return;

    final updated = state!.exercises.map((ex) {
      if (ex.exerciseId == exerciseId) {
        final sets = ex.sets
            .map((s) => s.id == updatedSet.id ? updatedSet : s)
            .toList();
        return ex.copyWith(sets: sets);
      }
      return ex;
    }).toList();

    state = state!.copyWith(exercises: updated);
    await _persist();
  }

  // ---------- Toggle skip ----------
  Future<void> toggleSkip(String exerciseId) async {
    if (state == null) return;

    final updated = state!.exercises.map((ex) {
      if (ex.exerciseId == exerciseId) {
        return ex.copyWith(skipped: !ex.skipped);
      }
      return ex;
    }).toList();

    state = state!.copyWith(exercises: updated);
    await _persist();
  }

  // ---------- Add exercise mid-session ----------
  Future<void> addExercise({
    required String exerciseId,
    required String exerciseName,
    required String muscleGroup,
  }) async {
    if (state == null) return;

    final newEx = SessionExercise(
      id: const Uuid().v4(),
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      muscleGroup: muscleGroup,
      order: state!.exercises.length,
      sets: [],
    );

    state = state!.copyWith(exercises: [...state!.exercises, newEx]);
    await _persist();
  }

  // ---------- Finish session ----------
  Future<WorkoutSession> finishSession() async {
    if (state == null) throw Exception('No active session');

    // 👇 Guard against empty sessions
    if (state!.totalSetCount == 0) {
      throw Exception(
        'No sets logged. Log at least one set or discard the workout.',
      );
    }

    final finished = state!.copyWith(endedAt: DateTime.now().toUtc());

    await _ref.read(sessionRepositoryProvider).saveSession(finished);
    await _activeBox.delete('current');

    _ref.invalidate(sessionProvider);
    _ref.invalidate(nextWorkoutProvider);

    state = null;
    return finished;
  }

  // ---------- Discard session ----------
  Future<void> discardSession() async {
    await _activeBox.delete('current');
    _ref.invalidate(selectedDayProvider); // clear any selected day
    state = null;
  }
}

final activeSessionProvider =
    StateNotifierProvider<ActiveSessionNotifier, WorkoutSession?>((ref) {
      return ActiveSessionNotifier(ref);
    });

final hasActiveSessionProvider = Provider<bool>((ref) {
  final session = ref.watch(activeSessionProvider);
  return session != null;
});
