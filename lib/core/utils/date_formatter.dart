/// Lightweight date formatting helpers for PocketTrack UI screens.
class DateFormatter {
  const DateFormatter._();

  static const List<String> _shortMonths = [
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

  static const List<String> _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String monthYear(DateTime date) =>
      '${_fullMonths[date.month - 1]} ${date.year}';

  static String shortDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')} ${_shortMonths[date.month - 1]}';

  static String fullDate(DateTime date) => '${shortDate(date)} ${date.year}';
}
