import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../calculations.dart';
import '../format.dart';

/// One set of bars: a name and a value for each day, Monday to Sunday.
typedef Series = ({String name, List<int> values});

/// The two series colours, checked for colour-blind readers on the card
/// colours used in light and dark mode.
List<Color> seriesColors(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
    ? const [Color(0xFF257DE0), Color(0xFFF47230)]
    : const [Color(0xFF338CED), Color(0xFFE76624)];

/// A bar chart of one week. Tapping a day selects it.
class WeekChart extends StatelessWidget {
  const WeekChart({
    super.key,
    required this.series,
    required this.unit,
    required this.selected,
    required this.onSelect,
  });

  static const _plotHeight = 160.0;
  static const _axisWidth = 48.0;

  final List<Series> series;
  final String unit;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = seriesColors(context);
    final top = chartMax(series.expand((s) => s.values).reduce(max));

    Widget gridLine(int value) => Positioned(
      left: 0,
      right: 0,
      bottom: _plotHeight * value / top - 8,
      height: 16,
      child: Row(
        children: [
          SizedBox(
            width: _axisWidth - 8,
            child: Text(
              number(value),
              textAlign: TextAlign.right,
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.labelSmall,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 1,
              color: theme.colorScheme.outlineVariant,
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (series.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Wrap(
              spacing: 16,
              children: [
                for (final (i, s) in series.indexed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Container(width: 12, height: 12, color: colors[i]),
                      Text(s.name),
                    ],
                  ),
              ],
            ),
          ),
        SizedBox(
          height: _plotHeight + 32,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 8,
                height: _plotHeight,
                child: ExcludeSemantics(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [gridLine(0), gridLine(top ~/ 2), gridLine(top)],
                  ),
                ),
              ),
              Positioned.fill(
                left: _axisWidth,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var day = 0; day < 7; day++)
                      Expanded(child: _day(context, day, top, colors)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _day(BuildContext context, int day, int top, List<Color> colors) {
    final isSelected = day == selected;
    final summary = [
      for (final s in series) '${s.name} ${number(s.values[day])} $unit',
    ].join(', ');
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${weekdays[day]}: $summary',
      excludeSemantics: true,
      onTap: () => onSelect(day),
      child: InkWell(
        key: ValueKey('chart-day-$day'),
        borderRadius: BorderRadius.circular(8),
        onTap: () => onSelect(day),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: isSelected
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                : null,
          ),
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            children: [
              SizedBox(
                height: _plotHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 2,
                  children: [
                    for (final (i, s) in series.indexed)
                      Container(
                        width: 12,
                        height: _plotHeight * s.values[day] / top,
                        decoration: BoxDecoration(
                          color: colors[i],
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    child: Text(
                      weekdays[day],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
