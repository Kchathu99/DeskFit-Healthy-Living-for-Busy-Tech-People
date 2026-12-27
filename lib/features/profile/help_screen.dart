import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui.dart';
import '../../services/app_data.dart';

const _faqs = <(String, String)>[
  (
    'How do I change my water goal?',
    'Open Hydration from Home, then tap Edit goal. Set an amount that is right for you and save. You can update it anytime.',
  ),
  (
    'Why am I not getting reminders?',
    'Check that Notifications is on, IT Work Mode is enabled, and today is one of your workdays in the reminder schedule.',
  ),
  (
    'Can I adapt a workout?',
    'Yes. During a session tap Adapt for ideas, or Skip any movement. Stop if you feel pain, dizzy or unwell.',
  ),
  (
    'How do I plan a meal?',
    'Open a recipe in Meals and tap Add to my plan. Pick the day, slot and time, then save.',
  ),
  (
    'What counts as a daily habit?',
    'Your planned meals, a desk break, your water goal and your movement time. You can change these in Daily goals.',
  ),
];

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});
  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  static const _topics = [
    'An idea for DeskFit',
    "Something isn't working",
    'Account help',
    'Other',
  ];
  final _search = TextEditingController();
  final _msg = TextEditingController();
  String _topic = _topics.first;
  bool _busy = false;

  @override
  void dispose() {
    _search.dispose();
    _msg.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msg.text.trim();
    if (text.length < 3) {
      toast(context, 'Write a short message first');
      return;
    }
    setState(() => _busy = true);
    final ok = await context.read<AppData>().sendFeedback(_topic, text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) _msg.clear();
    toast(
      context,
      ok
          ? 'Thank you. Your feedback was sent.'
          : "Couldn't send. Check your connection and try again.",
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final faqs = _faqs
        .where((f) => q.isEmpty || '${f.$1} ${f.$2}'.toLowerCase().contains(q))
        .toList();

    return SubScreen(
      title: 'A little help?',
      children: [
        Text(
          'Find an answer or tell us what could feel better.',
          style: hint(context, 13.5),
        ),
        const FieldLabel('Search help'),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search questions',
            suffixIcon: Icon(Icons.search),
          ),
        ),
        const SectionTitle('Good questions'),
        if (faqs.isEmpty)
          Text(
            'No matches. Try different words, or send us a note below.',
            style: hint(context),
          )
        else
          GroupCard(
            children: [
              for (final f in faqs)
                Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    expandedAlignment: Alignment.centerLeft,
                    title: Text(
                      f.$1,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: [Text(f.$2, style: hint(context, 13))],
                  ),
                ),
            ],
          ),
        const SectionTitle('Share your feedback'),
        const FieldLabel('Topic'),
        DropdownButtonFormField<String>(
          initialValue: _topic,
          isExpanded: true,
          items: [
            for (final t in _topics) DropdownMenuItem(value: t, child: Text(t)),
          ],
          onChanged: (v) => setState(() => _topic = v ?? _topic),
        ),
        const FieldLabel('Your message'),
        TextField(
          controller: _msg,
          minLines: 4,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: "What's working well? What could be easier?",
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Please don't include medical or sensitive information.",
          style: hint(context, 12),
        ),
        const SizedBox(height: 16),
        AppButton(
          'Send feedback',
          icon: Icons.send,
          busy: _busy,
          onPressed: _send,
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            'Need account help? support@deskfit.app',
            style: hint(context, 12),
          ),
        ),
      ],
    );
  }
}
