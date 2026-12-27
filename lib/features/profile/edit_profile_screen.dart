import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../data/catalog.dart';
import '../../services/app_data.dart';
import '../../services/auth_service.dart';
import 'profile_tab.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late String _style;
  late String _zone;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthService>();
    final data = context.read<AppData>();
    _name = TextEditingController(text: auth.user?.displayName ?? '');
    _email = TextEditingController(text: auth.user?.email ?? '');
    _name.addListener(() => setState(() {}));
    _style = workStyles.contains(data.workStyle)
        ? data.workStyle
        : workStyles.first;
    _zone = timeZones.contains(data.timezone) ? data.timezone : timeZones.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      toast(context, 'Enter your name');
      return;
    }
    final auth = context.read<AuthService>();
    final data = context.read<AppData>();
    setState(() => _busy = true);
    var err = await auth.updateName(name);
    data.saveProfile(name: name, workStyle: _style, zone: _zone);
    String? msg;
    final newEmail = _email.text.trim();
    if (err == null && newEmail.isNotEmpty && newEmail != auth.user?.email) {
      if (!mounted) return;
      final pw = await askPassword(
        context,
        title: 'Confirm your password',
        body: 'To change your email, enter your current password.',
      );
      if (pw != null && pw.isNotEmpty) {
        err = await auth.changeEmail(newEmail, pw);
        if (err == null) {
          msg =
              'We sent a verification link to $newEmail. Your email changes once you confirm it.';
        }
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      toast(context, err);
      return;
    }
    toast(context, msg ?? 'Profile saved');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().user;
    final verified = user?.emailVerified ?? false;

    return SubScreen(
      title: 'Edit profile',
      bottom: AppButton(
        'Save changes',
        icon: Icons.check,
        busy: _busy,
        onPressed: _save,
      ),
      children: [
        Row(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.soft,
                shape: BoxShape.circle,
              ),
              child: Text(
                initialsOf(_name.text, user?.email ?? ''),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: context.accent,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your personal space',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Initials are used for your avatar.',
                    style: hint(context, 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        const FieldLabel('Full name'),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
        ),
        const FieldLabel('Email address'),
        TextField(controller: _email, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 6),
        Text(
          'Changing your email requires verification.',
          style: hint(context, 12),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: verified
              ? const Pill('Email verified', icon: Icons.check)
              : InkWell(
                  onTap: () async {
                    final err = await context
                        .read<AuthService>()
                        .sendVerification();
                    if (context.mounted) {
                      toast(context, err ?? 'Verification email sent');
                    }
                  },
                  child: const Pill(
                    'Email not verified · Send link',
                    icon: Icons.mail_outline,
                  ),
                ),
        ),
        const FieldLabel('Work or study style · Optional'),
        DropdownButtonFormField<String>(
          initialValue: _style,
          isExpanded: true,
          items: [
            for (final s in workStyles)
              DropdownMenuItem(value: s, child: Text(s)),
          ],
          onChanged: (v) => setState(() => _style = v ?? _style),
        ),
        const FieldLabel('Time zone'),
        DropdownButtonFormField<String>(
          initialValue: _zone,
          isExpanded: true,
          items: [
            for (final z in timeZones)
              DropdownMenuItem(value: z, child: Text(z)),
          ],
          onChanged: (v) => setState(() => _zone = v ?? _zone),
        ),
        const SizedBox(height: 6),
        Text(
          'Workday reminders follow your local time zone.',
          style: hint(context, 12),
        ),
        const SizedBox(height: 16),
        const InfoBox(
          "Only the basics. We don't need your weight, medical history or body measurements.",
        ),
      ],
    );
  }
}
