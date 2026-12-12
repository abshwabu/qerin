import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/community/community_screen.dart';
import '../../features/hifz/hifz_screen.dart';
import '../../features/hifz/surah_reader_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/journey/journey_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/revision/presentation/revision_dashboard_screen.dart';
import '../../features/salah/presentation/salah_revision_screen.dart';
import '../../features/session/guided_session_screen.dart';
import 'main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.listen(authControllerProvider, (_, __) {
    refreshNotifier.notify();
  });
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      if (authState.isLoading) return null;

      final user = authState.valueOrNull;
      final isAuthenticated = user != null;
      final location = state.matchedLocation;
      final isAuthRoute = location == '/login' ||
          location == '/register' ||
          location == '/forgot-password';

      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }
      if (isAuthenticated && !user.hasCompletedOnboarding && location != '/onboarding') {
        return '/onboarding';
      }
      if (isAuthenticated &&
          user.hasCompletedOnboarding &&
          (isAuthRoute || location == '/onboarding')) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/session',
        builder: (context, state) => const GuidedSessionScreen(),
      ),
      GoRoute(
        path: '/revisions',
        builder: (context, state) => const RevisionDashboardScreen(),
      ),
      GoRoute(
        path: '/salah',
        builder: (context, state) => const SalahRevisionScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hifz',
                builder: (context, state) => const HifzScreen(),
                routes: [
                  GoRoute(
                    path: 'surah/:id',
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      final start = int.tryParse(
                        state.uri.queryParameters['start'] ?? '',
                      );
                      final end = int.tryParse(
                        state.uri.queryParameters['end'] ?? '',
                      );
                      final lineRef = state.uri.queryParameters['lineRef'];
                      final page = int.tryParse(
                        state.uri.queryParameters['page'] ?? '',
                      );
                      return SurahReaderScreen(
                        surahNumber: id,
                        startAyah: start,
                        endAyah: end,
                        lineReference: lineRef,
                        initialPage: page,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/community',
                builder: (context, state) => const CommunityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/journey',
                builder: (context, state) => const JourneyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
