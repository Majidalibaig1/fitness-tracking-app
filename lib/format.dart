import 'calculations.dart';

const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// `1234567` as `1,234,567`, with a true minus sign for negative numbers.
String number(int n) {
  final digits = n.abs().toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return n < 0 ? '\u2212$digits' : digits;
}

String plural(int n, String noun) => '${number(n)} $noun${n == 1 ? '' : 's'}';

String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String longDate(DateTime d) =>
    '${weekdays[d.weekday - 1]} ${shortDate(d)} ${d.year}';

/// "Today", "Yesterday" or the full date.
String relativeDate(DateTime d, DateTime today) {
  if (d == today) return 'Today';
  if (d == addDays(today, -1)) return 'Yesterday';
  return longDate(d);
}
