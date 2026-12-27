import 'package:flutter/material.dart';

import '../models/models.dart';

class Meal {
  final String id, name, slot, desc, note;
  final int prepMin, kcal;
  final bool vegetarian;
  final IconData icon;
  final List<(String, String)> ingredients;
  final List<String> steps;
  const Meal({
    required this.id,
    required this.name,
    required this.slot,
    required this.desc,
    required this.note,
    required this.prepMin,
    required this.kcal,
    required this.icon,
    required this.ingredients,
    required this.steps,
    this.vegetarian = true,
  });
  String get meta =>
      '$prepMin min${vegetarian ? ' · Vegetarian' : ''} · Approx. $kcal kcal';
}

class Exercise {
  final String name, cue;
  final int minutes;
  const Exercise(this.name, this.cue, this.minutes);
}

class Workout {
  final String id, title, place, level, equipment, desc, blurb;
  final IconData icon;
  final List<Exercise> exercises;
  const Workout({
    required this.id,
    required this.title,
    required this.place,
    required this.level,
    required this.equipment,
    required this.desc,
    required this.blurb,
    required this.icon,
    required this.exercises,
  });
  int get minutes => exercises.fold(0, (a, e) => a + e.minutes);
  String get meta => '$minutes min · $level · $equipment';
}

const meals = <Meal>[
  Meal(
    id: 'green-bowl',
    name: 'Green goodness bowl',
    slot: 'lunch',
    prepMin: 15,
    kcal: 480,
    icon: Icons.rice_bowl,
    desc: 'A fresh, filling bowl for the space between meetings. Use what you have; swaps are welcome.',
    note: 'Contains sesame. Check ingredient labels for allergens. Calories are estimates, not a prescription.',
    ingredients: [
      ('Cooked quinoa', '½ cup'),
      ('Chickpeas, drained', '½ cup'),
      ('Avocado', '½ medium'),
      ('Cucumber & leafy greens', '1 cup'),
      ('Tahini & lemon juice', '1 tbsp each'),
    ],
    steps: [
      'Rinse and chop the cucumber, greens and avocado.',
      'Add quinoa and chickpeas to a bowl. Top with the vegetables.',
      'Mix tahini and lemon with a splash of water. Drizzle and enjoy.',
    ],
  ),
  Meal(
    id: 'berry-oats',
    name: 'Overnight berry oats',
    slot: 'breakfast',
    prepMin: 5,
    kcal: 340,
    icon: Icons.breakfast_dining,
    desc: 'Make it the night before and grab it on your way to your desk.',
    note: 'Contains oats and dairy (swap for plant-based if you prefer). Calories are estimates.',
    ingredients: [
      ('Rolled oats', '½ cup'),
      ('Milk or plant milk', '½ cup'),
      ('Yogurt', '¼ cup'),
      ('Mixed berries', '½ cup'),
      ('Chia seeds', '1 tsp'),
    ],
    steps: [
      'Stir oats, milk, yogurt and chia together in a jar.',
      'Chill overnight, or for at least 2 hours.',
      'Top with berries and eat cold or warmed.',
    ],
  ),
  Meal(
    id: 'lemon-lentil',
    name: 'Lemon lentil soup',
    slot: 'dinner',
    prepMin: 25,
    kcal: 360,
    icon: Icons.ramen_dining,
    desc: 'A warm, simple soup that makes enough for tomorrow\'s lunch.',
    note: 'Check stock labels for allergens. Calories are estimates.',
    ingredients: [
      ('Red lentils', '1 cup'),
      ('Carrot, diced', '1 medium'),
      ('Onion & garlic', '1 small · 2 cloves'),
      ('Vegetable stock', '3 cups'),
      ('Lemon juice', '1 tbsp'),
    ],
    steps: [
      'Soften the onion, garlic and carrot in a little oil.',
      'Add lentils and stock. Simmer for about 15 minutes.',
      'Blend lightly if you like, then finish with lemon juice.',
    ],
  ),
  Meal(
    id: 'avocado-toast',
    name: 'Avocado & egg toast',
    slot: 'breakfast',
    prepMin: 10,
    kcal: 380,
    icon: Icons.egg_alt,
    desc: 'Crunchy, creamy and ready in ten minutes.',
    note: 'Contains egg and gluten. Calories are estimates.',
    ingredients: [
      ('Wholegrain bread', '2 slices'),
      ('Avocado', '½ medium'),
      ('Egg', '1'),
      ('Lemon juice, salt, pepper', 'to taste'),
    ],
    steps: [
      'Toast the bread and cook the egg how you like it.',
      'Mash the avocado with lemon, salt and pepper.',
      'Spread, top with the egg and serve.',
    ],
  ),
  Meal(
    id: 'chickpea-wrap',
    name: 'Crunchy chickpea wrap',
    slot: 'lunch',
    prepMin: 10,
    kcal: 450,
    icon: Icons.lunch_dining,
    desc: 'A no-cook wrap you can eat away from your screen.',
    note: 'Contains gluten and sesame. Calories are estimates.',
    ingredients: [
      ('Wholewheat wrap', '1'),
      ('Chickpeas, mashed', '½ cup'),
      ('Yogurt or hummus', '2 tbsp'),
      ('Shredded carrot & lettuce', '1 cup'),
    ],
    steps: [
      'Mash chickpeas with yogurt or hummus.',
      'Spread on the wrap and add the vegetables.',
      'Roll tightly and slice in half.',
    ],
  ),
  Meal(
    id: 'veggie-stir-fry',
    name: 'Quick veggie stir-fry',
    slot: 'dinner',
    prepMin: 20,
    kcal: 420,
    icon: Icons.dinner_dining,
    desc: 'Use whatever vegetables need eating. Done in one pan.',
    note: 'Contains soy. Calories are estimates.',
    ingredients: [
      ('Mixed vegetables', '2 cups'),
      ('Cooked rice or noodles', '1 cup'),
      ('Soy sauce', '1 tbsp'),
      ('Ginger & garlic', '1 tsp each'),
    ],
    steps: [
      'Stir-fry ginger and garlic for 30 seconds.',
      'Add vegetables and cook until just tender.',
      'Add rice and soy sauce, toss and serve.',
    ],
  ),
];

