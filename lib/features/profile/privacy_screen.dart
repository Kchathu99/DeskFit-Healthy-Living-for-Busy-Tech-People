import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../services/app_data.dart';
import '../../services/auth_service.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});
  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _busy = false;

  Future<void> _export() async {
    final ok = await context.read<AppData>().requestExport();
    if (!mounted) return;
    toast(
      context,
      ok
          ? "Request received. We'll prepare a copy of your records."
          : "Couldn't send your request. Check your connection and try again.",
    );
  }

  void _policy() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
          children: [
            const Text(
              'Privacy policy',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            const Text(
              'What DeskFit stores: your name and email, your water, meal and workout records, your goals, and your app preferences.\n\n'
              'What DeskFit does not ask for: your weight, medical history, body measurements, contacts or location.\n\n'
              'Your control: you can edit your records any time, request a copy of your data, or delete your account and data from this screen.\n\n'
              '[Replace this summary with your full privacy policy before publishing the app.]',
              style: TextStyle(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final pw = await askPassword(
      context,
      title: 'Delete account & data?',
      body: "This removes your account and all your records. It can't be undone. Enter your password to confirm.",
      action: 'Delete',
    );
    if (pw == null || pw.isEmpty || !mounted) return;
    final auth = context.read<AuthService>();
    final data = context.read<AppData>();
    setState(() => _busy = true);
    final err = await auth.reauth(pw);
    if (err != null) {
      if (mounted) {
        setState(() => _busy = false);
        toast(context, err);
      }
      return;
    }
    try {
      await data.deleteAllData().timeout(const Duration(seconds: 30));
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        toast(
          context,
          "Couldn't remove your records. Check your connection and try again.",
        );
      }
      return;
    }
    final err2 = await auth.deleteUser();
    if (mounted) {
      setState(() => _busy = false);
      if (err2 != null) toast(context, err2);
    }
  }

  Widget _fact(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(body, style: hint(context, 12.5)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SubScreen(
      title: 'Your data. Your choice.',
      children: [
        AppCard(
          color: context.soft,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, color: context.accent),
              const SizedBox(height: 14),
              const Text(
                'Simple habits, private by design.',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your account details, preferences and habit logs help DeskFit show your personal routine.',
                style: hint(context, 12.5),
              ),
            ],
          ),
        ),
        const SectionTitle('The short version'),
        _fact(
          'What is saved',
          'Your name, email, plans, water logs, workouts and reminder preferences.',
        ),
        _fact(
          'What is optional',
          'Work style and all reminders. DeskFit does not need access to your contacts or location.',
        ),
        _fact(
          'You stay in control',
          'Review, export or remove your data at any time. We don\'t sell your personal information.',
        ),
        const SizedBox(height: 4),
        GroupCard(
          children: [
            NavRow(
              icon: Icons.download_outlined,
              title: 'Export my data',
              subtitle: 'Request a copy of your records',
              onTap: _export,
            ),
            NavRow(
              icon: Icons.description_outlined,
              title: 'Read the full privacy policy',
              onTap: _policy,
            ),
            NavRow(
              icon: Icons.delete_outline,
              title: _busy ? 'Deleting…' : 'Delete account & data',
              subtitle: 'Review what will be removed first',
              iconBg: context.peach,
              iconFg: const Color(0xFFD9534F),
              titleColor: const Color(0xFFD9534F),
              onTap: _busy ? null : _delete,
            ),
          ],
        ),
        const SizedBox(height: 16),
        const InfoBox(
          'DeskFit supports general wellness. It does not diagnose, treat or replace medical advice. Ask a qualified professional for personal health guidance.',
        ),
      ],
    );
  }
}
