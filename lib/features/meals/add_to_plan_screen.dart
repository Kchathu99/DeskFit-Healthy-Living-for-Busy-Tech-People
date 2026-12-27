import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';
import '../../services/app_data.dart';

class AddToPlanScreen extends StatefulWidget {
  final Meal meal;
  const AddToPlanScreen({super.key, required this.meal});
  @override
  State<AddToPlanScreen> createState() => _AddToPlanScreenState();
}

class _AddToPlanScreenState extends State<AddToPlanScreen> {
  static const _slots = ['breakfast', 'lunch', 'dinner'];
  static const _times = {
    'breakfast': TimeOfDay(hour: 8, minute: 0),
    'lunch': TimeOfDay(hour: 12, minute: 30),
    'dinner': TimeOfDay(hour: 18, minute: 30),
  };
  late DateTime _day = addDays(today(), 1);
  late String _slot = widget.meal.slot;
  late TimeOfDay _time =
      _times[widget.meal.slot] ?? const TimeOfDay(hour: 12, minute: 30);

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  void _save() {
    final m = widget.meal;
    context.read<AppData>().addPlan(
      date: _day,
      time: hhmm(_time),
      type: 'meal',
      slot: _slot,
      refId: m.id,
      title: m.name,
      subtitle: '${m.prepMin} min prep',
    );
    final label = '${DateFormat('EEEE').format(_day)}\'s $_slot';
    final nav = GoRouter.of(context);
    final dayKey = dateKey(_day);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Saved to $label'),
          action: SnackBarAction(
            label: 'View',
            onPressed: () => nav.push('/planner?date=$dayKey'),
          ),
        ),
      );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final m = widget.meal;
    final existing = data
        .planOn(_day)
        .where((p) => p.type == 'meal' && p.slot == _slot)
        .toList();
    final dayName = DateFormat('EEEE').format(_day);

    return SubScreen(
      title: 'Add to your plan',
      bottom: AppButton(
        "Save to $dayName's $_slot",
        icon: Icons.check,
        onPressed: _save,
      ),
      children: [
        AppCard(
          child: Row(
            children: [
              ThumbIcon(m.icon, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${m.prepMin} min · 1 serving',
                      style: hint(context, 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Make $_slot one less thing to think about.',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        SectionTitle(
          'Choose a day',
          action: DateFormat('MMMM yyyy').format(_day),
        ),
        WeekStrip(selected: _day, onSelect: (d) => setState(() => _day = d)),
        const SizedBox(height: 8),
        Text(
          '${longDay(_day)} · ${dayRelative(_day)}',
          style: hint(context, 12),
        ),
        const FieldLabel('Meal slot'),
        AppSegmented(
          options: const ['Breakfast', 'Lunch', 'Dinner'],
          index: _slots.indexOf(_slot),
          onChanged: (i) => setState(() {
            _slot = _slots[i];
            _time = _times[_slot]!;
          }),
        ),
        const FieldLabel('Meal time'),
        InkWell(
          onTap: _pickTime,
          child: InputDecorator(
            decoration: const InputDecoration(suffixIcon: Icon(Icons.schedule)),
            child: Text(hhmm(_time)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'This time is for your planner, not a reminder.',
          style: hint(context, 12),
        ),
        const SizedBox(height: 16),
        InfoBox(
          existing.isEmpty
              ? '${cap2(_slot)} is open on this day. Your recipe will be saved to $dayName\'s plan.'
              : '${cap2(_slot)} already has ${existing.first.title} on this day. This will be added alongside it.',
        ),
      ],
    );
  }
}

String cap2(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
