import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/more_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/shopping_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SimmerlyApp());
}

class SimmerlyApp extends StatefulWidget {
  const SimmerlyApp({super.key, this.state});

  /// Injectable for widget tests.
  final AppState? state;

  @override
  State<SimmerlyApp> createState() => _SimmerlyAppState();
}

class _SimmerlyAppState extends State<SimmerlyApp> {
  late final AppState _state = widget.state ?? AppState();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChanged);
    if (!_state.loaded) _state.load();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simmerly',
      debugShowCheckedModeBanner: false,
      theme: simmerTheme(dark: false),
      darkTheme: simmerTheme(dark: true),
      themeMode: _state.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: !_state.loaded
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : Scaffold(
              body: IndexedStack(
                index: _tab,
                children: [
                  HomeScreen(state: _state),
                  PlannerScreen(state: _state),
                  ShoppingScreen(state: _state),
                  MoreScreen(state: _state),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book),
                    label: 'Recipes',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.calendar_month_outlined),
                    selectedIcon: Icon(Icons.calendar_month),
                    label: 'Plan',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.shopping_basket_outlined),
                    selectedIcon: Icon(Icons.shopping_basket),
                    label: 'Shopping',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.kitchen_outlined),
                    selectedIcon: Icon(Icons.kitchen),
                    label: 'Kitchen',
                  ),
                ],
              ),
            ),
    );
  }
}
