import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/catalog.dart';
import '../../services/app_data.dart';

class WorkoutsTab extends StatefulWidget {
  const WorkoutsTab({super.key});
  @override
  State<WorkoutsTab> createState() => _WorkoutsTabState();
}

class _WorkoutsTabState extends State<WorkoutsTab> {
  int _place = 0;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final td = today();
    final planned = data
        .planOn(td)
        .where((p) => p.type == 'workout' && !p.done)
        .toList();
    final hero = planned.isNotEmpty
        ? (workoutById(planned.first.refId) ?? workouts.first)
        : workouts.first;
    final isPlanned = planned.isNotEmpty;
    final place = _place == 0 ? 'Home' : 'Gym';
    final list = workouts.where((w) => w.place == place).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Move a little. Feel reset.',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Beginner-friendly movement for real workdays.',
          style: hint(context, 13.5),
        ),
        const SizedBox(height: 14),
        AppSegmented(
          options: const ['Home', 'Gym'],
          index: _place,
          onChanged: (i) => setState(() => _place = i),
        ),
        if (_place == 0) ...[
          const SizedBox(height: 16),
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => context.push('/workout/${hero.id}'),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: kGreenDark,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          isPlanned ? "TODAY'S PLAN" : 'SUGGESTED FOR TODAY',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_outward, color: kOrange, size: 20),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text(
                    hero.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hero.meta,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hero.blurb,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  ),
                ],
              ),
            ),
          ),
        ],
        SectionTitle(
          'Find your kind of movement',
          action: '${list.length} options',
        ),
        for (final w in list) ...[
          AppCard(
            onTap: () => context.push('/workout/${w.id}'),
            child: Row(
              children: [
                ThumbIcon(w.icon, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        w.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(w.meta, style: hint(context, 12)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.muted),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        Text(
          'Choose movements that feel right for your ability today.',
          style: hint(context, 12),
        ),
      ],
    );
  }
}
