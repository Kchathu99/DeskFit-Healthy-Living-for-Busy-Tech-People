import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late AppSettings _s = context.read<AppData>().settings;

  Future<void> _pick(String key, String current) async {
    final t = await showTimePicker(
      context: context,
      initialTime: parseTime(current),
    );
    if (t != null) setState(() => _s = _s.put(key, hhmm(t)));
  }

  void _toggleDay(int d) {
    final days = [..._s.workdays];
    days.contains(d) ? days.remove(d) : days.add(d);
    setState(() => _s = _s.put('workdays', days..sort()));
  }

  void _save() {
    final a = parseTime(_s.startWork);
    final b = parseTime(_s.finishWork);
    if (a.hour * 60 + a.minute >= b.hour * 60 + b.minute) {
      toast(context, 'Finish time needs to be after start time');
      return;
    }
    if (_s.workdays.isEmpty) {
      toast(context, 'Pick at least one workday');
      return;
    }
    context.read<AppData>().saveSettings(_s);
    toast(context, 'Schedule saved');
    context.pop();
  }

  Widget _time(String label, String value, String key) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _pick(key, value),
          child: InputDecorator(
            decoration: const InputDecoration(suffixIcon: Icon(Icons.schedule)),
            child: Text(value),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final remind = remindOptions.contains(_s.remindEvery) ? _s.remindEvery : 60;

    return SubScreen(
      title: 'Your reminder schedule',
      bottom: AppButton('Save schedule', icon: Icons.check, onPressed: _save),
      children: [
        Text(
          'A rhythm that works around your work. All reminders are optional.',
          style: hint(context, 13.5),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _time('Start work', _s.startWork, 'startWork'),
            const SizedBox(width: 12),
            _time('Finish work', _s.finishWork, 'finishWork'),
          ],
        ),
        const SectionTitle('Workdays'),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 7; i++)
              GestureDetector(
                onTap: () => _toggleDay(i + 1),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _s.workdays.contains(i + 1)
                        ? context.accent
                        : context.soft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    letters[i],
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _s.workdays.contains(i + 1)
                          ? Colors.white
                          : context.muted,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Selected: ${daysLabel(_s.workdays)}', style: hint(context, 12)),
        const FieldLabel('Remind me every'),
        DropdownButtonFormField<int>(
          initialValue: remind,
          items: [
            for (final m in remindOptions)
              DropdownMenuItem(value: m, child: Text('$m minutes')),
          ],
          onChanged: (v) => setState(() => _s = _s.put('remindEvery', v ?? 60)),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'For stand, eye-rest and hydration reminders.',
            style: hint(context, 12),
          ),
        ),
        const SectionTitle('Choose your gentle nudges'),
        GroupCard(
          children: [
            SwitchRow(
              title: 'Stand & move',
              subtitle: 'Take a short movement break',
              value: _s.nudgeStand,
              onChanged: (v) => setState(() => _s = _s.put('nudgeStand', v)),
            ),
            SwitchRow(
              title: 'Rest your eyes',
              subtitle: 'Look away from your screen',
              value: _s.nudgeEyes,
              onChanged: (v) => setState(() => _s = _s.put('nudgeEyes', v)),
            ),
            SwitchRow(
              title: 'Hydrate',
              subtitle: 'A moment to check in with thirst',
              value: _s.nudgeHydrate,
              onChanged: (v) => setState(() => _s = _s.put('nudgeHydrate', v)),
            ),
            SwitchRow(
              title: 'Meal break',
              subtitle: 'Step away and refuel',
              value: _s.nudgeMeal,
              onChanged: (v) => setState(() => _s = _s.put('nudgeMeal', v)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        InfoBox(
          _s.allowNotif
              ? 'Notifications are on in DeskFit. You can change this anytime in Notifications.'
              : 'Notifications are paused in DeskFit. Turn them on in Notifications to get reminders.',
        ),
      ],
    );
  }
}
