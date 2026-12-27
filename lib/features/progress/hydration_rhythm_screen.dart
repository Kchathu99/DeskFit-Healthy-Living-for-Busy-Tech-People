import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ui.dart';
import '../../services/app_data.dart';

class HydrationRhythmScreen extends StatelessWidget {
  const HydrationRhythmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final goal = data.waterGoal;
    final days = [for (var i = 6; i >= 0; i--) addDays(today(), -i)];
    final ml = [for (final d in days) data.waterOn(d)];
    final total = ml.fold(0, (a, b) => a + b);
    final goalDays = ml.where((v) => goal > 0 && v >= goal).length;
    final maxV = ml.fold(goal, (a, b) => b > a ? b : a);

    return SubScreen(
      title: 'Your hydration rhythm',
      children: [
        Text(
          'LAST 7 DAYS · ${rangeLabel(days.first, days.last).toUpperCase()}, ${days.last.year}',
          style: hint(context, 11),
        ),
        const SizedBox(height: 12),
        AppCard(
          color: context.soft,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$goalDays of 7 days',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(Icons.water_drop_outlined, color: context.accent),
                  Text(
                    'at your personal water goal',
                    style: hint(context, 11.5),
                  ),
                ],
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
                      'Water logged',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text('Liters (L)', style: hint(context, 12)),
                ],
              ),
              const SizedBox(height: 14),
              BarChart(
                bars: [
                  for (var i = 0; i < 7; i++)
                    BarData(
                      frac(ml[i], maxV),
                      top: (ml[i] / 1000).toStringAsFixed(1),
                      bottom: 'MTWTFSS'[days[i].weekday - 1],
                      highlight: sameDay(days[i], today()),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Personal goal: ${fmtL(goal)} each day · Today is in progress',
                style: hint(context, 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppCard(
                color: context.peach,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fmtL(total),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text('Total logged', style: hint(context, 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fmtL(total / 7, 2),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text('Daily average', style: hint(context, 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
        SectionTitle(
          'Day by day',
          action: 'Water history →',
          onAction: () => context.push('/water/history'),
        ),
        GroupCard(
          children: [
            for (var i = 6; i >= 0; i--)
              InkWell(
                onTap: () =>
                    context.push('/water/history?date=${dateKey(days[i])}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(shortDay(days[i]))),
                      Text(
                        fmtL(ml[i]),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(
                        width: 100,
                        child: Text(
                          sameDay(days[i], today())
                              ? 'In progress'
                              : (goal > 0 && ml[i] >= goal
                                    ? '✓ Goal reached'
                                    : (ml[i] > 0 ? 'Logged' : '')),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11.5,
                            color:
                                ml[i] >= goal &&
                                    goal > 0 &&
                                    !sameDay(days[i], today())
                                ? context.accent
                                : context.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'These trends are a reflection, not a score to chase.',
          style: hint(context, 12),
        ),
      ],
    );
  }
}
