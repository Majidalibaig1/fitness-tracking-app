import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../widgets/common.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, required this.store});

  final FitnessStore store;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _goals = widget.store.data.goals;
  late final _foodLimit = _controller(_goals.dailyFoodLimit);
  late final _burn = _controller(_goals.dailyBurn);
  late final _minutes = _controller(_goals.weeklyMinutes);
  late final _workouts = _controller(_goals.weeklyWorkouts);
  late final _weight = _controller(widget.store.data.weightKg);

  static TextEditingController _controller(num? value) => TextEditingController(
    text: value == null
        ? ''
        : (value == value.roundToDouble() ? value.round() : value).toString(),
  );

  @override
  void dispose() {
    for (final c in [_foodLimit, _burn, _minutes, _workouts, _weight]) {
      c.dispose();
    }
    super.dispose();
  }

  double? get _weightValue =>
      double.tryParse(_weight.text.replaceAll(',', '.'));

  void _save() {
    widget.store.setGoals(
      Goals(
        dailyFoodLimit: int.tryParse(_foodLimit.text),
        dailyBurn: int.tryParse(_burn.text),
        weeklyMinutes: int.tryParse(_minutes.text),
        weeklyWorkouts: int.tryParse(_workouts.text),
      ),
      _weightValue,
    );
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('Goals saved')));
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: 'Goals',
    formKey: _formKey,
    onSave: _save,
    children: [
      const Text('Leave a box empty to switch that goal off.'),
      NumberField(
        controller: _foodLimit,
        label: 'Food limit per day',
        unit: 'kcal',
        min: 1,
        max: 20000,
        optional: true,
      ),
      NumberField(
        controller: _burn,
        label: 'Calories burned per day',
        unit: 'kcal',
        min: 1,
        max: 20000,
        optional: true,
      ),
      NumberField(
        controller: _minutes,
        label: 'Workout minutes per week',
        unit: 'min',
        min: 1,
        max: 10080,
        optional: true,
      ),
      NumberField(
        controller: _workouts,
        label: 'Workouts per week',
        unit: 'workouts',
        min: 1,
        max: 100,
        optional: true,
      ),
      const Divider(),
      TextFormField(
        controller: _weight,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
          LengthLimitingTextInputFormatter(6),
        ],
        decoration: const InputDecoration(
          labelText: 'Your weight (optional)',
          suffixText: 'kg',
          helperText:
              'Used only to estimate calories burned. It stays on this '
              'device. Workouts already saved are not changed.',
          helperMaxLines: 3,
        ),
        validator: (text) {
          if (text!.isEmpty) return null;
          final value = _weightValue;
          return value == null || value < 20 || value > 400
              ? 'Enter a weight from 20 to 400 kg'
              : null;
        },
      ),
    ],
  );
}
