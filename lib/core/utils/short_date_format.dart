const List<String> _shortMonths = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats a nullable [DateTime] into a concise readable date such as `Dec 6, 2026`.
String formatShortDate(DateTime? date) {
  if (date == null) {
    return 'Just now';
  }
  final local = date.toLocal();
  final month = _shortMonths[local.month - 1];
  return '$month ${local.day}, ${local.year}';
}
