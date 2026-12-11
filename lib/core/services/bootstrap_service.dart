import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Split;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:reptrack/features/main/exercises/domain/models/exercise.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_profile.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';

class BootstrapService {
  BootstrapService._();
  static final BootstrapService instance = BootstrapService._();

  bool _isReady = false;
  bool get isReady => _isReady;

  /// Open all boxes and seed data.
  /// Adapters must be registered in main.dart BEFORE this is called.
  Future<void> initialize() async {
    if (_isReady) return;

    // Open all boxes
    await Future.wait([
      Hive.openBox<UserProfile>('user_profile'),
      Hive.openBox<Split>('splits'),
      Hive.openBox<Exercise>('exercises'),
      Hive.openBox<WorkoutSession>('sessions'),
      Hive.openBox<WorkoutSession>('active_session'),
      Hive.openBox('bodyweights'),
      Hive.openBox('settings'),
    ]);

    await _seedIfEmpty();

    _isReady = true;
    debugPrint('[Bootstrap] Ready');
  }

  /// Wipe all data and re-open fresh boxes.
  /// Does NOT re-register adapters (they persist in memory).
  Future<void> reset() async {
    _isReady = false;

    // Delete all box files
    await Hive.deleteFromDisk();

    // Re-init Hive (safe — just resets paths)
    await Hive.initFlutter();

    // Re-open boxes + re-seed (adapters are still registered globally)
    await initialize();
  }

  Future<void> _seedIfEmpty() async {
    final exerciseBox = Hive.box<Exercise>('exercises');
    if (exerciseBox.isNotEmpty) return;

    final jsonString = await rootBundle.loadString(
      'assets/seed/exercises.json',
    );
    final List<dynamic> jsonList = jsonDecode(jsonString);

    for (final j in jsonList) {
      final ex = Exercise(
        id: j['id'] as String,
        name: j['name'] as String,
        muscleGroup: j['muscleGroup'] as String,
        equipment: j['equipment'] as String,
      );
      await exerciseBox.put(ex.id, ex);
    }
    debugPrint('[Bootstrap] Seeded ${jsonList.length} exercises');
  }
}
