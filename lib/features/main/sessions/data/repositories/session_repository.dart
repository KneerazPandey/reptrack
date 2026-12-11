import 'package:hive/hive.dart';

import '../../domain/models/workout_session.dart';

class SessionRepository {
  final Box<WorkoutSession> _box;

  SessionRepository(this._box);

  // Get all sessions (for history later)
  List<WorkoutSession> getAll() => _box.values.toList();

  // Save a completed session
  Future<void> saveSession(WorkoutSession session) async {
    await _box.put(session.id, session);
  }

  // Find the most recent session for a specific split and day
  WorkoutSession? getLastSessionForDay(String splitId, String dayId) {
    final sessions = _box.values
        .where(
          (s) => s.splitId == splitId && s.dayId == dayId && s.endedAt != null,
        )
        .toList();

    if (sessions.isEmpty) return null;

    // Sort by endedAt descending
    sessions.sort((a, b) => b.endedAt!.compareTo(a.endedAt!));
    return sessions.first;
  }
}
