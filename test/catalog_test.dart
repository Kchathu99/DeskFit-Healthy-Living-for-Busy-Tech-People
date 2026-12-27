import 'package:flutter_test/flutter_test.dart';
import 'package:deskfit/data/catalog.dart';

void main() {
  test('catalog has six meals and six workouts', () {
    expect(meals.length, 6);
    expect(workouts.length, 6);
  });

  test('ids are unique', () {
    expect(meals.map((m) => m.id).toSet().length, meals.length);
    expect(workouts.map((w) => w.id).toSet().length, workouts.length);
  });

  test('lookup by id finds known items and returns null for unknown ones', () {
    expect(mealById('green-bowl'), isNotNull);
    expect(mealById('missing'), isNull);
    expect(workoutById('desk-reset'), isNotNull);
    expect(workoutById('missing'), isNull);
  });
}
