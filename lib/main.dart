import 'package:material_ui/material_ui.dart';

import 'screens/food_screen.dart';
import 'screens/goals_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/workouts_screen.dart';
import 'storage.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = FitnessStore(FitnessStorage());
  await store.load();
  runApp(FitnessApp(store: store));
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key, required this.store});

  final FitnessStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Fitness Tracker',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: AppShell(store: store),
  );
}

ThemeData _theme(Brightness brightness) {
  final light = brightness == Brightness.light;
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF257DE0),
      brightness: brightness,
    ),
    scaffoldBackgroundColor: light
        ? const Color(0xFFF3F5F8)
        : const Color(0xFF101113),
    cardTheme: CardThemeData(
      color: light ? Colors.white : const Color(0xFF191919),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      border: OutlineInputBorder(),
    ),
  );
}

/// The five main screens and the bar that switches between them.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final FitnessStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final AppLifecycleListener _lifecycle;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // The date may have changed while the app was in the background.
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Column(
        children: [
          if (store.problem case final problem?)
            MaterialBanner(
              content: SafeArea(bottom: false, child: Text(problem)),
              leading: const Icon(Icons.warning_amber),
              actions: [
                TextButton(
                  onPressed: store.dismissProblem,
                  child: const Text('OK'),
                ),
              ],
            ),
          Expanded(
            child: Scaffold(
              body: switch (_tab) {
                0 => HomeScreen(
                  store: store,
                  openGoals: () => setState(() => _tab = 4),
                ),
                1 => WorkoutsScreen(store: store),
                2 => FoodScreen(store: store),
                3 => HistoryScreen(store: store),
                _ => GoalsScreen(store: store),
              },
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.today),
                    label: 'Today',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.fitness_center),
                    label: 'Workouts',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.restaurant),
                    label: 'Food',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bar_chart),
                    label: 'History',
                  ),
                  NavigationDestination(icon: Icon(Icons.flag), label: 'Goals'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
