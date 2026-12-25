import 'dart:math';

import 'models.dart';

/// Energy cost of each activity in METs, from the 2024 Adult Compendium of
/// Physical Activities (https://pacompendium.com). The code of each entry is
/// given beside it.
const activityMets = <String, double>{
  'Walking': 3.8, // 17190: 2.8 to 3.4 mph, level, moderate pace
  'Running': 9.3, // 12050: 6 to 6.3 mph
  'Cycling': 7.0, // 01014: general
  'Swimming': 5.8, // 18240: laps, freestyle, slow, recreational
  'Strength training': 3.5, // 02054: multiple exercises, 8-15 reps
  'Circuit training': 5.0, // 02035: moderate effort
  'Elliptical': 5.0, // 02048: moderate effort
  'Yoga': 2.3, // 02175: general
  'Skipping rope': 11.8, // 15551: 100 to 120 skips/min
  'Football': 7.0, // 15610: soccer, casual, general
  'Cricket': 4.8, // 15150: batting, bowling, fielding
  'Badminton': 5.5, // 15030: social singles and doubles
};

/// The type for anything not in [activityMets]. It has no estimate.
const otherActivity = 'Other';

/// Estimated calories burned: MET x body weight (kg) x hours.
///
/// Returns null when there is no MET value for [type].
int? estimateCalories(String type, int minutes, double weightKg) {
  final met = activityMets[type];
  return met == null ? null : (met * weightKg * minutes / 60).round();
}

/// Moves by whole calendar days, which stays correct when clocks change.
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// The Monday of the week containing [day].
DateTime weekStart(DateTime day) => addDays(day, 1 - day.weekday);

class Totals {
  const Totals({
    this.eaten = 0,
    this.burned = 0,
    this.minutes = 0,
    this.workouts = 0,
  });

  final int eaten;
  final int burned;
  final int minutes;
  final int workouts;

  /// Eaten minus burned in logged workouts. Calories the body uses at rest are
  /// not included.
  int get net => eaten - burned;
}

/// Totals from [first] to [last], including both days.
Totals totalsBetween(FitnessData data, DateTime first, DateTime last) {
  bool inRange(DateTime d) => !d.isBefore(first) && !d.isAfter(last);
  final workouts = data.workouts.where((w) => inRange(w.date));
  return Totals(
    eaten: data.foods
        .where((f) => inRange(f.date))
        .fold(0, (sum, f) => sum + f.calories),
    burned: workouts.fold(0, (sum, w) => sum + w.calories),
    minutes: workouts.fold(0, (sum, w) => sum + w.minutes),
    workouts: workouts.length,
  );
}

Totals totalsForDay(FitnessData data, DateTime day) =>
    totalsBetween(data, day, day);

Totals totalsForWeek(FitnessData data, DateTime anyDay) {
  final start = weekStart(anyDay);
  return totalsBetween(data, start, addDays(start, 6));
}

class GoalProgress {
  const GoalProgress({
    required this.label,
    required this.current,
    required this.target,
    required this.unit,
    this.isLimit = false,
  });

  final String label;
  final int current;
  final int target;
  final String unit;

  /// A limit is something to stay under; other goals are something to reach.
  final bool isLimit;

  double get fraction => min(1, current / target);
  bool get isOver => isLimit && current > target;
  bool get isReached => !isLimit && current >= target;
}

/// Progress on [day], and in its week, for every goal that is switched on.
List<GoalProgress> goalProgress(FitnessData data, DateTime day) {
  final today = totalsForDay(data, day);
  final week = totalsForWeek(data, day);
  final goals = data.goals;
  return [
    if (goals.dailyFoodLimit case final target?)
      GoalProgress(
        label: 'Food today',
        current: today.eaten,
        target: target,
        unit: 'kcal',
        isLimit: true,
      ),
    if (goals.dailyBurn case final target?)
      GoalProgress(
        label: 'Burned today',
        current: today.burned,
        target: target,
        unit: 'kcal',
      ),
    if (goals.weeklyMinutes case final target?)
      GoalProgress(
        label: 'Workout minutes this week',
        current: week.minutes,
        target: target,
        unit: 'min',
      ),
    if (goals.weeklyWorkouts case final target?)
      GoalProgress(
        label: 'Workouts this week',
        current: week.workouts,
        target: target,
        unit: target == 1 ? 'workout' : 'workouts',
      ),
  ];
}

/// The top of a chart axis: the first 1, 2, 4, 6, 8 or 10 x 10^n that fits
/// [value]. Its halfway mark is a round number too.
int chartMax(int value) {
  var step = 10;
  while (true) {
    for (final m in const [1, 2, 4, 6, 8]) {
      if (value <= m * step) return m * step;
    }
    step *= 10;
  }
}
