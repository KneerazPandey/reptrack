import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:reptrack/features/main/profile_and_settings/data/repositories/profile_repository.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_profile.dart';

// 1. Provider for the Repository
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final box = Hive.box<UserProfile>('user_profile');
  return ProfileRepository(box);
});

// 2. Provider for the current profile (StateNotifier)
class ProfileNotifier extends StateNotifier<UserProfile?> {
  final ProfileRepository _repository;

  ProfileNotifier(this._repository) : super(_repository.getProfile());

  Future<void> saveProfile({
    required String name,
    String? imagePath,
    String weightUnit = 'kg',
    double? bodyweight,
    int weeklyGoal = 5,
    int defaultRestTime = 90,
  }) async {
    final newProfile = UserProfile(
      name: name,
      imagePath: imagePath,
      weightUnit: weightUnit,
      bodyweight: bodyweight,
      weeklyGoal: weeklyGoal,
      defaultRestTime: defaultRestTime,
    );

    await _repository.saveProfile(newProfile);
    state = newProfile; // Update the UI
  }

  Future<void> updateUnitsAndBodyweight({
    required String weightUnit,
    double? bodyweight,
  }) async {
    if (state == null) return;

    final updatedProfile = UserProfile(
      name: state!.name, // Keep existing name
      imagePath: state!.imagePath, // Keep existing image
      weightUnit: weightUnit, // NEW
      bodyweight: bodyweight, // NEW
      weeklyGoal: state!.weeklyGoal,
      defaultRestTime: state!.defaultRestTime,
    );

    await _repository.saveProfile(updatedProfile);
    state = updatedProfile;
  }

  Future<void> updateTrainingRhythm({
    required int defaultRestTime,
    required int weeklyGoal,
  }) async {
    if (state == null) return;

    final updatedProfile = UserProfile(
      name: state!.name,
      imagePath: state!.imagePath,
      weightUnit: state!.weightUnit,
      bodyweight: state!.bodyweight,
      weeklyGoal: weeklyGoal,
      defaultRestTime: defaultRestTime,
    );

    await _repository.saveProfile(updatedProfile);
    state = updatedProfile;
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, UserProfile?>((
  ref,
) {
  final repo = ref.watch(profileRepositoryProvider);
  return ProfileNotifier(repo);
});
