import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ui.dart';
import '../../services/app_data.dart';
import 'log_dialog.dart';

class WaterHistoryScreen extends StatefulWidget {
  final DateTime? initial;
  const WaterHistoryScreen({super.key, this.initial});
  @override
  State<WaterHistoryScreen> createState() => _WaterHistoryScreenState();
}

class _WaterHistoryScreenState extends State<WaterHistoryScreen> {
  late DateTime _sel = widget.initial ?? today();

  Future<void> _pick() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _sel,
      firstDate: addDays(today(), -365),
      lastDate: today(),
    );
    if (d != null) setState(() => _sel = dayOnly(d));
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final goal = data.waterGoal;
    final total = data.waterOn(_sel);
    final logs = data.waterLogsOn(_sel);
    final prev = addDays(_sel, -1);
    final prevMl = data.waterOn(prev);

    return SubScreen(
      title: 'Water history',
      actions: [
        IconButton(
          onPressed: _pick,
          icon: const Icon(Icons.calendar_month_outlined),
        ),
      ],
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat('MMMM yyyy').format(_sel),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (!sameDay(_sel, today()))
              InkWell(
                onTap: () => setState(() => _sel = today()),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    'Today',
                    style: TextStyle(
                      color: context.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        WeekStrip(
          selected: _sel,
          onSelect: (d) {
            if (!d.isAfter(today())) setState(() => _sel = d);
          },
        ),
        const SizedBox(height: 16),
        AppCard(
          color: context.soft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(longDay(_sel).toUpperCase(), style: hint(context, 11)),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      fmtMl(total),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${logs.length} water log${logs.length == 1 ? '' : 's'}',
                    style: hint(context, 12),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Personal goal: ${fmtMl(goal)} · ${goal == 0 ? 0 : (total * 100 / goal).round()}% logged',
                style: hint(context, 12),
              ),
            ],
          ),
        ),
        SectionTitle(
          'Your glasses, logged',
          action: '+ Add log',
          onAction: () => showWaterLogDialog(context, day: _sel),
        ),
        if (logs.isEmpty)
          Text('Nothing logged for this day.', style: hint(context))
        else
          GroupCard(
            children: [
              for (final l in logs)
                InkWell(
                  onTap: () => showWaterLogDialog(context, log: l, day: _sel),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.water_drop_outlined,
                          size: 18,
                          color: context.accent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                timeOf(l.at),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Quick add · Water',
                                style: hint(context, 11.5),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${l.ml} ml',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: context.muted,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        SectionTitle('${dayRelative(prev)} · ${shortDay(prev)}'),
        AppCard(
          onTap: () => setState(() => _sel = prev),
          child: Row(
            children: [
              Icon(
                prevMl >= goal && goal > 0
                    ? Icons.check_circle_outline
                    : Icons.water_drop_outlined,
                color: context.accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  prevMl == 0
                      ? 'Nothing logged'
                      : '${fmtMl(prevMl)}${prevMl >= goal && goal > 0 ? ' · Personal goal reached' : ''}',
                ),
              ),
              Icon(Icons.chevron_right, color: context.muted),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Forgot a glass? Add or edit a log for the selected day.',
          style: hint(context, 12),
        ),
      ],
    );
  }
}
