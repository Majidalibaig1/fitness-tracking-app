import 'package:material_ui/material_ui.dart';

import '../calculations.dart';
import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../widgets/common.dart';

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key, required this.store});

  final FitnessStore store;

  @override
  Widget build(BuildContext context) {
    // Newest day first; within a day, the last one added first.
    final workouts = [...store.data.workouts]
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    return AppPage(
      title: 'Workouts',
      fab: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add workout'),
        onPressed: () => openPage(context, WorkoutForm(store: store)),
      ),
      children: [
        if (workouts.isEmpty)
          const EmptyMessage('No workouts yet. Add your first one below.'),
        for (final (i, w) in workouts.indexed) ...[
          if (i == 0 || workouts[i - 1].date != w.date)
            SectionTitle(relativeDate(w.date, store.today)),
          WorkoutCard(store: store, workout: w),
        ],
      ],
    );
  }
}

class WorkoutCard extends StatelessWidget {
  const WorkoutCard({super.key, required this.store, required this.workout});

  final FitnessStore store;
  final Workout workout;

  @override
  Widget build(BuildContext context) => EntryCard(
    title: workout.type,
    subtitle:
        '${number(workout.minutes)} min · ${number(workout.calories)} kcal'
        '${workout.estimated ? ' (estimate)' : ''}',
    onEdit: () => openPage(context, WorkoutForm(store: store, old: workout)),
    onDelete: () {
      store.deleteWorkout(workout.id);
      showUndo(
        context,
        '${workout.type} deleted',
        () => store.addWorkout(workout),
      );
    },
  );
}

/// Adds a workout, or edits [old].
class WorkoutForm extends StatefulWidget {
  const WorkoutForm({super.key, required this.store, this.old});

  final FitnessStore store;
  final Workout? old;

  @override
  State<WorkoutForm> createState() => _WorkoutFormState();
}

class _WorkoutFormState extends State<WorkoutForm> {
  final _formKey = GlobalKey<FormState>();
  late String _type = widget.old?.type ?? activityMets.keys.first;
  late DateTime _date = widget.old?.date ?? widget.store.today;
  late final _minutes = TextEditingController(
    text: widget.old?.minutes.toString(),
  );
  late final _calories = TextEditingController(
    text: widget.old?.calories.toString(),
  );

  // True while the calories box shows the app's estimate. Typing in the box
  // turns it off, so the user's own number is never overwritten.
  late bool _estimated = widget.old?.estimated ?? true;

  double? get _weight => widget.store.data.weightKg;

  @override
  void dispose() {
    _minutes.dispose();
    _calories.dispose();
    super.dispose();
  }

  void _updateEstimate() {
    if (!_estimated) return;
    final minutes = int.tryParse(_minutes.text);
    final weight = _weight;
    final kcal = minutes == null || weight == null
        ? null
        : estimateCalories(_type, minutes, weight);
    _calories.text = kcal?.toString() ?? '';
  }

  String get _caloriesHelp {
    if (!activityMets.containsKey(_type)) {
      return 'There is no estimate for this type. Enter your own number.';
    }
    if (_weight == null) {
      return 'Enter your own number, or add your weight in Goals to get '
          'an estimate.';
    }
    return _estimated
        ? 'Estimated from the activity, time and your weight. '
              'You can change it.'
        : 'Your own number.';
  }

  void _save() {
    final workout = Workout(
      id: widget.old?.id ?? 0,
      type: _type,
      minutes: int.parse(_minutes.text),
      date: _date,
      calories: int.parse(_calories.text),
      estimated: _estimated,
    );
    widget.old == null
        ? widget.store.addWorkout(workout)
        : widget.store.updateWorkout(workout);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: widget.old == null ? 'Add workout' : 'Edit workout',
    formKey: _formKey,
    onSave: _save,
    children: [
      DropdownButtonFormField<String>(
        initialValue: _type,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Type'),
        items: [
          for (final type in [...activityMets.keys, otherActivity])
            DropdownMenuItem(value: type, child: Text(type)),
        ],
        onChanged: (type) => setState(() {
          _type = type!;
          _updateEstimate();
        }),
      ),
      NumberField(
        controller: _minutes,
        label: 'Duration',
        unit: 'min',
        min: 1,
        max: 1440,
        onChanged: (_) => setState(_updateEstimate),
      ),
      NumberField(
        controller: _calories,
        label: 'Calories burned',
        unit: 'kcal',
        min: 0,
        max: 20000,
        helper: _caloriesHelp,
        onChanged: (_) => setState(() => _estimated = false),
      ),
      if (!_estimated && _weight != null && activityMets.containsKey(_type))
        TextButton(
          onPressed: () => setState(() {
            _estimated = true;
            _updateEstimate();
          }),
          child: const Text('Use the estimate'),
        ),
      DateField(
        date: _date,
        today: widget.store.today,
        onChanged: (date) => setState(() => _date = date),
      ),
    ],
  );
}
