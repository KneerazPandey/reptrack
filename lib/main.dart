import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/app.dart';
import 'package:reptrack/core/services/bootstrap_service.dart';
import 'package:reptrack/features/main/exercises/domain/models/exercise.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_profile.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(SplitAdapter());
  Hive.registerAdapter(SplitDayAdapter());
  Hive.registerAdapter(ExerciseAdapter());

  await BootstrapService.instance.initialize();

  runApp(ProviderScope(child: const RepTrackApp()));
}