const workouts = <Workout>[
  Workout(
    id: 'desk-reset',
    title: 'The desk reset',
    place: 'Home',
    level: 'Beginner',
    equipment: 'No equipment',
    icon: Icons.self_improvement,
    blurb: 'Unwind your shoulders. Move at your pace.',
    desc: 'A gentle pause for your neck, shoulders and legs. You\'ll need a stable chair and a little space.',
    exercises: [
      Exercise('Seated neck release', 'Sit tall. Gently tilt each way.', 2),
      Exercise('Shoulder rolls', 'Slow circles. Relax your jaw. Breathe.', 2),
      Exercise('Standing reach', 'Reach upward without arching.', 2),
      Exercise('Chair squats', 'Sit and stand with control.', 3),
      Exercise('Calf raises', 'Hold the chair for balance.', 3),
    ],
  ),
  Workout(
    id: 'gentle-flow',
    title: 'Full-body gentle flow',
    place: 'Home',
    level: 'Beginner',
    equipment: 'Mat optional',
    icon: Icons.accessibility_new,
    blurb: 'A slow flow to loosen up after a long sit.',
    desc: 'Slow, mat-based movements for your whole body.',
    exercises: [
      Exercise('Cat-cow', 'Move with your breath.', 3),
      Exercise('Hip circles', 'Slow and controlled.', 3),
      Exercise('Low lunge stretch', 'Keep your front knee over your ankle.', 3),
      Exercise('Glute bridge', 'Press through your heels.', 3),
      Exercise('Child\'s pose', 'Breathe and let go.', 3),
    ],
  ),
  Workout(
    id: 'seated-mobility',
    title: 'Seated mobility',
    place: 'Home',
    level: 'Beginner',
    equipment: 'Stable chair',
    icon: Icons.event_seat,
    blurb: 'Gentle moves you can do without leaving your chair.',
    desc: 'Easy joint mobility for tight shoulders, back and hips.',
    exercises: [
      Exercise('Seated cat-cow', 'Hands on knees, move with your breath.', 2),
      Exercise('Seated twist', 'Turn gently, keep your spine long.', 2),
      Exercise('Ankle circles', 'Lift one foot and draw slow circles.', 2),
      Exercise('Wrist and finger stretch', 'Open and close slowly.', 2),
    ],
  ),
  Workout(
    id: 'walk-calls',
    title: 'A walk between calls',
    place: 'Home',
    level: 'Easy pace',
    equipment: 'Indoor or outside',
    icon: Icons.directions_walk,
    blurb: 'Take your next call on the move.',
    desc: 'A relaxed walk to clear your head and get blood moving.',
    exercises: [
      Exercise('Easy walk', 'Keep a pace where you can chat.', 8),
      Exercise('Slow down and breathe', 'Let your heart rate settle.', 2),
    ],
  ),
  Workout(
    id: 'gym-basics',
    title: 'Dumbbell basics',
    place: 'Gym',
    level: 'Beginner',
    equipment: 'Dumbbells',
    icon: Icons.fitness_center,
    blurb: 'Simple strength with light weights.',
    desc: 'Five easy strength moves. Choose a weight you can control.',
    exercises: [
      Exercise('Easy warm-up', 'Walk or cycle gently.', 4),
      Exercise('Goblet squat', 'Hold one weight at your chest.', 4),
      Exercise('Dumbbell row', 'Flat back, pull to your hip.', 4),
      Exercise('Chest press', 'Slow on the way down.', 4),
      Exercise(
        'Cool-down stretch',
        'Easy stretches for the muscles you used.',
        4,
      ),
    ],
  ),
  Workout(
    id: 'gym-circuit',
    title: 'Machine circuit',
    place: 'Gym',
    level: 'Beginner',
    equipment: 'Gym machines',
    icon: Icons.sports_gymnastics,
    blurb: 'A guided loop through the basic machines.',
    desc: 'A simple circuit. Ask gym staff to set up each machine for you.',
    exercises: [
      Exercise('Leg press', 'Push through your heels.', 5),
      Exercise('Seated row', 'Squeeze your shoulder blades.', 5),
      Exercise('Chest press machine', 'Smooth and steady.', 5),
      Exercise('Lat pulldown', 'Pull to your chest.', 5),
      Exercise('Cool-down walk', 'Walk slowly and breathe.', 5),
    ],
  ),
];

