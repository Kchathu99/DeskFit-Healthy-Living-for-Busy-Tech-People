import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:deskfit/models/models.dart';

void main() {
  group('meal helpers', () {
    test('mealSlots follows the chosen plan', () {
      expect(mealSlots('bld'), ['breakfast', 'lunch', 'dinner']);
      expect(mealSlots('l'), ['lunch']);
      expect(mealSlots('bl'), ['breakfast', 'lunch']);
      expect(mealSlots('unknown'), ['breakfast', 'lunch']);
    });

    test('cap capitalises the first letter', () {
      expect(cap('water'), 'Water');
      expect(cap(''), '');
    });
  });

  group('AppSettings defaults', () {
    const s = AppSettings({});

    test('notifications', () {
      expect(s.allowNotif, isTrue);
      expect(s.workReminders, isTrue);
      expect(s.weeklyReflection, isFalse);
      expect(s.sounds, isFalse);
    });

    test('appearance', () {
      expect(s.theme, 'light');
      expect(s.themeMode, ThemeMode.light);
      expect(s.highContrast, isFalse);
      expect(s.reduceMotion, isFalse);
      expect(s.followTextSize, isTrue);
    });

    test('work mode and goals', () {
      expect(s.workModeOn, isTrue);
      expect(s.startWork, '09:00');
      expect(s.finishWork, '18:00');
      expect(s.workdays, [1, 2, 3, 4, 5]);
      expect(s.remindEvery, 60);
      expect(s.pausedUntil, isNull);
      expect(s.movementGoal, 12);
      expect(s.mealsPlan, 'bl');
      expect(s.deskBreakGoal, 1);
    });
  });

  group('AppSettings behaviour', () {
    test('put returns a changed copy and keeps the original', () {
      const s = AppSettings({});
      final dark = s.put('theme', 'dark');
      expect(dark.theme, 'dark');
      expect(dark.themeMode, ThemeMode.dark);
      expect(s.theme, 'light');
    });

    test('system theme maps to ThemeMode.system', () {
      expect(
        const AppSettings({'theme': 'system'}).themeMode,
        ThemeMode.system,
      );
    });

    test('wrong value types fall back to defaults', () {
      expect(const AppSettings({'remindEvery': 'x'}).remindEvery, 60);
      expect(const AppSettings({'theme': 5}).theme, 'light');
    });

    test('stored workdays and pause time are read back', () {
      const s = AppSettings({
        'workdays': [1, 3],
        'pausedUntil': 1700000000000,
      });
      expect(s.workdays, [1, 3]);
      expect(s.pausedUntil, DateTime.fromMillisecondsSinceEpoch(1700000000000));
    });
  });

  group('option lists', () {
    test('goal options contain the default values', () {
      expect(movementOptions, contains(12));
      expect(deskBreakOptions, contains(1));
      expect(remindOptions, contains(60));
    });
  });
}
