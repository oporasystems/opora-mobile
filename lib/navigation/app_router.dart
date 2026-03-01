import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/history/presentation/history_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/invite/presentation/caregiver_registration_screen.dart';
import '../features/pairing/presentation/pairing_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/setup/presentation/create_account_screen.dart';
import '../features/setup/presentation/login_screen.dart';
import '../features/setup/presentation/setup_screen.dart';
import '../l10n/app_localizations.dart';
import 'auth_notifier.dart';
import 'deep_link_notifier.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

GoRouter buildRouter({
  required AuthNotifier authNotifier,
  required DeepLinkNotifier deepLinkNotifier,
}) {
  return GoRouter(
    initialLocation: '/loading',
    refreshListenable: Listenable.merge([authNotifier, deepLinkNotifier]),
    redirect: (context, state) {
      if (!authNotifier.isInitialized) return '/loading';

      final pending = deepLinkNotifier.pendingLink;
      if (pending != null && pending.path.startsWith('/invite/')) {
        final code = deepLinkNotifier.consume();
        return code; // e.g. /invite/ABC12345
      }

      final loggedIn = authNotifier.isLoggedIn;
      final location = state.uri.path;

      // Leave the loading screen once initialized
      if (location == '/loading') return loggedIn ? '/home' : '/setup';

      final onAuthRoute = location == '/setup' ||
          location == '/login' ||
          location == '/pairing' ||
          location == '/create-account' ||
          location.startsWith('/invite');

      if (!loggedIn && !onAuthRoute) return '/setup';
      if (loggedIn && (location == '/setup' || location == '/login')) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoadingScreen()),
      ),
      GoRoute(
        path: '/setup',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SetupScreen()),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/pairing',
        builder: (context, state) => const PairingScreen(),
      ),
      GoRoute(
        path: '/create-account',
        builder: (context, state) => CreateAccountScreen(
          deviceId: state.uri.queryParameters['deviceId'],
          deviceName: state.uri.queryParameters['deviceName'],
        ),
      ),
      GoRoute(
        path: '/invite/:code',
        builder: (context, state) => CaregiverRegistrationScreen(
          code: state.pathParameters['code']!,
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => _AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HistoryScreen()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
          ),
        ],
      ),
    ],
  );
}

class _AppShell extends StatelessWidget {
  final Widget child;

  const _AppShell({required this.child});

  static int _indexFor(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/history')) return 1;
    if (location.startsWith('/settings')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final index = _indexFor(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) {
          switch (i) {
            case 0:
              context.go('/home');
            case 1:
              context.go('/history');
            case 2:
              context.go('/settings');
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: l10n.tabHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history_outlined),
            activeIcon: const Icon(Icons.history),
            label: l10n.tabHistory,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            activeIcon: const Icon(Icons.settings),
            label: l10n.tabSettings,
          ),
        ],
      ),
    );
  }
}
