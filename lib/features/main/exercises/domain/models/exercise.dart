import 'package:hive/hive.dart';

part 'exercise.g.dart';

@HiveType(typeId: 2) // 0 = UserProfile, 1 = Split, 2 = Exercise
class Exercise extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String muscleGroup; // Chest, Back, Legs, etc.
  @HiveField(3)
  final String equipment; // Barbell, Dumbbell, Cable, etc.
  @HiveField(4)
  final bool isCustom;

  Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    this.isCustom = false,
  });
}
