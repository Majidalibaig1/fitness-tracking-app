import 'package:material_ui/material_ui.dart';

import '../calculations.dart';
import '../format.dart';
import '../store.dart';
import '../widgets/common.dart';
import 'food_screen.dart';
import 'workouts_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store, required this.openGoals});

  final FitnessStore store;
  final VoidCallback openGoals;

  @override
  Widget build(BuildContext context) {
    final today = store.today;
    final totals = totalsForDay(store.data, today);
    final goals = goalProgress(store.data, today);
    final workouts = store.data.workouts.where((w) => w.date == today).toList();
    return AppPage(
      title: 'Today, ${shortDate(today)}',
      children: [
        CalorieSummary(totals),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Workout'),
                onPressed: () => openPage(context, WorkoutForm(store: store)),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Food'),
                onPressed: () =>
                    openPage(context, FoodForm(store: store, date: today)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const SectionTitle('Goals'),
        if (goals.isEmpty)
          Card(
            child: ListTile(
              title: const Text('No goals yet'),
              subtitle: const Text('Set a daily or weekly target'),
              trailing: const Icon(Icons.chevron_right),
              onTap: openGoals,
            ),
          ),
        for (final goal in goals) GoalCard(goal),
        const SectionTitle('Workouts today'),
        if (workouts.isEmpty) const EmptyMessage('No workouts yet today.'),
        for (final w in workouts) WorkoutCard(store: store, workout: w),
      ],
    );
  }
}
