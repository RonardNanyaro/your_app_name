// lib/app/router/app_router.dart
import 'package:go_router/go_router.dart';
import '../../features/bluetooth/presentation/screens/beacon_scan_screen.dart';
import '../../features/navigation/presentation/screens/main_navigation_screen.dart';
import '../../features/attendance/presentation/screens/history_screen.dart';
import '../../features/leave/presentation/screens/leave_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/verification/selfie/screens/selfie_screen.dart';
import '../../features/verification/fingerprint/screens/fingerprint_screen.dart';

class AppRouter {
  static const String login = '/';
  static const String beacon = '/beacon';
  static const String main = '/main';
  static const String history = '/history';
  static const String leave = '/leave';
  static const String selfie = '/selfie';
  static const String fingerprint = '/fingerprint';
  
  final GoRouter router = GoRouter(
    initialLocation: login,
    routes: [
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: beacon,
        name: 'beacon',
        builder: (context, state) => const BeaconScanScreen(),
      ),
      GoRoute(
        path: main,
        name: 'main',
        builder: (context, state) => const MainNavigationScreen(),
      ),
      GoRoute(
        path: history,
        name: 'history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: leave,
        name: 'leave',
        builder: (context, state) => const LeaveScreen(),
      ),
      GoRoute(
        path: selfie,
        name: 'selfie',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return SelfieScreen(
            purpose: args['purpose'] ?? 'check_in',
            beaconId: args['beacon_id'],
          );
        },
      ),
      GoRoute(
        path: fingerprint,
        name: 'fingerprint',
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>? ?? {};
          return FingerprintScreen(
            purpose: args['purpose'] ?? 'check_in',
            beaconId: args['beacon_id'],
          );
        },
      ),
    ],
  );
}