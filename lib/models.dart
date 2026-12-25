/// A calendar day with no time part.
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Days are saved as `2026-12-25`, so a time zone change can't move them.
String dayToJson(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime dayFromJson(Object? value) => dayOf(DateTime.parse(value as String));

class Workout {
  const Workout({
    required this.id,
    required this.type,
    required this.minutes,
    required this.date,
    required this.calories,
    this.estimated = false,
  });

  final int id;
  final String type;
  final int minutes;
  final DateTime date;
  final int calories;

  /// True when the app worked out [calories]; false when the user typed them.
  final bool estimated;

  Workout withId(int id) => Workout(
    id: id,
    type: type,
    minutes: minutes,
    date: date,
    calories: calories,
    estimated: estimated,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'minutes': minutes,
    'date': dayToJson(date),
    'calories': calories,
    'estimated': estimated,
  };

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
    id: json['id'] as int,
    type: json['type'] as String,
    minutes: json['minutes'] as int,
    date: dayFromJson(json['date']),
    calories: json['calories'] as int,
    estimated: json['estimated'] as bool,
  );
}

class FoodEntry {
  const FoodEntry({
    required this.id,
    required this.name,
    required this.calories,
    required this.date,
  });

  final int id;
  final String name;
  final int calories;
  final DateTime date;

  FoodEntry withId(int id) =>
      FoodEntry(id: id, name: name, calories: calories, date: date);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'calories': calories,
    'date': dayToJson(date),
  };

  factory FoodEntry.fromJson(Map<String, dynamic> json) => FoodEntry(
    id: json['id'] as int,
    name: json['name'] as String,
    calories: json['calories'] as int,
    date: dayFromJson(json['date']),
  );
}

/// The user's targets. A goal that is null is switched off.
class Goals {
  const Goals({
    this.dailyFoodLimit,
    this.dailyBurn,
    this.weeklyMinutes,
    this.weeklyWorkouts,
  });

  final int? dailyFoodLimit;
  final int? dailyBurn;
  final int? weeklyMinutes;
  final int? weeklyWorkouts;

  bool get isEmpty =>
      dailyFoodLimit == null &&
      dailyBurn == null &&
      weeklyMinutes == null &&
      weeklyWorkouts == null;

  Map<String, Object?> toJson() => {
    'dailyFoodLimit': dailyFoodLimit,
    'dailyBurn': dailyBurn,
    'weeklyMinutes': weeklyMinutes,
    'weeklyWorkouts': weeklyWorkouts,
  };

  factory Goals.fromJson(Map<String, dynamic> json) => Goals(
    dailyFoodLimit: json['dailyFoodLimit'] as int?,
    dailyBurn: json['dailyBurn'] as int?,
    weeklyMinutes: json['weeklyMinutes'] as int?,
    weeklyWorkouts: json['weeklyWorkouts'] as int?,
  );
}

/// Everything the app saves.
class FitnessData {
  const FitnessData({
    this.workouts = const [],
    this.foods = const [],
    this.goals = const Goals(),
    this.weightKg,
  });

  static const version = 1;

  final List<Workout> workouts;
  final List<FoodEntry> foods;
  final Goals goals;
  final double? weightKg;

  FitnessData copyWith({List<Workout>? workouts, List<FoodEntry>? foods}) =>
      FitnessData(
        workouts: workouts ?? this.workouts,
        foods: foods ?? this.foods,
        goals: goals,
        weightKg: weightKg,
      );

  Map<String, Object?> toJson() => {
    'version': version,
    'workouts': [for (final w in workouts) w.toJson()],
    'foods': [for (final f in foods) f.toJson()],
    'goals': goals.toJson(),
    'weightKg': weightKg,
  };

  factory FitnessData.fromJson(Map<String, dynamic> json) {
    if (json['version'] != version) {
      throw FormatException('Unknown data version ${json['version']}');
    }
    return FitnessData(
      workouts: [
        for (final w in json['workouts'] as List)
          Workout.fromJson(w as Map<String, dynamic>),
      ],
      foods: [
        for (final f in json['foods'] as List)
          FoodEntry.fromJson(f as Map<String, dynamic>),
      ],
      goals: Goals.fromJson(json['goals'] as Map<String, dynamic>),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
    );
  }
}
