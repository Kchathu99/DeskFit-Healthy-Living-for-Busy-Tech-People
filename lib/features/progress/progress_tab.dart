import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../services/app_data.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key});
  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  int _range = 0; // 0 = 7 days, 1 = 30 days
  int _back = 0; // how many windows back

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final len = _range == 0 ? 7 : 30;
    final end = addDays(today(), -_back * len);
    final days = [for (var i = len - 1; i >= 0; i--) addDays(end, -i)];

    var doneSum = 0, possible = 0;
    for (final d in days) {
      final h = data.habitsOn(d);
      doneSum += h.where((x) => x.done).length;
      possible += h.length;
    }
    final perDay = data.habitsOn(today()).length;
    final pct = possible == 0 ? 0 : (doneSum * 100 / possible).round();
    final sess = data.sessions
        .where(
          (s) =>
              !s.at.isBefore(days.first) &&
              s.at.isBefore(addDays(days.last, 1)),
        )
        .toList();
    final sessMin = sess.fold(0, (a, s) => a + s.minutes);
    final goalDays = days
        .where((d) => data.waterGoal > 0 && data.waterOn(d) >= data.waterGoal)
        .length;
    final showToday = _back == 0;
    final todayHabits = data.habitsOn(today());
    final todayDone = todayHabits.where((h) => h.done).toList();

    final bars = [
      for (var i = 0; i < days.length; i++)
        () {
          final h = data.habitsOn(days[i]);
          final d = h.where((x) => x.done).length;
          return BarData(
            frac(d, h.length),
            top: len == 7 ? '$d/${h.length}' : '',
            bottom: len == 7
                ? 'MTWTFSS'[days[i].weekday - 1]
                : (i % 7 == 0 ? '${days[i].day}' : ''),
            highlight: sameDay(days[i], today()),
          );
        }(),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Small steps add up.',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        AppSegmented(
          options: const ['7 days', '30 days'],
          index: _range,
          onChanged: (i) => setState(() {
            _range = i;
            _back = 0;
          }),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _back++),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${_back == 0 ? 'Last $len days · ' : ''}${rangeLabel(days.first, days.last)}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              onPressed: _back == 0 ? null : () => setState(() => _back--),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Container(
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
                  const Expanded(
                    child: Text(
                      'DAILY HABITS COMPLETED',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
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
                      '$pct%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '$doneSum of $possible',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                len == 7
                    ? 'A week of showing up in your own way.'
                    : 'A month of small, steady steps.',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Your daily rhythm',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Pill('$perDay habits / day'),
                ],
              ),
              const SizedBox(height: 14),
              BarChart(bars: bars),
              const SizedBox(height: 6),
              Text(
                '${rangeLabel(days.first, days.last)}${showToday ? ' · Today: ${todayDone.length} of $perDay complete so far' : ''}',
                style: hint(context, 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AppCard(
                color: context.soft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.self_improvement, color: context.accent),
                    const SizedBox(height: 8),
                    Text(
                      '${sess.length}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'Workouts logged',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '$sessMin minutes in total',
                      style: hint(context, 11.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppCard(
                color: context.peach,
                onTap: () => context.push('/hydration'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.water_drop_outlined, color: kOrange),
                    const SizedBox(height: 8),
                    Text(
                      '$goalDays / $len',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'Water goal days',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'View hydration details →',
                      style: hint(context, 11.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (showToday) ...[
          const SizedBox(height: 12),
          AppCard(
            onTap: () => context.push('/planner'),
            child: Row(
              children: [
                IconBadge(Icons.checklist, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Today's checklist",
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        todayDone.isEmpty
                            ? 'Nothing checked off yet. That is okay.'
                            : '${todayDone.map((h) => h.label).join(', ')} complete',
                        style: hint(context, 12),
                      ),
                    ],
                  ),
                ),
                Text('${todayDone.length}/$perDay', style: hint(context, 12)),
                Icon(Icons.chevron_right, color: context.muted),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Every day can look different. These trends are a reflection, not a score to chase.',
          style: hint(context, 12),
        ),
      ],
    );
  }
}
