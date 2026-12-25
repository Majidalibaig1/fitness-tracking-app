import 'package:fitness_tracking_app/calculations.dart';
import 'package:fitness_tracking_app/format.dart';
import 'package:fitness_tracking_app/models.dart';
import 'package:flutter_test/flutter_test.dart';

Workout workout(DateTime date, {int minutes = 30, int calories = 200}) =>
    Workout(
      id: 0,
      type: 'Running',
      minutes: minutes,
      date: date,
      calories: calories,
    );

FoodEntry food(DateTime date, int calories) =>
    FoodEntry(id: 0, name: 'Rice', calories: calories, date: date);

void main() {
  final friday = DateTime(2026, 12, 25);
  final monday = DateTime(2026, 12, 21);
  final sunday = DateTime(2026, 12, 27);

  group('calorie estimate', () {
    test('is MET x weight x hours', () {
      expect(estimateCalories('Running', 60, 70), 651); // 9.3 x 70
      expect(estimateCalories('Walking', 30, 80), 152); // 3.8 x 80 x 0.5
    });

    test('is not offered for an activity without a MET value', () {
      expect(estimateCalories(otherActivity, 30, 70), isNull);
    });
  });

  group('dates', () {
    test('weeks run from Monday to Sunday', () {
      expect(weekStart(monday), monday);
      expect(weekStart(friday), monday);
      expect(weekStart(sunday), monday);
    });

    test('a week can cross into a new year', () {
      expect(weekStart(DateTime(2027, 1, 2)), DateTime(2026, 12, 28));
      expect(addDays(DateTime(2026, 12, 31), 1), DateTime(2027));
    });

    test('adding days always lands on midnight', () {
      var day = DateTime(2026);
      for (var i = 0; i < 365; i++) {
        day = addDays(day, 1);
        expect(day.hour, 0);
      }
      expect(day, DateTime(2027));
    });
  });

  group('totals', () {
    final data = FitnessData(
      workouts: [
        workout(addDays(monday, -1), minutes: 99),
        workout(monday, minutes: 20, calories: 100),
        workout(friday, minutes: 40, calories: 350),
        workout(sunday, minutes: 10, calories: 50),
        workout(addDays(sunday, 1), minutes: 99),
      ],
      foods: [
        food(addDays(friday, -1), 999),
        food(friday, 500),
        food(friday, 700),
      ],
    );

    test('for a day count only that day', () {
      final t = totalsForDay(data, friday);
      expect((t.eaten, t.burned, t.net), (1200, 350, 850));
      expect((t.minutes, t.workouts), (40, 1));
    });

    test('for a week include Monday and Sunday but not the days around', () {
      final t = totalsForWeek(data, friday);
      expect((t.workouts, t.minutes, t.burned), (3, 70, 500));
      expect(t.eaten, 2199);
    });

    test('are zero with no entries, and net can be negative', () {
      expect(totalsForDay(const FitnessData(), friday).net, 0);
      expect(totalsForDay(data, monday).net, -100);
    });
  });

  group('goals', () {
    test('only goals that are switched on are shown', () {
      expect(goalProgress(const FitnessData(), friday), isEmpty);
      const data = FitnessData(goals: Goals(weeklyWorkouts: 3));
      expect(goalProgress(data, friday).single.label, 'Workouts this week');
    });

    test('daily goals use the day and weekly goals use the week', () {
      final data = FitnessData(
        workouts: [workout(monday), workout(friday)],
        foods: [food(monday, 900), food(friday, 400)],
        goals: const Goals(
          dailyFoodLimit: 2000,
          dailyBurn: 400,
          weeklyMinutes: 60,
          weeklyWorkouts: 4,
        ),
      );
      final p = goalProgress(data, friday);
      expect(p.map((g) => g.current), [400, 200, 60, 2]);
      expect(p.map((g) => g.fraction), [0.2, 0.5, 1, 0.5]);
      expect(p.map((g) => g.isReached), [false, false, true, false]);
    });

    test('a food limit is passed only when it is exceeded', () {
      GoalProgress eat(int kcal) => goalProgress(
        FitnessData(
          foods: [food(friday, kcal)],
          goals: const Goals(dailyFoodLimit: 2000),
        ),
        friday,
      ).single;
      expect(eat(2000).isOver, isFalse);
      expect(eat(2001).isOver, isTrue);
      expect(eat(5000).fraction, 1);
      expect(eat(2001).isReached, isFalse);
    });
  });

  test('the chart axis always fits the largest value', () {
    expect([0, 10, 11, 350, 2000, 2001].map(chartMax), [
      10, 10, 20, 400, 2000, 4000, //
    ]);
  });

  test('numbers and dates are easy to read', () {
    expect([0, 999, 1234, -1234567].map(number), [
      '0', '999', '1,234', '\u22121,234,567', //
    ]);
    expect(plural(1, 'workout'), '1 workout');
    expect(relativeDate(friday, friday), 'Today');
    expect(relativeDate(monday, friday), 'Mon 21 Dec 2026');
  });
}
