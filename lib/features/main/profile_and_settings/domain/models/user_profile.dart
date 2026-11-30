import 'package:hive/hive.dart';
part 'user_profile.g.dart';

@HiveType(typeId: 0)
class UserProfile extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final String? imagePath; // Local file path if they pick a photo

  @HiveField(2)
  final String weightUnit; // 'kg' or 'lbs'

  @HiveField(3)
  final double? bodyweight;

  @HiveField(4)
  final int weeklyGoal; // e.g., 5 days

  @HiveField(5)
  final int defaultRestTime; // e.g., 90 seconds

  UserProfile({
    required this.name,
    this.imagePath,
    this.weightUnit = 'kg',
    this.bodyweight,
    this.weeklyGoal = 5,
    this.defaultRestTime = 90,
  });

  String get initial =>
      name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
}
