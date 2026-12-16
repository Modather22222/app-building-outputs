import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/standings_screen.dart';
import 'screens/teams_screen.dart';
import 'theme.dart';

void main() {
  runApp(const MatchesApp());
}

class MatchesApp extends StatefulWidget {
  const MatchesApp({super.key});

  @override
  State<MatchesApp> createState() => _MatchesAppState();
}

class _MatchesAppState extends State<MatchesApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: MaterialApp(
        title: 'تطبيق مباريات',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const AppShell(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _select(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final pages = <Widget>[
      const HomeScreen(),
      const StandingsScreen(),
      const TeamsScreen(),
      FavoritesScreen(onExplore: () => _select(0)),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.sports_soccer_outlined),
            selectedIcon: Icon(Icons.sports_soccer_rounded),
            label: 'الرئيسية',
          ),
          const NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard_rounded),
            label: 'الترتيب',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'الفرق',
          ),
          NavigationDestination(
            icon: _FavoritesIcon(count: state.favoriteCount, selected: false),
            selectedIcon:
                _FavoritesIcon(count: state.favoriteCount, selected: true),
            label: 'المفضلة',
          ),
        ],
      ),
    );
  }
}

class _FavoritesIcon extends StatelessWidget {
  const _FavoritesIcon({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count', textScaler: TextScaler.noScaling),
      child: Icon(
        selected ? Icons.star_rounded : Icons.star_outline_rounded,
      ),
    );
  }
}
