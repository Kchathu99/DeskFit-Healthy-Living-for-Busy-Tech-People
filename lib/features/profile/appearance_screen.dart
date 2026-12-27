import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';

class AppearanceScreen extends StatefulWidget {
  const AppearanceScreen({super.key});
  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  late AppSettings _s = context.read<AppData>().settings;

  Widget _mini(Color bg, Color card, Color bar) => Container(
    padding: const EdgeInsets.all(8),
    color: bg,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 6,
          width: 26,
          decoration: BoxDecoration(
            color: bar,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: bar,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    ),
  );

  Widget _tile(String key, String label) {
    final on = _s.theme == key;
    final light = _mini(kCream, Colors.white, kGreen);
    final dark = _mini(
      const Color(0xFF111B16),
      const Color(0xFF1B2923),
      const Color(0xFF2E7D5B),
    );
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _s = _s.put('theme', key)),
        child: Column(
          children: [
            Container(
              height: 110,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: on ? context.accent : context.line,
                  width: on ? 2.5 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: key == 'light'
                    ? light
                    : key == 'dark'
                    ? dark
                    : Row(
                        children: [
                          Expanded(child: light),
                          Expanded(child: dark),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  on ? Icons.check_circle : Icons.circle_outlined,
                  size: 16,
                  color: on ? context.accent : context.muted,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SubScreen(
      title: 'Make yourself at home',
      bottom: AppButton(
        'Save appearance',
        icon: Icons.check,
        onPressed: () {
          context.read<AppData>().saveSettings(_s);
          toast(context, 'Appearance saved');
          context.pop();
        },
      ),
      children: [
        Text(
          "Choose a look that's easy on your eyes.",
          style: hint(context, 13.5),
        ),
        const SectionTitle('Appearance'),
        Row(
          children: [
            _tile('light', 'Light'),
            const SizedBox(width: 12),
            _tile('dark', 'Dark'),
            const SizedBox(width: 12),
            _tile('system', 'System'),
          ],
        ),
        const SectionTitle('Reading & comfort'),
        GroupCard(
          children: [
            SwitchRow(
              title: 'Higher contrast',
              subtitle: 'Stronger text and control boundaries',
              value: _s.highContrast,
              onChanged: (v) => setState(() => _s = _s.put('highContrast', v)),
            ),
            SwitchRow(
              title: 'Reduce motion',
              subtitle: 'Keep transitions and celebrations still',
              value: _s.reduceMotion,
              onChanged: (v) => setState(() => _s = _s.put('reduceMotion', v)),
            ),
            SwitchRow(
              title: 'Follow device text size',
              subtitle: 'Use your preferred system text scale',
              value: _s.followTextSize,
              onChanged: (v) =>
                  setState(() => _s = _s.put('followTextSize', v)),
            ),
          ],
        ),
        const SectionTitle('Text preview'),
        AppCard(
          color: context.soft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Small steps. Better habits.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'A calmer workday starts with a little space for you.',
                style: hint(context, 13.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
