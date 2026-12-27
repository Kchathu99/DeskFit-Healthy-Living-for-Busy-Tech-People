import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});
  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  late int _water;
  late AppSettings _s;

  @override
  void initState() {
    super.initState();
    final d = context.read<AppData>();
    _water = d.waterGoal;
    _s = d.settings;
  }

  void _step(int delta) =>
      setState(() => _water = (_water + delta).clamp(500, 6000).toInt());

  Future<void> _type() async {
    final c = TextEditingController(text: '$_water');
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Daily water goal'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Amount (ml)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(c.text.trim())),
            child: const Text('Set'),
          ),
        ],
      ),
    );
    if (v != null) setState(() => _water = v.clamp(500, 6000).toInt());
  }

  void _save() {
    final d = context.read<AppData>();
    d.setWaterGoal(_water);
    d.saveSettings(_s);
    toast(context, 'Goals saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final movement = movementOptions.contains(_s.movementGoal)
        ? _s.movementGoal
        : movementOptions.first;

    return SubScreen(
      title: 'Goals that fit your day',
      bottom: AppButton('Save my goals', icon: Icons.check, onPressed: _save),
      children: [
        Text(
          'Start small. You can change these whenever your routine changes.',
          style: hint(context, 13.5),
        ),
        const SizedBox(height: 16),
        AppCard(
          color: context.soft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.water_drop_outlined,
                    size: 18,
                    color: context.accent,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Personal water goal',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => _step(-100),
                    icon: const Icon(Icons.remove),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: _type,
                      child: Text(
                        fmtMl(_water),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => _step(100),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Adjust in 100 ml steps, or tap the amount to type it.',
                  style: hint(context, 12),
                ),
              ),
            ],
          ),
        ),
        const FieldLabel('Daily movement time'),
        DropdownButtonFormField<int>(
          initialValue: movement,
          items: [
            for (final m in movementOptions)
              DropdownMenuItem(value: m, child: Text('$m minutes')),
          ],
          onChanged: (v) =>
              setState(() => _s = _s.put('movementGoal', v ?? movement)),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'A flexible intention, not a requirement.',
            style: hint(context, 12),
          ),
        ),
        const FieldLabel('Meals to plan each day'),
        DropdownButtonFormField<String>(
          initialValue: mealPlanLabels.containsKey(_s.mealsPlan)
              ? _s.mealsPlan
              : 'bl',
          items: [
            for (final e in mealPlanLabels.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) => setState(() => _s = _s.put('mealsPlan', v ?? 'bl')),
        ),
        const FieldLabel('Desk-break intention'),
        DropdownButtonFormField<int>(
          initialValue: deskBreakOptions.contains(_s.deskBreakGoal)
              ? _s.deskBreakGoal
              : 1,
          items: [
            for (final n in deskBreakOptions)
              DropdownMenuItem(
                value: n,
                child: Text('At least $n mindful break${n == 1 ? '' : 's'}'),
              ),
          ],
          onChanged: (v) =>
              setState(() => _s = _s.put('deskBreakGoal', v ?? 1)),
        ),
        const SizedBox(height: 16),
        const InfoBox(
          "There isn't one water target for everyone. Choose what is appropriate for you and follow any advice from your healthcare professional.",
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'Changes apply to your progress and trends.',
            style: hint(context, 12),
          ),
        ),
      ],
    );
  }
}