Meal? mealById(String id) {
  for (final m in meals) {
    if (m.id == id) return m;
  }
  return null;
}

Workout? workoutById(String id) {
  for (final w in workouts) {
    if (w.id == id) return w;
  }
  return null;
}

IconData planIcon(PlanItem p) {
  if (p.type == 'meal') return mealById(p.refId)?.icon ?? Icons.restaurant;
  if (p.type == 'workout') {
    return workoutById(p.refId)?.icon ?? Icons.self_improvement;
  }
  return Icons.self_improvement;
}

const nudgeInfo = {
  'Stand & move': 'Take a short movement break',
  'Rest your eyes': 'Look away from your screen for a moment',
  'Hydrate': 'A moment to check in with thirst',
  'Meal break': 'Step away and refuel',
};

const workStyles = [
  'Prefer not to say',
  'Remote software developer',
  'Office-based IT',
  'Hybrid IT professional',
  'Student',
  'Freelancer',
  'Other',
];

const timeZones = [
  'Device time zone',
  'Colombo · GMT+5:30',
  'London · GMT',
  'Berlin · GMT+1',
  'Dubai · GMT+4',
  'Singapore · GMT+8',
  'Sydney · GMT+10',
  'New York · GMT-5',
  'Los Angeles · GMT-8',
];
