import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/models/app_models.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/auth/screens/auth_wrapper.dart';
import '../features/auth/screens/avatar_setup_screen.dart';
import '../features/challenge/screens/challenge_hub_screen.dart';
import '../features/challenge/screens/food_catch_game_screen.dart';
import '../features/challenge/screens/game_over_screen.dart';
import '../features/challenge/screens/pushup_game_screen.dart';
import '../features/challenge/screens/quest_screen.dart';
import '../features/challenge/screens/quiz_screen.dart';
import '../features/home/screens/main_menu_screen.dart';
import '../features/social/screens/competitor_list_screen.dart';
import '../features/social/screens/qr_scanner_screen.dart';
import '../features/stats/screens/stats_screen.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ProviderRef<GoRouter> ref) {
  final AsyncValue<AuthState> authState = ref.watch(authStateNotifierProvider);
  final AuthService authService = ref.watch(authServiceProvider);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(authService.authStateChanges.map((_) => null)),
    redirect: (BuildContext context, GoRouterState state) {
      final bool isAuthenticated = authState.value is AuthAuthenticated;
      final bool isOnboarding = state.matchedLocation == '/avatar-setup';

      if (!isAuthenticated) {
        return '/'; // AuthWrapper handles anon sign-in
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, __) => const AuthWrapper(),
      ),
      GoRoute(
        path: '/avatar-setup',
        builder: (_, __) => const AvatarSetupScreen(),
      ),
      GoRoute(
        path: '/main-menu',
        builder: (_, __) => const MainMenuScreen(),
      ),
      GoRoute(
        path: '/challenge',
        builder: (_, __) => const ChallengeHubScreen(),
        routes: <RouteBase>[
          GoRoute(path: 'quest', builder: (_, __) => const QuestScreen()),
          GoRoute(path: 'pushup', builder: (_, __) => const PushUpGameScreen()),
          GoRoute(path: 'foodcatch', builder: (_, __) => const FoodCatchGameScreen()),
          GoRoute(path: 'quiz', builder: (_, __) => const QuizScreen()),
          GoRoute(
            path: 'game-over',
            builder: (_, GoRouterState state) {
              final Map<String, dynamic>? extra = state.extra as Map<String, dynamic>?;
              return GameOverScreen(result: extra?['result']);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/qr-scanner',
        builder: (_, __) => const QRScannerScreen(),
      ),
      GoRoute(
        path: '/competitors',
        builder: (_, __) => const CompetitorListScreen(),
      ),
      GoRoute(
        path: '/stats',
        builder: (_, __) => const StatsScreen(),
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) => Scaffold(
      body: Center(
        child: Text('Pagina non trovata: ${state.error}'),
      ),
    ),
  );
  });

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.listen((_) => notifyListeners());
  }
}