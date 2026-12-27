import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';

class WorkoutDetailsScreen extends StatelessWidget {
  final Workout workout;
  const WorkoutDetailsScreen({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    final w = workout;
    return SubScreen(
      title: 'Workout details',
      bottom: FilledButton(
        onPressed: () => context.push('/session/${w.id}'),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Start ${w.minutes}-minute workout'),
            const SizedBox(width: 8),
            const Icon(Icons.play_arrow, size: 20),
          ],
        ),
      ),
      children: [
        Visual(w.icon, height: 200, radius: 22),
        const SizedBox(height: 14),
        Pill('${w.place.toUpperCase()} · ${w.level.toUpperCase()}'),
        const SizedBox(height: 10),
        Text(
          w.title,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          '${w.minutes} minutes · ${w.exercises.length} exercises · ${w.equipment}',
          style: hint(context, 12.5),
        ),
        const SizedBox(height: 10),
        Text(w.desc, style: const TextStyle(height: 1.45)),
        SectionTitle('Your ${w.minutes}-minute session'),
        GroupCard(
          children: [
            for (var i = 0; i < w.exercises.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: context.soft,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: context.accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.exercises[i].name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(w.exercises[i].cue, style: hint(context, 12)),
                        ],
                      ),
                    ),
                    Text(
                      '${w.exercises[i].minutes} min',
                      style: hint(context, 12),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const InfoBox(
          'Adapt or skip any movement. Stop if you feel pain, dizzy or unwell. General wellness guidance, not medical advice.',
        ),
      ],
    );
  }
}
