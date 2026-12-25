import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/applications/application_status_screen.dart';
import '../features/auth/auth_provider.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/history/history_screen.dart';
import '../features/home/home_screen.dart';
import '../features/match/analyzing_screen.dart';
import '../features/match/new_match_screen.dart';
import '../features/match/recommendations_screen.dart';
import '../features/match/result_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/offers/add_offer_screen.dart';
import '../features/offers/applicants_screen.dart';
import '../features/offers/offer_detail_screen.dart';
import '../features/offers/offers_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/shell/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run the redirect whenever the auth state changes (login / logout).
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  const publicRoutes = [
    '/splash',
    '/onboarding',
    '/welcome',
    '/login',
    '/register',
  ];
  const guestOnlyRoutes = ['/welcome', '/login', '/register'];

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = ref.read(authProvider).isLoggedIn;
      final recruiter = ref.read(authProvider).isRecruiter;
      final loc = state.matchedLocation;
      if (!loggedIn && !publicRoutes.contains(loc)) return '/welcome';
      if (loggedIn && guestOnlyRoutes.contains(loc)) return '/home';
      if (loggedIn &&
          recruiter &&
          (loc.startsWith('/match/') || loc == '/history'))
        return '/home';
      if (loggedIn && !recruiter && loc == '/offers/new') return '/offers';
      if (loggedIn && !recruiter && loc.contains('/applicants'))
        return '/offers';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),

      // Main tabs (with the floating bottom bar)
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/offers', builder: (_, __) => const OffersScreen()),
          GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Full-screen flows
      GoRoute(path: '/match/new', builder: (_, __) => const NewMatchScreen()),
      GoRoute(
        path: '/match/analyzing',
        builder: (_, __) => const AnalyzingScreen(),
      ),
      GoRoute(path: '/match/result', builder: (_, __) => const ResultScreen()),
      GoRoute(
        path: '/match/recommendations',
        builder: (_, __) => const RecommendationsScreen(),
      ),
      GoRoute(path: '/offers/new', builder: (_, __) => const AddOfferScreen()),
      GoRoute(
        path: '/offers/:id/applicants',
        builder: (_, s) => ApplicantsScreen(offerId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/offers/:id',
        builder: (_, s) => OfferDetailScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/applications/:id',
        builder: (_, s) => ApplicationStatusScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
    ],
  );
});
