import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/ui.dart';
import '../../data/catalog.dart';
import '../../services/app_data.dart';

class MealDetailsScreen extends StatelessWidget {
  final Meal meal;
  const MealDetailsScreen({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final fav = data.favorites.contains(meal.id);
    return SubScreen(
      title: 'Meal details',
      actions: [
        IconButton(
          onPressed: () => data.toggleFavorite(meal.id),
          icon: Icon(
            fav ? Icons.favorite : Icons.favorite_border,
            color: context.accent,
          ),
        ),
      ],
      bottom: AppButton(
        'Add to my plan',
        icon: Icons.add,
        onPressed: () => context.push('/meal/${meal.id}/add'),
      ),
      children: [
        Visual(meal.icon, height: 200, radius: 22),
        const SizedBox(height: 14),
        Pill(
          '${meal.slot.toUpperCase()}${meal.vegetarian ? ' · VEGETARIAN' : ''}',
        ),
        const SizedBox(height: 10),
        Text(
          meal.name,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          '${meal.prepMin} min prep · 1 serving · Approx. ${meal.kcal} kcal',
          style: hint(context, 12.5),
        ),
        const SizedBox(height: 10),
        Text(meal.desc, style: const TextStyle(height: 1.45)),
        const SectionTitle("What you'll need"),
        GroupCard(
          children: [
            for (final i in meal.ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(i.$1)),
                    Text(i.$2, style: hint(context, 12.5)),
                  ],
                ),
              ),
          ],
        ),
        const SectionTitle('Keep it simple'),
        for (var n = 0; n < meal.steps.length; n++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.soft,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${n + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: context.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    meal.steps[n],
                    style: const TextStyle(height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text(meal.note, style: hint(context, 11.5)),
      ],
    );
  }
}
