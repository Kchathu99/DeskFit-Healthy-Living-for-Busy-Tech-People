import 'package:go_router/go_router.dart';

import '../features/auth/forgot_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/home/home_shell.dart';
import '../services/auth_service.dart';

GoRouter buildRouter(AuthService auth) {
  const publicRoutes = ['/welcome', '/signin', '/signup', '/forgot'];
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
      GoRoute(path: '/home', builder: (_, _) => const HomeShell()),
    ],
  );
}
