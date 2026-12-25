import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../calculations.dart';
import '../format.dart';
import '../models.dart';

/// A scrolling page with a title. Content stays readable on wide screens.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.fab,
  });

  final String title;
  final List<Widget> children;
  final Widget? fab;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    floatingActionButton: fab,
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          // Everything is built at once: a form must check its fields even when
          // they are scrolled out of view.
          child: SingleChildScrollView(
            // Room at the bottom so the add button never covers the last row.
            padding: EdgeInsets.fromLTRB(16, 8, 16, fab == null ? 16 : 88),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class EmptyMessage extends StatelessWidget {
  const EmptyMessage(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

/// Eaten, burned and net calories side by side.
class CalorieSummary extends StatelessWidget {
  const CalorieSummary(this.totals, {super.key});

  final Totals totals;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _stat(context, 'Eaten', totals.eaten),
          _stat(context, 'Burned', totals.burned),
          _stat(context, 'Net', totals.net),
        ],
      ),
    ),
  );

  Widget _stat(BuildContext context, String label, int value) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            Text(label, style: text.labelLarge),
            FittedBox(child: Text(number(value), style: text.headlineMedium)),
            Text('kcal', style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class GoalCard extends StatelessWidget {
  const GoalCard(this.goal, {super.key});

  final GoalProgress goal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final left = goal.target - goal.current;
    final (icon, status) = switch (goal) {
      GoalProgress(isOver: true) => (
        Icons.warning_amber,
        '${number(-left)} ${goal.unit} over the limit',
      ),
      GoalProgress(isReached: true) => (Icons.check_circle, 'Goal reached'),
      _ => (null, '${number(left)} left'),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(goal.label, style: Theme.of(context).textTheme.titleSmall),
              LinearProgressIndicator(
                value: goal.fraction,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: goal.isOver ? colors.error : colors.primary,
              ),
              Wrap(
                spacing: 12,
                children: [
                  Text(
                    '${number(goal.current)} of ${number(goal.target)} '
                    '${goal.unit}',
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      if (icon != null)
                        Icon(
                          icon,
                          size: 18,
                          color: goal.isOver ? colors.error : colors.primary,
                        ),
                      Flexible(child: Text(status)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One saved entry: tap to edit, or use the bin to delete.
class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onEdit,
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        tooltip: 'Delete $title',
        onPressed: onDelete,
      ),
    ),
  );
}

void showUndo(BuildContext context, String message, VoidCallback onUndo) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: onUndo),
      ),
    );
}

/// Arrows either side of a day or week. A null callback disables its arrow.
class PeriodPicker extends StatelessWidget {
  const PeriodPicker({
    super.key,
    required this.label,
    required this.unit,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final String unit;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        icon: const Icon(Icons.chevron_left),
        tooltip: 'Previous $unit',
        onPressed: onPrevious,
      ),
      Expanded(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      IconButton(
        icon: const Icon(Icons.chevron_right),
        tooltip: 'Next $unit',
        onPressed: onNext,
      ),
    ],
  );
}

/// Opens the calendar when tapped. Future days can't be chosen.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.date,
    required this.today,
    required this.onChanged,
  });

  final DateTime date;
  final DateTime today;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: const Icon(Icons.calendar_today),
    label: Text('Date: ${relativeDate(date, today)}'),
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
    onPressed: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: date,
        firstDate: DateTime(2000),
        lastDate: date.isAfter(today) ? date : today,
      );
      if (picked != null) onChanged(dayOf(picked));
    },
  );
}

/// A whole-number box that only accepts [min] to [max].
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    required this.unit,
    required this.min,
    required this.max,
    this.optional = false,
    this.helper,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String unit;
  final int min;
  final int max;
  final bool optional;
  final String? helper;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(6),
    ],
    decoration: InputDecoration(
      labelText: label,
      suffixText: unit,
      helperText: helper,
      helperMaxLines: 3,
    ),
    onChanged: onChanged,
    validator: (text) {
      if (optional && text!.isEmpty) return null;
      final value = int.tryParse(text!);
      return value == null || value < min || value > max
          ? 'Enter a number from ${number(min)} to ${number(max)}'
          : null;
    },
  );
}

/// The page that a form is shown on.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.onSave,
    required this.children,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSave;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: AppPage(
      title: title,
      children: [
        for (final child in children)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: child,
          ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) onSave();
          },
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

void openPage(BuildContext context, Widget page) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => page));
