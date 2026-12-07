import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:reptrack/features/main/profile_and_settings/data/repositories/split_repository.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart';
import 'package:uuid/uuid.dart';

// 1. Repository provider
final splitRepositoryProvider = Provider<SplitRepository>((ref) {
  final box = Hive.box<Split>('splits');
  return SplitRepository(box);
});

class SplitNotifier extends StateNotifier<List<Split>> {
  final SplitRepository _repository;

  SplitNotifier(this._repository) : super(_repository.splitBox.values.toList());

  /// Create a split from a template.
  /// [daysData] is a list of maps:
  /// [{'name': 'Push Day', 'exerciseIds': ['ex_bench_press', ...]}, ...]
  Future<Split> createFromTemplate({
    required String name,
    required List<Map<String, dynamic>> daysData, // 👈 Changed signature
    bool setActive = true,
  }) async {
    // Convert template maps into SplitDay objects
    final days = daysData
        .map(
          (d) => SplitDay(
            id: const Uuid().v4(),
            name: d['name'] as String,
            exerciseIds: List<String>.from(d['exerciseIds'] ?? []),
          ),
        )
        .toList();

    final split = Split(
      id: const Uuid().v4(),
      name: name,
      days: days,
      isActive: setActive,
    );
    await _repository.saveSplit(split);
    state = _repository.splitBox.values.toList();
    return split;
  }

  /// Create a custom split from the wizard.
  Future<Split> createCustomSplit({
    required String name,
    required List<SplitDay> days,
    bool setActive = true,
  }) async {
    final split = Split(
      id: const Uuid().v4(),
      name: name,
      days: days,
      isActive: setActive,
    );
    await _repository.saveSplit(split);
    state = _repository.splitBox.values.toList();
    return split;
  }

  Future<void> clearAllSplits() async {
    await _repository.clearAllSplits();
    state = [];
  }

  Future<void> updateSplit({
    required String splitId,
    required String name,
    required List<SplitDay> days,
  }) async {
    final existing = _repository.splitBox.get(splitId);
    if (existing == null) return;

    final updated = Split(
      id: existing.id,
      name: name,
      days: days,
      isActive: existing.isActive,
    );
    await _repository.saveSplit(updated);
    state = _repository.splitBox.values.toList();
  }

  Future<void> setActive(String splitId) async {
    final target = _repository.splitBox.get(splitId);
    if (target == null) return;
    await _repository.saveSplit(
      Split(
        id: target.id,
        name: target.name,
        days: target.days,
        isActive: true, // saves as active and deactivates others
      ),
    );
    state = _repository.splitBox.values.toList();
  }

  Future<void> deleteSplit(String splitId) async {
    await _repository.splitBox.delete(splitId);
    state = _repository.splitBox.values.toList();
  }

  Future<Split> duplicateSplit(String splitId) async {
    final original = _repository.splitBox.get(splitId);
    if (original == null) throw Exception('Split not found');

    // Duplicate with new IDs for split + each day
    final duplicatedDays = original.days
        .map(
          (d) => SplitDay(
            id: const Uuid().v4(),
            name: d.name,
            exerciseIds: List<String>.from(d.exerciseIds),
          ),
        )
        .toList();

    final copy = Split(
      id: const Uuid().v4(),
      name: '${original.name} (copy)',
      days: duplicatedDays,
      isActive: false,
    );
    await _repository.saveSplit(copy);
    state = _repository.splitBox.values.toList();
    return copy;
  }

  Split? getActive() => _repository.getActiveSplit();
}

final splitProvider = StateNotifierProvider<SplitNotifier, List<Split>>((ref) {
  final repo = ref.watch(splitRepositoryProvider);
  return SplitNotifier(repo);
});

// 3. Simple provider to read the active split
final activeSplitProvider = Provider<Split?>((ref) {
  final repo = ref.watch(splitRepositoryProvider);
  // 👇 Listen to the list to rebuild when a new split is created
  ref.watch(splitProvider);
  return repo.getActiveSplit();
});
