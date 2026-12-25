import 'dart:math';

import 'package:flutter/foundation.dart';

import 'models.dart';
import 'storage.dart';

/// Holds the data on screen and saves every change.
class FitnessStore extends ChangeNotifier {
  FitnessStore(this._storage, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FitnessStorage _storage;
  final DateTime Function() _clock;

  FitnessData _data = const FitnessData();
  FitnessData get data => _data;

  /// A problem the user should know about, or null.
  String? get problem => _problem;
  String? _problem;

  DateTime get today => dayOf(_clock());

  // Saves run one after another, so an older one can't finish last.
  Future<void> _lastSave = Future.value();

  Future<void> load() async {
    final result = await _storage.load();
    _data = result.data;
    if (result.recovered) {
      _problem =
          'Your saved data could not be read, so the app started empty. '
          'A copy of the old data was kept on this device.';
    }
    notifyListeners();
  }

  int get _nextId =>
      [
        0,
        ..._data.workouts.map((w) => w.id),
        ..._data.foods.map((f) => f.id),
      ].reduce(max) +
      1;

  Future<void> addWorkout(Workout w) =>
      _change(_data.copyWith(workouts: [..._data.workouts, w.withId(_nextId)]));

  Future<void> updateWorkout(Workout w) => _change(
    _data.copyWith(
      workouts: [for (final old in _data.workouts) old.id == w.id ? w : old],
    ),
  );

  Future<void> deleteWorkout(int id) => _change(
    _data.copyWith(workouts: _data.workouts.where((w) => w.id != id).toList()),
  );

  Future<void> addFood(FoodEntry f) =>
      _change(_data.copyWith(foods: [..._data.foods, f.withId(_nextId)]));

  Future<void> updateFood(FoodEntry f) => _change(
    _data.copyWith(
      foods: [for (final old in _data.foods) old.id == f.id ? f : old],
    ),
  );

  Future<void> deleteFood(int id) => _change(
    _data.copyWith(foods: _data.foods.where((f) => f.id != id).toList()),
  );

  Future<void> setGoals(Goals goals, double? weightKg) => _change(
    FitnessData(
      workouts: _data.workouts,
      foods: _data.foods,
      goals: goals,
      weightKg: weightKg,
    ),
  );

  void dismissProblem() {
    _problem = null;
    notifyListeners();
  }

  Future<void> _change(FitnessData data) {
    _data = data;
    notifyListeners();
    return _lastSave = _lastSave.then((_) async {
      try {
        await _storage.save(data);
      } on Object {
        _problem = 'Your last change could not be saved on this device.';
        notifyListeners();
      }
    });
  }
}
