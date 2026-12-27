import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/format.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import 'auth_service.dart';

void _fire(Future<dynamic> f) {
  f.then<void>((_) {}, onError: (Object _) {});
}

/// Streams the signed-in user's Firestore data and exposes simple actions.
class AppData extends ChangeNotifier {
  AppData(this._auth) {
    _auth.addListener(_sync);
    _sync();
  }

  final AuthService _auth;
  final _db = FirebaseFirestore.instance;
  String? _uid;
  final _subs = <StreamSubscription<dynamic>>[];

  Map<String, dynamic> _user = {};
  AppSettings settings = const AppSettings({});
  List<WaterLog> water = [];
  List<PlanItem> plan = [];
  List<WorkoutSession> sessions = [];

  int get waterGoal => (_user['waterGoalMl'] as num?)?.toInt() ?? 2000;
  List<String> get favorites =>
      List<String>.from((_user['favorites'] as List?) ?? const []);
  String get workStyle => (_user['workStyle'] as String?) ?? '';
  String get timezone => (_user['timezone'] as String?) ?? '';

  DocumentReference<Map<String, dynamic>> get _ref =>
      _db.collection('users').doc(_uid!);

  void _sync() {
    final uid = _auth.user?.uid;
    if (uid == _uid) return;
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _uid = uid;
    _user = {};
    settings = const AppSettings({});
    water = [];
    plan = [];
    sessions = [];
    if (uid == null) {
      notifyListeners();
      return;
    }
    final since = addDays(today(), -40);
    _subs.add(
      _ref.snapshots().listen((s) {
        _user = s.data() ?? {};
        final raw = _user['settings'];
        settings = AppSettings(
          raw is Map ? Map<String, dynamic>.from(raw) : {},
        );
        notifyListeners();
      }, onError: (Object _) {}),
    );
    _subs.add(
      _ref
          .collection('waterLogs')
          .where('at', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
          .snapshots()
          .listen((q) {
            water = q.docs.map(WaterLog.fromDoc).toList()
              ..sort((a, b) => b.at.compareTo(a.at));
            notifyListeners();
          }, onError: (Object _) {}),
    );
    _subs.add(
      _ref
          .collection('plan')
          .where('date', isGreaterThanOrEqualTo: dateKey(since))
          .snapshots()
          .listen((q) {
            plan = q.docs.map(PlanItem.fromDoc).toList();
            notifyListeners();
          }, onError: (Object _) {}),
    );
    _subs.add(
      _ref
          .collection('sessions')
          .where('at', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
          .snapshots()
          .listen((q) {
            sessions = q.docs.map(WorkoutSession.fromDoc).toList()
              ..sort((a, b) => b.at.compareTo(a.at));
            notifyListeners();
          }, onError: (Object _) {}),
    );
  }

  @override
  void dispose() {
    _auth.removeListener(_sync);
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  // ---------- reading ----------

  int waterOn(DateTime d) =>
      water.where((w) => sameDay(w.at, d)).fold(0, (a, w) => a + w.ml);

  List<WaterLog> waterLogsOn(DateTime d) =>
      water.where((w) => sameDay(w.at, d)).toList();

  List<PlanItem> planOn(DateTime d) {
    final k = dateKey(d);
    return plan.where((p) => p.date == k).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
  }

  int movementOn(DateTime d) =>
      sessions.where((s) => sameDay(s.at, d)).fold(0, (a, s) => a + s.minutes);

  List<Habit> habitsOn(DateTime d) {
    final items = planOn(d);
    bool slotDone(String slot) =>
        items.any((p) => p.type == 'meal' && p.slot == slot && p.done);
    final list = <Habit>[
      for (final slot in mealSlots(settings.mealsPlan))
        Habit(cap(slot), slotDone(slot)),
    ];
    final breaks = items.where((p) => p.type == 'break' && p.done).length;
    list.add(Habit('Desk break', breaks >= settings.deskBreakGoal));
    list.add(Habit('Water goal', waterGoal > 0 && waterOn(d) >= waterGoal));
    final moved =
        movementOn(d) >= settings.movementGoal ||
        items.any((p) => p.type == 'workout' && p.done);
    list.add(Habit('${settings.movementGoal}-minute movement', moved));
    return list;
  }

  ({DateTime at, String title})? nextNudge() {
    final s = settings;
    if (!s.workModeOn) return null;
    var now = DateTime.now();
    final p = s.pausedUntil;
    if (p != null && p.isAfter(now)) now = p;
    final names = <String>[
      if (s.nudgeStand) 'Stand & move',
      if (s.nudgeEyes) 'Rest your eyes',
      if (s.nudgeHydrate) 'Hydrate',
      if (s.nudgeMeal) 'Meal break',
    ];
    if (names.isEmpty) return null;
    final st = parseTime(s.startWork);
    final en = parseTime(s.finishWork);
    for (var o = 0; o < 8; o++) {
      final d = DateTime(now.year, now.month, now.day + o);
      if (!s.workdays.contains(d.weekday)) continue;
      final start = DateTime(d.year, d.month, d.day, st.hour, st.minute);
      final end = DateTime(d.year, d.month, d.day, en.hour, en.minute);
      var k = 0;
      for (
        var t = start;
        !t.isAfter(end);
        t = t.add(Duration(minutes: s.remindEvery)), k++
      ) {
        if (t.isAfter(now)) return (at: t, title: names[k % names.length]);
      }
    }
    return null;
  }

  // ---------- writing ----------

  void _merge(Map<String, dynamic> m) =>
      _fire(_ref.set(m, SetOptions(merge: true)));

  void saveSettings(AppSettings s) => _merge({'settings': s.m});
  void setWaterGoal(int ml) => _merge({'waterGoalMl': ml});
  void saveProfile({
    required String name,
    required String workStyle,
    required String zone,
  }) => _merge({'name': name, 'workStyle': workStyle, 'timezone': zone});

  void toggleFavorite(String id) {
    final has = favorites.contains(id);
    _merge({
      'favorites': has
          ? FieldValue.arrayRemove([id])
          : FieldValue.arrayUnion([id]),
    });
  }

  void addWater(int ml, [DateTime? at]) => _fire(
    _ref.collection('waterLogs').add({
      'ml': ml,
      'at': Timestamp.fromDate(at ?? DateTime.now()),
    }),
  );

  void updateWater(String id, int ml, DateTime at) => _fire(
    _ref.collection('waterLogs').doc(id).update({
      'ml': ml,
      'at': Timestamp.fromDate(at),
    }),
  );

  void deleteWater(String id) =>
      _fire(_ref.collection('waterLogs').doc(id).delete());

  void addPlan({
    required DateTime date,
    required String time,
    required String type,
    String slot = '',
    String refId = '',
    required String title,
    String subtitle = '',
  }) => _fire(
    _ref.collection('plan').add({
      'date': dateKey(date),
      'time': time,
      'type': type,
      'slot': slot,
      'refId': refId,
      'title': title,
      'subtitle': subtitle,
      'done': false,
    }),
  );

  void setPlanDone(String id, bool done) =>
      _fire(_ref.collection('plan').doc(id).update({'done': done}));

  void deletePlan(String id) => _fire(_ref.collection('plan').doc(id).delete());

  void seedDay(DateTime d) {
    final b = _db.batch();
    final col = _ref.collection('plan');
    void add(
      String time,
      String type,
      String slot,
      String ref,
      String title,
      String sub,
    ) => b.set(col.doc(), {
      'date': dateKey(d),
      'time': time,
      'type': type,
      'slot': slot,
      'refId': ref,
      'title': title,
      'subtitle': sub,
      'done': false,
    });
    final slots = mealSlots(settings.mealsPlan);
    void meal(String time, String slot, String id) {
      final m = mealById(id)!;
      add(time, 'meal', slot, m.id, m.name, '${m.prepMin} min prep');
    }

    if (slots.contains('breakfast')) meal('08:00', 'breakfast', 'berry-oats');
    add(
      '11:00',
      'break',
      '',
      '',
      'Stand, stretch, look away',
      '2-minute pause',
    );
    if (slots.contains('lunch')) meal('12:30', 'lunch', 'green-bowl');
    final w = workoutById('desk-reset')!;
    add('17:30', 'workout', '', w.id, w.title, '${w.minutes} min · ${w.level}');
    if (slots.contains('dinner')) meal('18:30', 'dinner', 'lemon-lentil');
    _fire(b.commit());
  }

  String addSession({
    required String workoutId,
    required String title,
    required int minutes,
    required int exercises,
  }) {
    final doc = _ref.collection('sessions').doc();
    _fire(
      doc.set({
        'workoutId': workoutId,
        'title': title,
        'minutes': minutes,
        'exercises': exercises,
        'feel': '',
        'at': Timestamp.fromDate(DateTime.now()),
      }),
    );
    final key = dateKey(DateTime.now());
    for (final p in plan) {
      if (p.date == key &&
          p.type == 'workout' &&
          p.refId == workoutId &&
          !p.done) {
        setPlanDone(p.id, true);
        break;
      }
    }
    return doc.id;
  }

  void setSessionFeel(String id, String feel) =>
      _fire(_ref.collection('sessions').doc(id).update({'feel': feel}));

  Future<bool> sendFeedback(String topic, String message) async {
    try {
      await _db
          .collection('feedback')
          .add({
            'uid': _uid,
            'email': _auth.user?.email,
            'topic': topic,
            'message': message,
            'at': FieldValue.serverTimestamp(),
          })
          .timeout(const Duration(seconds: 12));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestExport() async {
    try {
      await _db
          .collection('dataRequests')
          .add({
            'uid': _uid,
            'email': _auth.user?.email,
            'type': 'export',
            'at': FieldValue.serverTimestamp(),
          })
          .timeout(const Duration(seconds: 12));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Deletes everything stored for this user (not the sign-in account).
  Future<void> deleteAllData() async {
    if (_uid == null) return;
    for (final c in ['waterLogs', 'plan', 'sessions']) {
      final q = await _ref.collection(c).get();
      for (var i = 0; i < q.docs.length; i += 400) {
        final b = _db.batch();
        for (final d in q.docs.skip(i).take(400)) {
          b.delete(d.reference);
        }
        await b.commit();
      }
    }
    await _ref.delete();
  }
}
