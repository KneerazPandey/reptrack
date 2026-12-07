import 'package:hive_flutter/hive_flutter.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart';

class SplitRepository {
  final Box<Split> splitBox;

  SplitRepository(this.splitBox);

  Split? getActiveSplit() {
    try {
      return splitBox.values.firstWhere((s) => s.isActive);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSplit(Split split) async {
    // If making this active, deactivate all others
    if (split.isActive) {
      for (final s in splitBox.values) {
        if (s.id != split.id && s.isActive) {
          final updated = Split(
            id: s.id,
            name: s.name,
            days: s.days,
            isActive: false,
          );
          await splitBox.put(s.id, updated);
        }
      }
    }
    await splitBox.put(split.id, split);
  }

  Future<void> clearAllSplits() async {
    await splitBox.clear();
  }

  bool hasActiveSplit() => getActiveSplit() != null;
}
