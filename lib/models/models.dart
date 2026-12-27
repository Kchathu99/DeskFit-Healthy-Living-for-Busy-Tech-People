import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart' show ThemeMode;

const mealPlanLabels = {
  'bl': 'Breakfast & lunch',
  'bld': 'Breakfast, lunch & dinner',
  'l': 'Lunch only',
};
const movementOptions = [5, 10, 12, 15, 20, 30];
const deskBreakOptions = [1, 2, 3];
const remindOptions = [30, 45, 60, 90, 120];

List<String> mealSlots(String key) => switch (key) {
  'bld' => ['breakfast', 'lunch', 'dinner'],
  'l' => ['lunch'],
  _ => ['breakfast', 'lunch'],
};

String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Settings are stored as one map on the user document.
class AppSettings {
  final Map<String, dynamic> m;
  const AppSettings(this.m);
  AppSettings put(String k, Object? v) => AppSettings({...m, k: v});

  bool _b(String k, bool d) => m[k] is bool ? m[k] as bool : d;
  String _s(String k, String d) => m[k] is String ? m[k] as String : d;
  int _i(String k, int d) => m[k] is num ? (m[k] as num).toInt() : d;

  // notifications
  bool get allowNotif => _b('allowNotif', true);
  bool get workReminders => _b('workReminders', true);
  bool get plannedWorkout => _b('plannedWorkout', true);
  bool get weeklyReflection => _b('weeklyReflection', false);
  bool get sounds => _b('sounds', false);

  // appearance
  String get theme => _s('theme', 'light');
  bool get highContrast => _b('highContrast', false);
  bool get reduceMotion => _b('reduceMotion', false);
  bool get followTextSize => _b('followTextSize', true);
  ThemeMode get themeMode => switch (theme) {
    'dark' => ThemeMode.dark,
    'system' => ThemeMode.system,
    _ => ThemeMode.light,
  };

  // IT work mode
  bool get workModeOn => _b('workMode', true);
  String get startWork => _s('startWork', '09:00');
  String get finishWork => _s('finishWork', '18:00');
  List<int> get workdays {
    final l = m['workdays'];
    return l is List
        ? l.map((e) => (e as num).toInt()).toList()
        : [1, 2, 3, 4, 5];
  }

  int get remindEvery => _i('remindEvery', 60);
  bool get nudgeStand => _b('nudgeStand', true);
  bool get nudgeEyes => _b('nudgeEyes', true);
  bool get nudgeHydrate => _b('nudgeHydrate', true);
  bool get nudgeMeal => _b('nudgeMeal', true);
  DateTime? get pausedUntil {
    final v = _i('pausedUntil', 0);
    return v == 0 ? null : DateTime.fromMillisecondsSinceEpoch(v);
  }

  // goals
  int get movementGoal => _i('movementGoal', 12);
  String get mealsPlan => _s('mealsPlan', 'bl');
  int get deskBreakGoal => _i('deskBreakGoal', 1);
}

class Habit {
  final String label;
  final bool done;
  const Habit(this.label, this.done);
}

class WaterLog {
  final String id;
  final int ml;
  final DateTime at;
  const WaterLog(this.id, this.ml, this.at);

  factory WaterLog.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return WaterLog(
      d.id,
      (m['ml'] as num?)?.toInt() ?? 0,
      (m['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class PlanItem {
  final String id, date, time, type, slot, refId, title, subtitle;
  final bool done;
  const PlanItem({
    required this.id,
    required this.date,
    required this.time,
    required this.type,
    required this.slot,
    required this.refId,
    required this.title,
    required this.subtitle,
    required this.done,
  });

  factory PlanItem.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    String s(String k) => (m[k] as String?) ?? '';
    return PlanItem(
      id: d.id,
      date: s('date'),
      time: s('time').isEmpty ? '12:00' : s('time'),
      type: s('type'),
      slot: s('slot'),
      refId: s('refId'),
      title: s('title'),
      subtitle: s('subtitle'),
      done: (m['done'] as bool?) ?? false,
    );
  }
}

class WorkoutSession {
  final String id, workoutId, title, feel;
  final int minutes, exercises;
  final DateTime at;
  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.title,
    required this.feel,
    required this.minutes,
    required this.exercises,
    required this.at,
  });

  factory WorkoutSession.fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> d,
  ) {
    final m = d.data();
    return WorkoutSession(
      id: d.id,
      workoutId: (m['workoutId'] as String?) ?? '',
      title: (m['title'] as String?) ?? '',
      feel: (m['feel'] as String?) ?? '',
      minutes: (m['minutes'] as num?)?.toInt() ?? 0,
      exercises: (m['exercises'] as num?)?.toInt() ?? 0,
      at: (m['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class SessionResult {
  final String id, title, level, place;
  final int minutes, done, total;
  final DateTime start, end;
  const SessionResult({
    required this.id,
    required this.title,
    required this.level,
    required this.place,
    required this.minutes,
    required this.done,
    required this.total,
    required this.start,
    required this.end,
  });
}
