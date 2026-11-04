const _months = [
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

/// A date nobody can misread, whichever order they write days and months
/// in: "Nov 2, 2026", never "2/11/2026".
String shortDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';
