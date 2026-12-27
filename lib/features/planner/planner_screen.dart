import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/router.dart';
import '../../core/ui.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';
import '../home/home_tab.dart';

class PlannerScreen extends StatefulWidget {
  final DateTime? initial;
  const PlannerScreen({super.key, this.initial});
  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  late DateTime _sel = widget.initial ?? today();

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _sel,
      firstDate: addDays(today(), -365),
      lastDate: addDays(today(), 365),
    );
    if (d != null) setState(() => _sel = dayOnly(d));
  }

  Future<void> _addActivity() async {
    final data = context.read<AppData>();
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          children: [
            ListTile(
              leading: const Icon(Icons.self_improvement),
              title: const Text('Desk break'),
              subtitle: const Text('Stand, stretch, look away · 2 min'),
              onTap: () => Navigator.pop(ctx, 'break'),
            ),
            for (final w in workouts)
              ListTile(
                leading: Icon(w.icon),
                title: Text(w.title),
                subtitle: Text(w.meta),
                onTap: () => Navigator.pop(ctx, w.id),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 15, minute: 0),
    );
    if (t == null) return;
    if (choice == 'break') {
      data.addPlan(
        date: _sel,
        time: hhmm(t),
        type: 'break',
        title: 'Stand, stretch, look away',
        subtitle: '2-minute pause',
      );
    } else {
      final w = workoutById(choice)!;
      data.addPlan(
        date: _sel,
        time: hhmm(t),
        type: 'workout',
        refId: w.id,
        title: w.title,
        subtitle: '${w.minutes} min · ${w.level}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final items = data.planOn(_sel);
    final habits = data.habitsOn(_sel);
    final done = habits.where((h) => h.done).length;

    return SubScreen(
      title: 'Daily planner',
      actions: [
        IconButton(
          onPressed: _pickDate,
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
        WeekStrip(selected: _sel, onSelect: (d) => setState(() => _sel = d)),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                longDay(_sel),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Pill('$done of ${habits.length} habits done'),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A quiet day so far',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  'Add a meal or an activity, or start with a gentle suggested day.',
                  style: hint(context),
                ),
                const SizedBox(height: 14),
                AppButton(
                  'Suggest a gentle day',
                  onPressed: () => data.seedDay(_sel),
                ),
              ],
            ),
          )
        else
          for (final p in items) _Row(item: p),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: AppButton(
                '+ Add meal',
                tonal: true,
                onPressed: () => goTab(context, 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                '+ Add activity',
                tonal: true,
                onPressed: _addActivity,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Water is tracked separately. Change your plan anytime.',
            style: hint(context, 12),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final PlanItem item;
  const _Row({required this.item});

  @override
  Widget build(BuildContext context) {
    final data = context.read<AppData>();
    final p = item;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 46,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(p.time, style: hint(context, 12)),
            ),
          ),
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
              onTap: () {
                if (p.type == 'meal' && p.refId.isNotEmpty) {
                  context.push('/meal/${p.refId}');
                } else if (p.type == 'workout' && p.refId.isNotEmpty) {
                  context.push('/workout/${p.refId}');
                }
              },
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          planKind(p),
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
                        Text(
                          '${p.subtitle}${p.done ? ' · Completed' : ''}',
                          style: hint(context, 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: p.done ? 'Mark as not done' : 'Mark as done',
                    onPressed: () => data.setPlanDone(p.id, !p.done),
                    icon: Icon(
                      p.done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: context.accent,
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: context.muted, size: 20),
                    onSelected: (_) => data.deletePlan(p.id),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'del',
                        child: Text('Remove from plan'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
