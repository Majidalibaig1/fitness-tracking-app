import 'package:material_ui/material_ui.dart';

import '../calculations.dart';
import '../format.dart';
import '../store.dart';
import '../widgets/common.dart';
import '../widgets/week_chart.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.store});

  final FitnessStore store;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _weeksBack = 0;
  int? _selected;
  bool _showMinutes = false;

  void _move(int weeks) => setState(() {
    _weeksBack += weeks;
    _selected = null;
  });

  @override
  Widget build(BuildContext context) {
    final data = widget.store.data;
    final today = widget.store.today;
    final start = addDays(weekStart(today), -7 * _weeksBack);
    final dates = [for (var i = 0; i < 7; i++) addDays(start, i)];
    final days = [for (final date in dates) totalsForDay(data, date)];
    final week = totalsForWeek(data, start);

    return AppPage(
      title: 'History',
      children: [
        PeriodPicker(
          label:
              '${shortDate(start)} to ${shortDate(dates.last)} ${dates.last.year}',
          unit: 'week',
          onPrevious: () => _move(1),
          onNext: _weeksBack > 0 ? () => _move(-1) : null,
        ),
        const SizedBox(height: 8),
        CalorieSummary(week),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            '${plural(week.workouts, 'workout')}, '
            '${number(week.minutes)} min this week',
            textAlign: TextAlign.center,
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Calories')),
                    ButtonSegment(value: true, label: Text('Minutes')),
                  ],
                  selected: {_showMinutes},
                  onSelectionChanged: (s) =>
                      setState(() => _showMinutes = s.single),
                ),
                const SizedBox(height: 16),
                WeekChart(
                  unit: _showMinutes ? 'min' : 'kcal',
                  selected: _selected,
                  onSelect: (day) =>
                      setState(() => _selected = _selected == day ? null : day),
                  series: _showMinutes
                      ? [
                          (
                            name: 'Workouts',
                            values: [for (final d in days) d.minutes],
                          ),
                        ]
                      : [
                          (
                            name: 'Eaten',
                            values: [for (final d in days) d.eaten],
                          ),
                          (
                            name: 'Burned',
                            values: [for (final d in days) d.burned],
                          ),
                        ],
                ),
              ],
            ),
          ),
        ),
        SectionTitle(_selected == null ? 'Day by day' : 'Selected day'),
        for (final (i, date) in dates.indexed)
          if (!date.isAfter(today) && (_selected ?? i) == i)
            Card(
              child: ListTile(
                title: Text(relativeDate(date, today)),
                subtitle: Text(
                  'Eaten ${number(days[i].eaten)} · '
                  'Burned ${number(days[i].burned)} · '
                  'Net ${number(days[i].net)} kcal\n'
                  '${plural(days[i].workouts, 'workout')}, '
                  '${number(days[i].minutes)} min',
                ),
              ),
            ),
      ],
    );
  }
}
