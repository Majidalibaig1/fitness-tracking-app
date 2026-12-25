import 'package:fitness_tracking_app/main.dart';
import 'package:fitness_tracking_app/models.dart';
import 'package:fitness_tracking_app/storage.dart';
import 'package:fitness_tracking_app/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  late FitnessStore store;

  /// Starts the app on a phone-sized screen.
  Future<void> start(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({});
    store = FitnessStore(
      FitnessStorage(),
      clock: () => DateTime(2026, 12, 25, 9),
    );
    await store.load();
    await tester.pumpWidget(FitnessApp(store: store));
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  String caloriesBox(WidgetTester tester) =>
      tester.widget<TextFormField>(field('Calories burned')).controller!.text;

  testWidgets('add, edit, delete and restore a workout', (tester) async {
    await start(tester);
    await tap(tester, find.text('Workouts'));
    await tap(tester, find.text('Add workout'));
    await tester.enterText(field('Duration'), '30');
    await tester.enterText(field('Calories burned'), '150');
    await tap(tester, find.text('Save'));
    expect(find.text('30 min · 150 kcal'), findsOneWidget);

    await tap(tester, find.text('Walking'));
    await tester.enterText(field('Duration'), '45');
    await tap(tester, find.text('Save'));
    expect(find.text('45 min · 150 kcal'), findsOneWidget);

    await tap(tester, find.byTooltip('Delete Walking'));
    expect(store.data.workouts, isEmpty);
    await tap(tester, find.text('Undo'));
    expect(find.text('45 min · 150 kcal'), findsOneWidget);
  });

  testWidgets('the estimate follows the time until the user types a number', (
    tester,
  ) async {
    await start(tester);
    await store.setGoals(const Goals(), 70);
    await tap(tester, find.text('Workout'));
    await tester.enterText(field('Duration'), '60');
    await tester.pump();
    expect(caloriesBox(tester), '266'); // 3.8 x 70 x 1

    await tester.enterText(field('Calories burned'), '300');
    await tester.enterText(field('Duration'), '30');
    await tester.pump();
    expect(caloriesBox(tester), '300');

    await tap(tester, find.text('Use the estimate'));
    expect(caloriesBox(tester), '133');
    await tap(tester, find.text('Save'));
    expect(find.text('30 min · 133 kcal (estimate)'), findsOneWidget);
  });

  testWidgets('food changes the day totals', (tester) async {
    await start(tester);
    await tap(tester, find.text('Food').last);
    await tap(tester, find.text('Add food'));
    await tap(tester, find.text('Save'));
    expect(find.text('Enter what you ate'), findsOneWidget);
    expect(store.data.foods, isEmpty);

    await tester.enterText(field('Food'), 'Biryani');
    await tester.enterText(field('Calories'), '1650');
    await tap(tester, find.text('Save'));
    expect(find.text('Biryani'), findsOneWidget);
    expect(find.text('1,650'), findsNWidgets(2)); // eaten and net

    await tap(tester, find.byTooltip('Previous day'));
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Biryani'), findsNothing);
  });

  testWidgets('goals are saved and shown on the home screen', (tester) async {
    await start(tester);
    await tap(tester, find.text('No goals yet'));
    await tester.enterText(field('Workouts per week'), '0');
    await tap(tester, find.text('Save'));
    expect(find.text('Enter a number from 1 to 100'), findsOneWidget);
    expect(store.data.goals.isEmpty, isTrue);
    await tester.enterText(field('Workouts per week'), '4');
    await tap(tester, find.text('Save'));
    await tap(tester, find.text('Today'));
    expect(find.text('0 of 4 workouts'), findsOneWidget);
  });

  testWidgets('a mistake scrolled out of view still stops the save', (
    tester,
  ) async {
    await start(tester, textScale: 2);
    await tap(tester, find.text('Goals').last);
    await tester.enterText(field('Food limit per day'), '0');
    await tap(tester, find.text('Save'));
    expect(store.data.goals.isEmpty, isTrue);
  });

  testWidgets('tapping a day in the chart shows that day only', (tester) async {
    await start(tester);
    await store.addFood(
      FoodEntry(
        id: 0,
        name: 'Dal',
        calories: 420,
        date: DateTime(2026, 12, 23),
      ),
    );
    await tap(tester, find.text('History'));
    expect(find.text('21 Dec to 27 Dec 2026'), findsOneWidget);
    expect(find.text('Mon 21 Dec 2026'), findsOneWidget);
    expect(find.text('Sat 26 Dec 2026'), findsNothing); // still to come

    await tap(tester, find.byKey(const ValueKey('chart-day-2')));
    expect(find.text('Wed 23 Dec 2026'), findsOneWidget);
    expect(find.text('Mon 21 Dec 2026'), findsNothing);
    expect(find.textContaining('Eaten 420'), findsOneWidget);
  });

  testWidgets('every screen fits a small phone with large text', (
    tester,
  ) async {
    await start(tester, textScale: 2);
    await store.setGoals(
      const Goals(dailyFoodLimit: 2000, weeklyMinutes: 150),
      70,
    );
    await store.addFood(
      FoodEntry(id: 0, name: 'Pizza', calories: 9999, date: store.today),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final icon in [
      Icons.fitness_center,
      Icons.restaurant,
      Icons.bar_chart,
      Icons.flag,
    ]) {
      await tester.tap(find.byIcon(icon));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$icon');
    }
  });
}
