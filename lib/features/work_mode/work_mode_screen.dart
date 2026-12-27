import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';
import '../../services/app_data.dart';

class WorkModeScreen extends StatelessWidget {
  const WorkModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppData>();
    final s = data.settings;
    final nudge = data.nextNudge();
    final paused =
        s.pausedUntil != null && s.pausedUntil!.isAfter(DateTime.now());
    final mins = nudge == null
        ? 0
        : nudge.at.difference(DateTime.now()).inMinutes;
    final included = <String>[
      if (s.nudgeStand) 'Stand & move',
      if (s.nudgeEyes) 'Rest eyes',
      if (s.nudgeHydrate) 'Hydrate',
      if (s.nudgeMeal) 'Meal break',
    ];

    return SubScreen(
      title: 'IT Work Mode',
      children: [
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
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.desktop_windows_outlined,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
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
                      s.workModeOn ? '● ENABLED' : '○ OFF',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Switch(
                    value: s.workModeOn,
                    onChanged: (v) => data.saveSettings(s.put('workMode', v)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Keep your focus.\nMake room for breaks.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Gentle, optional nudges during your workday.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (s.workModeOn && paused)
          AppCard(
            color: context.peach,
            child: Row(
              children: [
                const Icon(Icons.pause_circle_outline, color: kOrange),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Reminders paused until ${timeOf(s.pausedUntil!)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: () => data.saveSettings(s.put('pausedUntil', 0)),
                  child: const Text('Resume'),
                ),
              ],
            ),
          )
        else if (s.workModeOn && nudge != null)
          AppCard(
            color: context.peach,
            child: Row(
              children: [
                const Icon(Icons.alarm, color: kOrange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEXT AT ${timeOf(nudge.at)}${mins < 600 && mins >= 0 ? ' · IN $mins MIN' : ''}',
                        style: hint(context, 10.5),
                      ),
                      Text(
                        nudge.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        nudgeInfo[nudge.title] ?? '',
                        style: hint(context, 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        SectionTitle(
          'Your workday rhythm',
          action: 'Edit schedule',
          onAction: () => context.push('/schedule'),
        ),
        GroupCard(
          children: [
            NavRow(
              icon: Icons.schedule,
              title: '${s.startWork}–${s.finishWork}',
              subtitle:
                  '${daysLabel(s.workdays)} · Every ${s.remindEvery} minutes',
              onTap: () => context.push('/schedule'),
            ),
            NavRow(
              icon: Icons.notifications_none,
              title: s.allowNotif
                  ? 'Notifications allowed'
                  : 'Notifications paused',
              subtitle: 'Quiet, on-device reminders',
              trailing: s.allowNotif ? 'On' : 'Off',
              onTap: () => context.push('/notifications'),
            ),
          ],
        ),
        const SectionTitle('Reminders included'),
        if (included.isEmpty)
          Text(
            'No reminders selected. Choose some in your schedule.',
            style: hint(context),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final n in included) Pill(n, icon: Icons.check)],
          ),
        const SizedBox(height: 16),
        const InfoBox(
          'Need uninterrupted time? Turn Work Mode off above. Your schedule stays saved for next time.',
        ),
        if (s.workModeOn && !paused)
          Center(
            child: TextButton(
              onPressed: () {
                data.saveSettings(
                  s.put(
                    'pausedUntil',
                    DateTime.now()
                        .add(const Duration(hours: 1))
                        .millisecondsSinceEpoch,
                  ),
                );
                toast(context, 'Reminders paused for 1 hour');
              },
              child: const Text('Pause reminders for 1 hour'),
            ),
          ),
      ],
    );
  }
}
