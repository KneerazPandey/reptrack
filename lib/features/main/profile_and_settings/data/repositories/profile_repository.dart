import 'package:hive/hive.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_profile.dart';

class ProfileRepository {
  final Box<UserProfile> _profileBox;

  ProfileRepository(this._profileBox);

  // Get the profile (returns null if onboarding isn't done)
  UserProfile? getProfile() {
    // Assuming we only store one profile at key 'current'
    return _profileBox.get('current');
  }

  // Save the profile
  Future<void> saveProfile(UserProfile profile) async {
    await _profileBox.put('current', profile);
  }

  // Check if profile exists
  bool hasProfile() {
    return _profileBox.containsKey('current');
  }
}
