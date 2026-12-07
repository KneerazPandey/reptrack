import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

class SplitDraft {
  final String name;
  final List<SplitDayDraft> days;

  const SplitDraft({this.name = '', this.days = const []});

  SplitDraft copyWith({String? name, List<SplitDayDraft>? days}) {
    return SplitDraft(name: name ?? this.name, days: days ?? this.days);
  }

  bool get isValid =>
      name.trim().length >= 2 &&
      days.isNotEmpty &&
      days.every((d) => d.name.trim().isNotEmpty);
}

class SplitDayDraft {
  final String id;
  final String name;
  final List<String> exerciseIds;

  const SplitDayDraft({
    required this.id,
    required this.name,
    this.exerciseIds = const [],
  });

  SplitDayDraft copyWith({String? name, List<String>? exerciseIds}) {
    return SplitDayDraft(
      id: id,
      name: name ?? this.name,
      exerciseIds: exerciseIds ?? this.exerciseIds,
    );
  }
}

class SplitEditorNotifier extends StateNotifier<SplitDraft> {
  SplitEditorNotifier() : super(const SplitDraft());

  /// Initialize from an existing template's prefill data
  void initializeFromTemplate({
    required String name,
    required List<Map<String, dynamic>> daysData,
  }) {
    final days = daysData.map((d) {
      return SplitDayDraft(
        id: const Uuid().v4(),
        name: d['name'] as String? ?? '',
        exerciseIds: List<String>.from(d['exerciseIds'] ?? []),
      );
    }).toList();

    state = SplitDraft(name: name, days: days);
  }

  /// Initialize blank for "build my own"
  void initializeBlank() {
    state = const SplitDraft();
  }

  void setName(String name) {
    state = state.copyWith(name: name);
  }

  /// Adjust number of days (keeps existing day data)
  void setDayCount(int count) {
    final current = state.days;
    final List<SplitDayDraft> newDays = [];

    for (int i = 0; i < count; i++) {
      if (i < current.length) {
        newDays.add(current[i]);
      } else {
        newDays.add(
          SplitDayDraft(
            id: const Uuid().v4(),
            name: '', // Empty — user will name it in step 2
          ),
        );
      }
    }
    state = state.copyWith(days: newDays);
  }

  void setDayName(int index, String name) {
    if (index < 0 || index >= state.days.length) return;
    final newDays = [...state.days];
    newDays[index] = newDays[index].copyWith(name: name);
    state = state.copyWith(days: newDays);
  }

  void addExercisesToDay(int dayIndex, List<String> exerciseIds) {
    if (dayIndex < 0 || dayIndex >= state.days.length) return;
    final newDays = [...state.days];
    final existing = newDays[dayIndex].exerciseIds;
    // Avoid duplicates
    final merged = {...existing, ...exerciseIds}.toList();
    newDays[dayIndex] = newDays[dayIndex].copyWith(exerciseIds: merged);
    state = state.copyWith(days: newDays);
  }

  void removeExerciseFromDay(int dayIndex, String exerciseId) {
    if (dayIndex < 0 || dayIndex >= state.days.length) return;
    final newDays = [...state.days];
    final updated = newDays[dayIndex].exerciseIds
        .where((id) => id != exerciseId)
        .toList();
    newDays[dayIndex] = newDays[dayIndex].copyWith(exerciseIds: updated);
    state = state.copyWith(days: newDays);
  }

  void reset() {
    state = const SplitDraft();
  }
}

final splitEditorProvider =
    StateNotifierProvider<SplitEditorNotifier, SplitDraft>((ref) {
      return SplitEditorNotifier();
    });
