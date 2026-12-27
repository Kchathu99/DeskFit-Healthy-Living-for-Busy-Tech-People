import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';
import '../../services/auth_service.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final auth = context.watch<AuthService>();
    final first = (auth.user?.displayName ?? '').trim().split(' ').first;
    final td = today();
    final habits = data.habitsOn(td);
    final done = habits.where((h) => h.done).length;
    final items = data.planOn(td);
    final waterMl = data.waterOn(td);
    final goal = data.waterGoal;
    final pct = goal == 0 ? 0 : (waterMl * 100 / goal).round();
    final nudge = data.nextNudge();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Row(
          children: [
            const Text(
              'DeskFit',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => context.push('/notifications'),
              icon: const Icon(Icons.notifications_none),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat('EEEE, MMMM d').format(DateTime.now()).toUpperCase(),
          style: TextStyle(
            fontSize: 11.5,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
            color: context.muted,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                first.isEmpty ? 'Hey there.' : 'Hey, $first.',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Pill('A little, every day'),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: kGreenDark,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              ProgressRing(
                value: frac(done, habits.length),
                size: 82,
                stroke: 8,
                color: kOrange,
                track: Colors.white24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$done/${habits.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'complete',
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "You're making room for you.",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$done of ${habits.length} daily habits complete. Small steps count.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => context.push('/planner'),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'Open daily planner →',
                          style: TextStyle(
                            color: kOrange,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SectionTitle("Today's little wins", action: '$done/${habits.length}'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final h in habits)
              Pill(
                h.label,
                icon: h.done ? Icons.check : Icons.circle_outlined,
                outlined: !h.done,
              ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          color: context.soft,
          onTap: () => context.push('/water'),
          child: Row(
            children: [
              IconBadge(Icons.water_drop_outlined, bg: context.card, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${fmtNum(waterMl)} / ${fmtNum(goal)} ml',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '$pct% of your personal goal',
                      style: hint(context, 12),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: frac(waterMl, goal),
                        minHeight: 6,
                        color: context.accent,
                        backgroundColor: context.card,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () {
                  data.addWater(250);
                  toast(context, '+250 ml logged');
                },
                child: const Text('+250 ml'),
              ),
            ],
          ),
        ),
        SectionTitle(
          'Your plan',
          action: 'View day →',
          onAction: () => context.push('/planner'),
        ),
        if (items.isEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nothing planned yet',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  'Start with a gentle day: a simple breakfast, a desk break, lunch and a short workout. Change anything later.',
                  style: hint(context),
                ),
                const SizedBox(height: 14),
                AppButton(
                  'Plan my day',
                  icon: Icons.arrow_forward,
                  onPressed: () => data.seedDay(td),
                ),
              ],
            ),
          )
        else
          for (final p in items.take(4)) ...[
            PlanTile(item: p),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 6),
        AppCard(
          color: context.peach,
          onTap: () => context.push('/work-mode'),
          child: Row(
            children: [
              const Icon(Icons.desktop_windows_outlined, color: kOrange),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.settings.workModeOn
                          ? 'IT Work Mode is on'
                          : 'IT Work Mode is off',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      !data.settings.workModeOn
                          ? 'Turn on gentle nudges for your workday'
                          : nudge == null
                          ? 'No reminders scheduled'
                          : 'Next: ${nudge.title.toLowerCase()} at ${timeOf(nudge.at)}',
                      style: hint(context, 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: context.muted),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          onTap: () => goTab(context, 3),
          child: Row(
            children: [
              Icon(Icons.bar_chart, color: context.accent),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Your week, in small steps',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.arrow_forward, size: 18, color: context.accent),
            ],
          ),
        ),
      ],
    );
  }
}

String planKind(PlanItem p) => switch (p.type) {
  'meal' => p.slot.toUpperCase(),
  'workout' => 'MOVEMENT',
  _ => 'DESK BREAK',
};

class PlanTile extends StatelessWidget {
  final PlanItem item;
  const PlanTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final p = item;
    void open() {
      if (p.type == 'meal' && p.refId.isNotEmpty) {
        context.push('/meal/${p.refId}');
      }
      if (p.type == 'workout' && p.refId.isNotEmpty) {
        context.push('/workout/${p.refId}');
      }
    }

    return AppCard(
      onTap: open,
      child: Row(
        children: [
          ThumbIcon(planIcon(p)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${planKind(p)} · ${p.time}${p.done ? ' · ✓ DONE' : ''}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: context.accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  p.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(p.subtitle, style: hint(context, 12)),
              ],
            ),
          ),
          if (p.type == 'workout' && !p.done && p.refId.isNotEmpty)
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: () => context.push('/session/${p.refId}'),
              child: const Text('Start'),
            )
          else
            Icon(Icons.chevron_right, color: context.muted),
        ],
      ),
    );
  }
}
