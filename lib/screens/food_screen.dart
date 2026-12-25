import 'package:material_ui/material_ui.dart';

import '../calculations.dart';
import '../format.dart';
import '../models.dart';
import '../store.dart';
import '../widgets/common.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key, required this.store});

  final FitnessStore store;

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  // Null means today, so the page moves on by itself at midnight.
  DateTime? _chosen;

  void _show(DateTime day) =>
      setState(() => _chosen = day == widget.store.today ? null : day);

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final day = _chosen ?? store.today;
    final foods = store.data.foods.where((f) => f.date == day).toList();
    return AppPage(
      title: 'Food',
      fab: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add food'),
        onPressed: () => openPage(context, FoodForm(store: store, date: day)),
      ),
      children: [
        PeriodPicker(
          label: relativeDate(day, store.today),
          unit: 'day',
          onPrevious: () => _show(addDays(day, -1)),
          onNext: day.isBefore(store.today)
              ? () => _show(addDays(day, 1))
              : null,
        ),
        const SizedBox(height: 8),
        CalorieSummary(totalsForDay(store.data, day)),
        if (foods.isEmpty) const EmptyMessage('No food logged for this day.'),
        for (final f in foods)
          EntryCard(
            title: f.name,
            subtitle: '${number(f.calories)} kcal',
            onEdit: () =>
                openPage(context, FoodForm(store: store, date: day, old: f)),
            onDelete: () {
              store.deleteFood(f.id);
              showUndo(context, '${f.name} deleted', () => store.addFood(f));
            },
          ),
      ],
    );
  }
}

/// Adds a food entry on [date], or edits [old].
class FoodForm extends StatefulWidget {
  const FoodForm({
    super.key,
    required this.store,
    required this.date,
    this.old,
  });

  final FitnessStore store;
  final DateTime date;
  final FoodEntry? old;

  @override
  State<FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends State<FoodForm> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _date = widget.date;
  late final _name = TextEditingController(text: widget.old?.name);
  late final _calories = TextEditingController(
    text: widget.old?.calories.toString(),
  );

  @override
  void dispose() {
    _name.dispose();
    _calories.dispose();
    super.dispose();
  }

  void _save() {
    final food = FoodEntry(
      id: widget.old?.id ?? 0,
      name: _name.text.trim(),
      calories: int.parse(_calories.text),
      date: _date,
    );
    widget.old == null
        ? widget.store.addFood(food)
        : widget.store.updateFood(food);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: widget.old == null ? 'Add food' : 'Edit food',
    formKey: _formKey,
    onSave: _save,
    children: [
      TextFormField(
        controller: _name,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Food', counterText: ''),
        validator: (text) => text!.trim().isEmpty ? 'Enter what you ate' : null,
      ),
      NumberField(
        controller: _calories,
        label: 'Calories',
        unit: 'kcal',
        min: 0,
        max: 20000,
        helper: 'For example, from the packet.',
      ),
      DateField(
        date: _date,
        today: widget.store.today,
        onChanged: (date) => setState(() => _date = date),
      ),
    ],
  );
}
