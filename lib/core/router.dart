import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/catalog.dart';
import '../features/auth/forgot_screen.dart';
import '../features/auth/onboarding_screen.dart';
import '../features/auth/reset_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/auth/verify_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/home/home_shell.dart';
import '../features/meals/add_to_plan_screen.dart';
import '../features/meals/meal_details_screen.dart';
import '../features/planner/planner_screen.dart';
import '../features/profile/appearance_screen.dart';
import '../features/profile/change_password_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/help_screen.dart';
import '../features/profile/notifications_screen.dart';
import '../features/profile/privacy_screen.dart';
import '../features/progress/hydration_rhythm_screen.dart';
import '../features/water/goals_screen.dart';
import '../features/water/water_history_screen.dart';
import '../features/water/water_screen.dart';
import '../features/work_mode/schedule_screen.dart';
import '../features/work_mode/work_mode_screen.dart';
import '../features/workouts/session_done_screen.dart';
import '../features/workouts/session_screen.dart';
import '../features/workouts/workout_details_screen.dart';
import '../models/models.dart';
import '../services/auth_service.dart';

/// Switch the bottom tab (0 Home, 1 Meals, 2 Workouts, 3 Progress, 4 Profile).
void goTab(BuildContext context, int tab) =>
    context.go('/home?tab=$tab&t=${DateTime.now().millisecondsSinceEpoch}');

Widget _missing() => Scaffold(
  appBar: AppBar(),
  body: const Center(child: Text('This page could not be found.')),
);

GoRouter buildRouter(AuthService auth) {
  const publicRoutes = [
    '/welcome',
    '/onboarding',
    '/signin',
    '/signup',
    '/forgot',
    '/reset',
  ];
  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: auth,
    redirect: (context, state) {
      final isPublic = publicRoutes.contains(state.matchedLocation);
      if (!auth.isSignedIn && !isPublic) return '/welcome';
      if (auth.isSignedIn && isPublic) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/signin', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/signup', builder: (_, _) => const SignUpScreen()),
      GoRoute(path: '/forgot', builder: (_, _) => const ForgotScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/reset', builder: (_, _) => const ResetScreen()),
      GoRoute(path: '/verify', builder: (_, _) => const VerifyScreen()),
      GoRoute(
        path: '/home',
        builder: (_, s) => HomeShell(
          key: ValueKey(s.uri.toString()),
          tab: int.tryParse(s.uri.queryParameters['tab'] ?? '') ?? 0,
        ),
      ),
      GoRoute(path: '/water', builder: (_, _) => const WaterScreen()),
      GoRoute(
        path: '/water/history',
        builder: (_, s) => WaterHistoryScreen(
          initial: parseKeyOrNull(s.uri.queryParameters['date']),
        ),
      ),
      GoRoute(path: '/goals', builder: (_, _) => const GoalsScreen()),
      GoRoute(path: '/work-mode', builder: (_, _) => const WorkModeScreen()),
      GoRoute(path: '/schedule', builder: (_, _) => const ScheduleScreen()),
      GoRoute(
        path: '/planner',
        builder: (_, s) => PlannerScreen(
          initial: parseKeyOrNull(s.uri.queryParameters['date']),
        ),
      ),
      GoRoute(
        path: '/hydration',
        builder: (_, _) => const HydrationRhythmScreen(),
      ),
      GoRoute(
        path: '/meal/:id',
        builder: (_, s) {
          final m = mealById(s.pathParameters['id'] ?? '');
          return m == null ? _missing() : MealDetailsScreen(meal: m);
        },
      ),
      GoRoute(
        path: '/meal/:id/add',
        builder: (_, s) {
          final m = mealById(s.pathParameters['id'] ?? '');
          return m == null ? _missing() : AddToPlanScreen(meal: m);
        },
      ),
      GoRoute(
        path: '/workout/:id',
        builder: (_, s) {
          final w = workoutById(s.pathParameters['id'] ?? '');
          return w == null ? _missing() : WorkoutDetailsScreen(workout: w);
        },
      ),
      GoRoute(
        path: '/session/:id',
        builder: (_, s) {
          final w = workoutById(s.pathParameters['id'] ?? '');
          return w == null ? _missing() : SessionScreen(workout: w);
        },
      ),
      GoRoute(
        path: '/session-done',
        builder: (_, s) {
          final r = s.extra;
          return r is SessionResult ? SessionDoneScreen(result: r) : _missing();
        },
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: '/appearance', builder: (_, _) => const AppearanceScreen()),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyScreen()),
      GoRoute(path: '/help', builder: (_, _) => const HelpScreen()),
      GoRoute(
        path: '/password',
        builder: (_, _) => const ChangePasswordScreen(),
      ),
    ],
  );
}

DateTime? parseKeyOrNull(String? k) {
  if (k == null) return null;
  final d = DateTime.tryParse(k);
  return d == null ? null : DateTime(d.year, d.month, d.day);
}
