// exercise_repository.dart
import 'package:hive_flutter/adapters.dart';
import 'package:reptrack/features/main/exercises/domain/models/exercise.dart';
import 'package:riverpod/riverpod.dart';

class ExerciseRepository {
  final Box<Exercise> _box;
  ExerciseRepository(this._box);

  List<Exercise> getAll() => _box.values.toList();
  List<Exercise> getByMuscle(String muscle) =>
      _box.values.where((e) => e.muscleGroup == muscle).toList();
  List<Exercise> search(String query) => _box.values
      .where((e) => e.name.toLowerCase().contains(query.toLowerCase()))
      .toList();
  Future<void> addCustom(Exercise exercise) => _box.put(exercise.id, exercise);
  Exercise? getById(String id) => _box.get(id);
}

// exercise_provider.dart
final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final box = Hive.box<Exercise>('exercises');
  return ExerciseRepository(box);
});

final allExercisesProvider = Provider<List<Exercise>>((ref) {
  final repo = ref.watch(exerciseRepositoryProvider);
  return repo.getAll();
});
