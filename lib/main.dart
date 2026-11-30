import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/app.dart';
import 'package:reptrack/core/services/bootstrap_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await BootstrapService.instance.initialize();

  runApp(ProviderScope(child: const RepTrackApp()));
}
