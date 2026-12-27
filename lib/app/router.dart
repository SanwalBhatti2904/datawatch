import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/dashboard_screen.dart';
import '../../features/device_info/device_info_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/settings/privacy_policy_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/speed_test/speed_test_history_screen.dart';
import '../../features/speed_test/speed_test_screen.dart';
import '../../features/usage/usage_screen.dart';

/// App router (DESIGN_SPEC §5): five bottom-nav sections plus a few
/// pushed sub-routes.
final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/speed-test',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SpeedTestScreen()),
            routes: [
              GoRoute(
                path: 'history',
                builder: (_, __) => const SpeedTestHistoryScreen(),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/usage',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: UsageScreen()),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/reports',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: ReportsScreen()),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/settings',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SettingsScreen()),
            routes: [
              GoRoute(
                path: 'privacy',
                builder: (_, __) => const PrivacyPolicyScreen(),
              ),
              GoRoute(
                path: 'device',
                builder: (_, __) => const DeviceInfoScreen(),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);

/// Bottom navigation shell (DESIGN_SPEC §5). StatefulShellRoute keeps
/// each tab's state alive while switching.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _tabs = [
    (Icons.home_outlined, Icons.home, 'Home', 0),
    (Icons.speed_outlined, Icons.speed, 'Speed', 1),
    (Icons.data_usage_outlined, Icons.data_usage, 'Usage', 2),
    (Icons.assessment_outlined, Icons.assessment, 'Reports', 3),
    (Icons.settings_outlined, Icons.settings, 'Settings', 4),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) =>
            navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex),
        destinations: [
          for (final (inactive, active, label, _) in _tabs)
            NavigationDestination(
              icon: Icon(inactive),
              selectedIcon: Icon(active),
              label: label,
            ),
        ],
      ),
    );
  }
}
