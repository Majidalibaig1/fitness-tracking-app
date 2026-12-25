import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Keeps the user's data on the device as one JSON text. No network is used.
class FitnessStorage {
  static const dataKey = 'fitness_data';
  static const backupKey = 'fitness_data_unreadable';

  /// Reads the saved data. [recovered] is true when it could not be read; the
  /// damaged text is then kept under [backupKey] and the app starts empty.
  Future<({FitnessData data, bool recovered})> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(dataKey);
    if (text == null) return (data: const FitnessData(), recovered: false);
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return (data: FitnessData.fromJson(json), recovered: false);
    } on Object {
      await prefs.setString(backupKey, text);
      return (data: const FitnessData(), recovered: true);
    }
  }

  Future<void> save(FitnessData data) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(dataKey, jsonEncode(data.toJson()))) {
      throw StateError('The device refused to save the data');
    }
  }
}
