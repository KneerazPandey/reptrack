import 'package:hive/hive.dart';

part 'user_split.g.dart';

// 👇 NEW: SplitDay class (typeId 3)
@HiveType(typeId: 3)
class SplitDay extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<String> exerciseIds;

  SplitDay({required this.id, required this.name, required this.exerciseIds});
}

// 👇 Existing Split class, upgraded (typeId 1)
@HiveType(typeId: 1)
class Split extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<SplitDay> days;

  @HiveField(3)
  final bool isActive;

  Split({
    required this.id,
    required this.name,
    required this.days,
    this.isActive = false,
  });
}
