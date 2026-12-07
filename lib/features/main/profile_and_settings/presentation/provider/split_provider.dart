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
