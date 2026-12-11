import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../data/repositories/session_repository.dart';
import '../../domain/models/workout_session.dart';
import '../../../profile_and_settings/presentation/provider/split_provider.dart';

// 1. Repository provider
final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  final box = Hive.box<WorkoutSession>('sessions');
  return SessionRepository(box);
});

// 2. All sessions provider
final sessionProvider = Provider<List<WorkoutSession>>((ref) {
  final repo = ref.watch(sessionRepositoryProvider);
  return repo.getAll();
});

// 3. Last session for the active split's first day (used for hints)
final lastSessionForActiveDayProvider = Provider<WorkoutSession?>((ref) {
  final activeSplit = ref.watch(activeSplitProvider);
  if (activeSplit == null || activeSplit.days.isEmpty) return null;

  final repo = ref.watch(sessionRepositoryProvider);
  final today = activeSplit.days.first;
  return repo.getLastSessionForDay(activeSplit.id, today.id);
});
