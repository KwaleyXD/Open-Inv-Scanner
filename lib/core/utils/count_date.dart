/// `CountOrders.countDate` is stored as ISO `yyyy-MM-ddTHH:mm` and shown to
/// users as `dd.MM.yyyy HH:mm` (the ERP sheet format).
library;

String _two(int v) => v.toString().padLeft(2, '0');

String toIsoMinute(DateTime d) =>
    '${d.year}-${_two(d.month)}-${_two(d.day)}T${_two(d.hour)}:${_two(d.minute)}';

/// Formats a stored count date for display; unparseable values pass through.
String formatCountDate(String stored) {
  final d = DateTime.tryParse(stored);
  if (d == null) return stored;
  return '${_two(d.day)}.${_two(d.month)}.${d.year} ${_two(d.hour)}:${_two(d.minute)}';
}

final _displayRe = RegExp(
  r'^(\d{1,2})\.(\d{1,2})\.(\d{4})(?:\s+(\d{1,2}):(\d{2}))?$',
);

/// Parses `dd.MM.yyyy[ HH:mm]` into the stored ISO form, or `null` if invalid.
String? parseCountDate(String text) {
  final m = _displayRe.firstMatch(text.trim());
  if (m == null) return null;
  final [day, month, year] = [for (var i = 1; i <= 3; i++) int.parse(m[i]!)];
  final hour = int.parse(m[4] ?? '0');
  final minute = int.parse(m[5] ?? '0');
  final d = DateTime(year, month, day, hour, minute);
  // Reject overflowed values such as 31.02 or 25:00.
  if (d.day != day ||
      d.month != month ||
      d.hour != hour ||
      d.minute != minute) {
    return null;
  }
  return toIsoMinute(d);
}
