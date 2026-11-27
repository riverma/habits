/// Local-time date keys ('YYYY-MM-DD'), identical to the original web app.
library;

import '../strings.dart';

String pad2(int n) => n < 10 ? '0$n' : '$n';

String dateKey(DateTime d) => '${d.year}-${pad2(d.month)}-${pad2(d.day)}';

DateTime parseDateKey(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

String addDays(String key, int n) {
  final d = parseDateKey(key);
  return dateKey(DateTime(d.year, d.month, d.day + n));
}

String ordinal(int n) {
  final v = n % 100;
  if (v >= 11 && v <= 13) return '${n}th';
  switch (n % 10) {
    case 1:
      return '${n}st';
    case 2:
      return '${n}nd';
    case 3:
      return '${n}rd';
    default:
      return '${n}th';
  }
}

const months = [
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
const weekdays = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

const weekdaysRo = [
  'Nichiyōbi',
  'Getsuyōbi',
  'Kayōbi',
  'Suiyōbi',
  'Mokuyōbi',
  'Kin’yōbi',
  'Doyōbi',
];
const weekdaysJa = ['日曜日', '月曜日', '火曜日', '水曜日', '木曜日', '金曜日', '土曜日'];

/// "November 26th"
String formatDateLine(String key) {
  final d = parseDateKey(key);
  if (S.ja) return '${d.month}月${d.day}日';
  if (S.romaji) return '${d.month}-gatsu ${d.day}-nichi';
  return '${months[d.month - 1]} ${ordinal(d.day)}';
}

/// "Thursday, 2026". DateTime.weekday is Mon=1..Sun=7; the table is Sun-first.
String formatSubDateLine(String key) {
  final d = parseDateKey(key);
  if (S.ja) return '${d.year}年 ${weekdaysJa[d.weekday % 7]}';
  if (S.romaji) return '${d.year}-nen ${weekdaysRo[d.weekday % 7]}';
  return '${weekdays[d.weekday % 7]}, ${d.year}';
}
