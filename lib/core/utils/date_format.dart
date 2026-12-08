/// Small, dependency-free date formatting: `08 Dec 2026, 18:42:05`.
abstract final class DateFormatter {
  static const _months = [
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

  static String dateTime(DateTime value) {
    final local = value.toLocal();
    return '${_two(local.day)} ${_months[local.month - 1]} ${local.year}, '
        '${_two(local.hour)}:${_two(local.minute)}:${_two(local.second)}';
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
