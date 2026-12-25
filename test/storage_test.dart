import 'dart:convert';

import 'package:fitness_tracking_app/models.dart';
import 'package:fitness_tracking_app/storage.dart';
import 'package:fitness_tracking_app/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FailingStorage extends FitnessStorage {
  @override
  Future<void> save(FitnessData data) async => throw StateError('disk full');
}

void main() {
  final day = DateTime(2026, 12, 25);
  final run = Workout(
    id: 0,
    type: 'Running',
    minutes: 30,
    date: day,
    calories: 326,
    estimated: true,
  );
  final rice = FoodEntry(id: 0, name: 'Rice 🍚', calories: 400, date: day);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// Opens the app's data again, as after a restart.
  Future<FitnessStore> open() async {
    final store = FitnessStore(FitnessStorage(), clock: () => day);
    await store.load();
    return store;
  }

  test('a new user starts empty', () async {
    final store = await open();
    expect(store.data.workouts, isEmpty);
    expect(store.data.foods, isEmpty);
    expect(store.data.goals.isEmpty, isTrue);
    expect(store.problem, isNull);
  });

  test('every field survives a restart', () async {
    final store = await open();
    await store.addWorkout(run);
    await store.addFood(rice);
    await store.setGoals(
      const Goals(
        dailyFoodLimit: 2000,
        dailyBurn: 300,
        weeklyMinutes: 150,
        weeklyWorkouts: 4,
      ),
      70.5,
    );

    final reopened = await open();
    expect(jsonEncode(reopened.data.toJson()), jsonEncode(store.data.toJson()));
    final w = reopened.data.workouts.single;
    expect((w.type, w.minutes, w.date), ('Running', 30, day));
    expect((w.calories, w.estimated), (326, true));
    expect(reopened.data.foods.single.name, 'Rice 🍚');
    expect(reopened.data.goals.weeklyMinutes, 150);
    expect(reopened.data.weightKg, 70.5);
  });

  test('edits and deletes change only the chosen entry', () async {
    final store = await open();
    await store.addWorkout(run);
    await store.addWorkout(run);
    await store.addFood(rice);
    await store.addFood(rice);
    final [w1, w2] = store.data.workouts;
    final [f1, f2] = store.data.foods;
    expect({w1.id, w2.id, f1.id, f2.id}, hasLength(4));

    await store.updateWorkout(
      Workout(id: w1.id, type: 'Yoga', minutes: 45, date: day, calories: 90),
    );
    await store.deleteWorkout(w2.id);
    await store.updateFood(
      FoodEntry(id: f2.id, name: 'Dal', calories: 250, date: day),
    );
    await store.deleteFood(f1.id);

    final reopened = await open();
    expect(reopened.data.workouts.single.type, 'Yoga');
    expect(reopened.data.foods.single.name, 'Dal');
  });

  test('goals and weight can be switched off again', () async {
    final store = await open();
    await store.setGoals(const Goals(dailyBurn: 300), 70);
    await store.setGoals(const Goals(), null);
    final reopened = await open();
    expect(reopened.data.goals.isEmpty, isTrue);
    expect(reopened.data.weightKg, isNull);
  });

  test('changes made in a hurry are all saved', () async {
    final store = await open();
    await Future.wait([for (var i = 0; i < 20; i++) store.addFood(rice)]);
    expect((await open()).data.foods, hasLength(20));
  });

  for (final (name, text) in [
    ('broken', '{"version": 1, "workouts": ['),
    ('incomplete', '{"version": 1}'),
    ('from an unknown version', '{"version": 99}'),
  ]) {
    test('data that is $name is reported and kept', () async {
      SharedPreferences.setMockInitialValues({FitnessStorage.dataKey: text});
      final store = await open();
      expect(store.data.workouts, isEmpty);
      expect(store.problem, contains('could not be read'));

      await store.addFood(rice);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(FitnessStorage.backupKey), text);
    });
  }

  test('a failed save is reported', () async {
    final store = FitnessStore(FailingStorage());
    await store.addFood(rice);
    expect(store.problem, contains('could not be saved'));
  });
}
