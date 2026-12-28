/// Short month names, January first.
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Turns cents into dollars with commas: `123456` becomes `$1,234.56`.
String formatMoney(int cents) {
  final dollars = (cents ~/ 100).toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]},',
  );
  return '\$$dollars.${(cents % 100).toString().padLeft(2, '0')}';
}

/// Drops `.00`, for tight spots such as grid cards showing two prices.
String formatMoneyShort(int cents) =>
    cents % 100 == 0 ? formatMoney(cents).split('.').first : formatMoney(cents);

/// Date as text, such as `Dec 25, 2026`.
String formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

/// Date and 12-hour time, such as `Dec 25, 2026 · 02:15 PM`.
String formatDateTime(DateTime d) {
  final hour = (d.hour % 12 == 0 ? 12 : d.hour % 12).toString().padLeft(2, '0');
  final minute = d.minute.toString().padLeft(2, '0');
  return '${formatDate(d)} · $hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
}

/// A number with a singular or plural word: `1 item`, `3 items`.
String countLabel(int n, String noun) => '$n $noun${n == 1 ? '' : 's'}';
