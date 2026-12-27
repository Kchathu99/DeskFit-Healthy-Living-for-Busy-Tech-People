import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late AppSettings _s = context.read<AppData>().settings;

  Widget _sw(String title, String sub, String key, bool value) => SwitchRow(
    title: title,
    subtitle: sub,
    value: value,
    onChanged: (v) => setState(() => _s = _s.put(key, v)),
  );

  @override
  Widget build(BuildContext context) {
    return SubScreen(
      title: 'Notifications',
      bottom: AppButton(
        'Save preferences',
        icon: Icons.check,
        onPressed: () {
          context.read<AppData>().saveSettings(_s);
          toast(context, 'Preferences saved');
          context.pop();
        },
      ),
      children: [
        Text(
          "Helpful nudges, never noise. Choose what you'd like to hear from us.",
          style: hint(context, 13.5),
        ),
        const SizedBox(height: 16),
        AppCard(
          color: context.soft,
          child: Row(
            children: [
              Icon(
                _s.allowNotif
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                color: context.accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _s.allowNotif
                          ? 'Notifications allowed'
                          : 'Notifications paused',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Your choices are saved to your account.',
                      style: hint(context, 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('Your preferences'),
        GroupCard(
          children: [
            _sw(
              'Allow DeskFit notifications',
              'Turn all optional reminders on or off',
              'allowNotif',
              _s.allowNotif,
            ),
            _sw(
              'IT Work Mode reminders',
              'Stand, eyes, water & meal breaks',
              'workReminders',
              _s.workReminders,
            ),
            _sw(
              'Planned workout',
              'At the workout time in your planner',
              'plannedWorkout',
              _s.plannedWorkout,
            ),
            _sw(
              'Weekly reflection',
              'A quiet recap on Sunday evening',
              'weeklyReflection',
              _s.weeklyReflection,
            ),
            _sw('Sounds', 'Keep reminders silent', 'sounds', _s.sounds),
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          onTap: () => context.push('/schedule'),
          child: Row(
            children: [
              Icon(Icons.schedule, color: context.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Workday reminder schedule',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${daysLabel(_s.workdays)} · ${_s.startWork}–${_s.finishWork} · Every ${_s.remindEvery} min',
                      style: hint(context, 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: context.muted),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const InfoBox(
          "If a reminder is turned off, we'll ask before enabling it. Nothing is sent until you allow it.",
        ),
      ],
    );
  }
}
