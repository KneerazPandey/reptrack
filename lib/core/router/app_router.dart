import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/features/main/history/presentation/screens/history_screen.dart';
import 'package:reptrack/features/main/home/presentation/screens/home_screen.dart';
import 'package:reptrack/features/main/plan/presentation/screens/split_manager_screen.dart';
import 'package:reptrack/features/main/presentation/screens/main_shell.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart'
    as user_split;
import 'package:reptrack/features/main/profile_and_settings/features/appearance/presentation/screens/appearance_screen.dart';
import 'package:reptrack/features/main/profile_and_settings/features/export_import/presentation/screens/export_import_screen.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/screens/main_profile_and_settings_screen.dart';
import 'package:reptrack/features/main/sessions/domain/models/workout_session.dart';
import 'package:reptrack/features/main/sessions/presentation/providers/session_summary_provider.dart';
import 'package:reptrack/features/main/sessions/presentation/screens/active_session_screen.dart';
import 'package:reptrack/features/main/sessions/presentation/screens/pr_celebration_screen.dart';
import 'package:reptrack/features/main/sessions/presentation/screens/session_preview_screen.dart';
import 'package:reptrack/features/main/sessions/presentation/screens/session_summary_screen.dart';
import 'package:reptrack/features/main/splits/presentation/screens/split_editor_screen.dart';
import 'package:reptrack/features/main/stats/presentation/screens/bodyweight_screen.dart';
import 'package:reptrack/features/main/stats/presentation/screens/exercise_progress_screen.dart';
import 'package:reptrack/features/main/stats/presentation/screens/stats_screen.dart';
import 'package:reptrack/features/profile_setup/first_split/presentation/screens/pick_split_screen.dart';
import 'package:reptrack/features/profile_setup/profile/presentation/screens/profile_setup_screen.dart';
import 'package:reptrack/features/profile_setup/timer_and_goals/presentation/screens/timer_and_goals_screen.dart';
import 'package:reptrack/features/profile_setup/units_and_bodyweight/presentation/screens/units_and_bodyweight_screen.dart';
import 'package:reptrack/features/splash/presentation/screens/splash_screen.dart';
import 'package:reptrack/features/welcome/presentation/screens/welcome_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (BuildContext context, GoRouterState state) {
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) => SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        name: 'Welcome',
        builder: (BuildContext context, GoRouterState state) => WelcomeScreen(),
      ),

      GoRoute(
        path: AppRoutes.profileSetup,
        name: 'Proifle Setup',
        builder: (BuildContext context, GoRouterState state) =>
            ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.unitsAndBodyweight,
        name: 'Units and Bodyweight',
        builder: (BuildContext context, GoRouterState state) =>
            UnitsAndBodyweightScreen(),
      ),
      GoRoute(
        path: AppRoutes.timerAndGoals,
        name: 'Reset Timer and Weekly Goals',
        builder: (BuildContext context, GoRouterState state) =>
            TimerAndGoalsScreen(),
      ),
      GoRoute(
        path: AppRoutes.pickSplit,
        name: 'Pick Split',
        builder: (BuildContext context, GoRouterState state) =>
            PickSplitScreen(),
      ),

      GoRoute(
        path: AppRoutes.exportImport,
        name: 'Export Import',
        builder: (BuildContext context, GoRouterState state) =>
            ExportImportScreen(),
      ),

      GoRoute(
        path: AppRoutes.appearance,
        name: 'Appearance',
        builder: (BuildContext context, GoRouterState state) =>
            AppearanceScreen(),
      ),

      GoRoute(
        path: '/split-editor/edit/:id',
        builder: (context, state) {
          final splitId = state.pathParameters['id']!;
          final container = ProviderScope.containerOf(context);
          final repo = container.read(splitRepositoryProvider);
          final split = repo.splitBox.get(splitId);
          return SplitEditorScreen(existingSplit: split);
        },
      ),

      GoRoute(
        path: AppRoutes.splitEditor, // '/split-editor'
        builder: (context, state) {
          final split = state.extra as user_split.Split?;
          return SplitEditorScreen(existingSplit: split);
        },
      ),

      GoRoute(
        path: AppRoutes.sessionPreview,
        builder: (context, state) => const SessionPreviewScreen(),
      ),

      GoRoute(
        path: AppRoutes.activeSession,
        builder: (context, state) => const ActiveSessionScreen(),
      ),

      GoRoute(
        path: AppRoutes.sessionSummary,
        builder: (context, state) {
          final session = state.extra as WorkoutSession?;
          if (session == null) {
            return const Scaffold(body: Center(child: Text('No session')));
          }
          return SessionSummaryScreen(session: session);
        },
      ),

      GoRoute(
        path: AppRoutes.prCelebration,
        builder: (context, state) {
          final summary = state.extra as SessionSummary?;
          return PrCelebrationScreen(summary: summary!);
        },
      ),

      GoRoute(
        path: AppRoutes.exerciseProgress,
        builder: (context, state) {
          final args = state.extra as Map<String, String>;
          return ExerciseProgressScreen(
            exerciseId: args['id']!,
            exerciseName: args['name']!,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bodyweight,
        builder: (context, state) => const BodyweightScreen(),
      ),

      // MAIN APP WITH BOTTOM NAVIGATION
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) {
              return MainShell(navigationShell: navigationShell);
            },
        branches: [
          // Tab 1: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => Scaffold(
                  body: HomeScreen(),
                  backgroundColor: context.theme.scaffoldBackgroundColor,
                ),
              ),
            ],
          ),
          // Tab 2: Plan
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.plan,
                builder: (context, state) => SplitManagerScreen(),
              ),
            ],
          ),
          // Tab 3: History
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (context, state) => HistoryScreen(),
              ),
            ],
          ),
          // Tab 4: Stats
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.status,
                builder: (context, state) => StatsScreen(),
              ),
            ],
          ),
          // Tab 5: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  static String resolveStartRoute() {
    final profileBox = Hive.box('user_profile');
    final hasProfile =
        profileBox.get('name') != null &&
        (profileBox.get('name') as String).isNotEmpty;
    return hasProfile ? AppRoutes.home : AppRoutes.welcome;
  }
}

// Minimal placeholder so the app compiles before other screens exist.
class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen(this.title);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
