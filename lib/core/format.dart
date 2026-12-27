import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const dayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime today() => dayOnly(DateTime.now());
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

String dateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
DateTime? parseKey(String? k) {
  if (k == null) return null;
  final d = DateTime.tryParse(k);
  return d == null ? null : dayOnly(d);
}

double frac(num a, num b) => b <= 0 ? 0.0 : math.min(1.0, a / b);
String fmtNum(num v) => NumberFormat.decimalPattern().format(v);
String fmtMl(int v) => '${fmtNum(v)} ml';
String fmtL(num ml, [int digits = 1]) =>
    '${(ml / 1000).toStringAsFixed(digits)} L';

String hhmm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay parseTime(String s) {
  final p = s.split(':');
  final h = p.length == 2 ? int.tryParse(p[0]) : null;
  final m = p.length == 2 ? int.tryParse(p[1]) : null;
  if (h == null || m == null) return const TimeOfDay(hour: 9, minute: 0);
  return TimeOfDay(hour: h, minute: m);
}

String timeOf(DateTime d) => DateFormat('HH:mm').format(d);
String longDay(DateTime d) => DateFormat('EEEE, MMMM d').format(d);
String shortDay(DateTime d) => DateFormat('EEE, MMM d').format(d);

String dayRelative(DateTime d) {
  final n = daysBetween(today(), d);
  if (n == 0) return 'Today';
  if (n == 1) return 'Tomorrow';
  if (n == -1) return 'Yesterday';
  return DateFormat('EEEE').format(d);
}

String rangeLabel(DateTime a, DateTime b) {
  if (a.month == b.month) {
    return '${DateFormat('MMM d').format(a)}–${b.day}';
  }
  return '${DateFormat('MMM d').format(a)}–${DateFormat('MMM d').format(b)}';
}

String daysLabel(List<int> days) {
  final d = [...days]..sort();
  if (d.isEmpty) return 'No days selected';
  if (d.length == 7) return 'Every day';
  if (d.length > 1 && d.last - d.first == d.length - 1) {
    return '${dayNames[d.first - 1]} to ${dayNames[d.last - 1]}';
  }
  return d.map((e) => dayNames[e - 1]).join(', ');
}

String clock(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  return '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
}
