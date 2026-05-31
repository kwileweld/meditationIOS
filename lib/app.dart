import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/habits/habit_list_screen.dart';
import 'presentation/screens/habits/add_habit_screen.dart';
import 'presentation/screens/meditation/meditation_select_screen.dart';
import 'presentation/screens/meditation/meditation_player_screen.dart';
import 'presentation/screens/profile_screen.dart';
import 'presentation/screens/settings_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        GoRoute(path: '/habits', builder: (context, state) => const HabitListScreen()),
        GoRoute(path: '/meditate', builder: (context, state) => const MeditationSelectScreen()),
        GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
      ],
    ),
    GoRoute(path: '/add-habit', builder: (context, state) => const AddHabitScreen()),
    GoRoute(
      path: '/meditate/play',
      builder: (context, state) {
        final duration = int.tryParse(state.uri.queryParameters['duration'] ?? '5') ?? 5;
        final sound = state.uri.queryParameters['sound'] ?? 'none';
        return MeditationPlayerScreen(durationMinutes: duration, sound: sound);
      },
    ),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
  ],
);

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final currentIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            type: BottomNavigationBarType.fixed,
            onTap: (index) => _onTap(context, index),
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: AppTheme.primaryDark,
            unselectedItemColor: AppTheme.textSecondary,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined, size: 24),
                activeIcon: Icon(Icons.home_rounded, size: 24),
                label: 'Главная',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.air_rounded, size: 24),
                activeIcon: Icon(Icons.air_rounded, size: 24),
                label: 'Медитации',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.check_circle_outline, size: 24),
                activeIcon: Icon(Icons.check_circle_rounded, size: 24),
                label: 'Привычки',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded, size: 24),
                activeIcon: Icon(Icons.person_rounded, size: 24),
                label: 'Профиль',
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/meditate')) return 1;
    if (location.startsWith('/habits')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0: context.go('/');
      case 1: context.go('/meditate');
      case 2: context.go('/habits');
      case 3: context.go('/profile');
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Ритм',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}