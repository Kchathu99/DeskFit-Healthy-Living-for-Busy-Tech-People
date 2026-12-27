import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ui.dart';
import '../../services/app_data.dart';
import 'log_dialog.dart';

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});
  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  int _last = 250;

  void _log(AppData data, int ml) {
    setState(() => _last = ml);
    data.addWater(ml);
    toast(context, '+$ml ml logged');
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final td = today();
    final total = data.waterOn(td);
    final goal = data.waterGoal;
    final logs = data.waterLogsOn(td);
    final pct = goal == 0 ? 0 : (total * 100 / goal).round();
    final left = goal - total;

    return SubScreen(
      title: 'A little more hydration',
      actions: [
        IconButton(
          onPressed: () => context.push('/water/history'),
          icon: const Icon(Icons.history),
        ),
      ],
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'TODAY · ${shortDay(td).toUpperCase()}',
                style: hint(context, 11.5),
              ),
            ),
            InkWell(
              onTap: () => context.push('/goals'),
              child: Text(
                'Edit goal',
                style: TextStyle(
                  color: context.accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Center(
          child: ProgressRing(
            value: frac(total, goal),
            size: 220,
            stroke: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  fmtNum(total),
                  style: const TextStyle(
                    fontSize: 46,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'ml of your ${fmtNum(goal)} ml goal',
                  style: hint(context, 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Pill(
            left > 0
                ? '$pct% logged · $left ml to your goal'
                : 'Goal reached. Nice and steady.',
          ),
        ),
        const SectionTitle('Log a glass'),
        Row(
          children: [
            for (final ml in const [150, 250, 500]) ...[
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _log(data, ml),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: ml == _last ? context.accent : context.soft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.add,
                          size: 18,
                          color: ml == _last ? Colors.white : context.accent,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$ml ml',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: ml == _last ? Colors.white : context.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (ml != 500) const SizedBox(width: 10),
            ],
          ],
        ),
        Center(
          child: TextButton(
            onPressed: () => showWaterLogDialog(context, day: td),
            child: const Text('+ Add a custom amount'),
          ),
        ),
        SectionTitle(
          "Today's water",
          action: 'View history →',
          onAction: () => context.push('/water/history'),
        ),
        if (logs.isEmpty)
          Text(
            'No glasses logged yet. One sip at a time.',
            style: hint(context),
          )
        else
          GroupCard(
            children: [
              for (final l in logs)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.water_drop_outlined,
                        size: 18,
                        color: context.accent,
                      ),
                      const SizedBox(width: 10),
                      Text(timeOf(l.at)),
                      const Spacer(),
                      Text(
                        '+${l.ml} ml',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_horiz, color: context.muted),
                        onSelected: (v) {
                          if (v == 'edit') {
                            showWaterLogDialog(context, log: l, day: td);
                          } else {
                            data.deleteWater(l.id);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'del', child: Text('Delete')),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        const SizedBox(height: 16),
        Text(
          'Your goal is personal and editable. Needs vary with your body, activity and circumstances.',
          style: hint(context, 12),
        ),
      ],
    );
  }
}
