import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/presentation/providers/settings_provider.dart';
import 'package:khetify/presentation/screens/splash/splash_screen.dart';
import 'package:khetify/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:khetify/presentation/screens/home/home_screen.dart';
import 'package:khetify/presentation/screens/scanner/scanner_screen.dart';
import 'package:khetify/presentation/screens/chat/chat_screen.dart';
import 'package:khetify/presentation/screens/weather/weather_screen.dart';
import 'package:khetify/presentation/screens/calendar/calendar_screen.dart';
import 'package:khetify/presentation/screens/crops/crop_recommendation_screen.dart';
import 'package:khetify/presentation/screens/profile/profile_screen.dart';
import 'package:khetify/presentation/screens/scanner/scan_result_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  debugLogDiagnostics: false,
  routes: [
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const OnboardingScreen(),
      ),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const HomeScreen(),
      ),
    ),
    GoRoute(
      path: '/scan',
      name: 'scan',
      builder: (context, state) => const ScannerScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const ScannerScreen(),
        transition: PageTransitionType.fade,
      ),
    ),
    GoRoute(
      path: '/scan/result',
      name: 'scanResult',
      builder: (context, state) => const ScanResultScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const ScanResultScreen(),
      ),
    ),
    GoRoute(
      path: '/chat',
      name: 'chat',
      builder: (context, state) => const ChatScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const ChatScreen(),
      ),
    ),
    GoRoute(
      path: '/calendar',
      name: 'calendar',
      builder: (context, state) => const CalendarScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const CalendarScreen(),
      ),
    ),
    GoRoute(
      path: '/weather',
      name: 'weather',
      builder: (context, state) => const WeatherScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const WeatherScreen(),
      ),
    ),
    GoRoute(
      path: '/crops',
      name: 'crops',
      builder: (context, state) => const CropRecommendationScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const CropRecommendationScreen(),
      ),
    ),
    GoRoute(
      path: '/profile',
      name: 'profile',
      builder: (context, state) => const ProfileScreen(),
      pageBuilder: (context, state) => _buildPageWithTransition(
        context,
        state,
        const ProfileScreen(),
      ),
    ),
  ],
);

enum PageTransitionType { fade, slide, scale, rotate }

CustomTransitionPage _buildPageWithTransition(
  BuildContext context,
  GoRouterState state,
  Widget child, {
  PageTransitionType transition = PageTransitionType.slide,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      switch (transition) {
        case PageTransitionType.fade:
          return FadeTransition(
            opacity: animation.drive(
              CurveTween(curve: Curves.easeInOutCubic),
            ),
            child: child,
          );
        case PageTransitionType.slide:
          return SlideTransition(
            position: animation.drive(
              Tween<Offset>(
                begin: const Offset(0.3, 0),
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: child,
          );
        case PageTransitionType.scale:
          return ScaleTransition(
            scale: animation.drive(
              Tween<double>(begin: 0.9, end: 1.0)
                  .chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: FadeTransition(
              opacity: animation.drive(
                CurveTween(curve: Curves.easeInOutCubic),
              ),
              child: child,
            ),
          );
        case PageTransitionType.rotate:
          return RotationTransition(
            turns: animation.drive(
              Tween<double>(begin: 0.05, end: 0.0)
                  .chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: FadeTransition(
              opacity: animation.drive(
                CurveTween(curve: Curves.easeInOutCubic),
              ),
              child: child,
            ),
          );
      }
    },
    transitionDuration: AppConstants.pageTransition,
    reverseTransitionDuration: AppConstants.pageTransition,
  );
}
