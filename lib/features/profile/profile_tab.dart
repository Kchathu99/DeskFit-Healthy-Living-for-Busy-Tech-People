import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../services/app_data.dart';
import '../../services/auth_service.dart';

String initialsOf(String name, String fallback) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return fallback.isEmpty ? '?' : fallback[0].toUpperCase();
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _signOut(BuildContext context) async {
    final out = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(Icons.logout, bg: ctx.peach, fg: kOrange, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Sign out of DeskFit?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Your plans and progress will stay saved to your account. You can come back whenever you\'re ready.',
                style: hint(ctx, 13.5),
              ),
              const SizedBox(height: 22),
              AppButton(
                'Stay signed in',
                onPressed: () => Navigator.pop(ctx, false),
              ),
              const SizedBox(height: 10),
              AppButton(
                'Sign out',
                tonal: true,
                onPressed: () => Navigator.pop(ctx, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (out == true && context.mounted) {
      context.read<AuthService>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().user;
    final s = context.watch<AppData>().settings;
    final name = user?.displayName ?? '';
    final email = user?.email ?? '';
    final themeLabel = switch (s.theme) {
      'dark' => 'Dark',
      'system' => 'System',
      _ => 'Light',
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Your space',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 18),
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
                initialsOf(name, email),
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
                  Text(
                    name.isEmpty ? 'DeskFit member' : name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(email, style: hint(context, 12.5)),
                  InkWell(
                    onTap: () => context.push('/profile/edit'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Edit profile →',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: context.accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SectionTitle('Your everyday'),
        GroupCard(
          children: [
            NavRow(
              icon: Icons.tune,
              title: 'Daily goals',
              subtitle: 'Water, meals & movement',
              onTap: () => context.push('/goals'),
            ),
            NavRow(
              icon: Icons.notifications_none,
              title: 'Notifications',
              trailing: s.allowNotif ? 'On' : 'Off',
              onTap: () => context.push('/notifications'),
            ),
            NavRow(
              icon: Icons.palette_outlined,
              title: 'Appearance & accessibility',
              trailing: themeLabel,
              onTap: () => context.push('/appearance'),
            ),
          ],
        ),
        const SectionTitle('Account & support'),
        GroupCard(
          children: [
            NavRow(
              icon: Icons.shield_outlined,
              title: 'Privacy & data',
              onTap: () => context.push('/privacy'),
            ),
            NavRow(
              icon: Icons.lock_outline,
              title: 'Change password',
              onTap: () => context.push('/password'),
            ),
            NavRow(
              icon: Icons.help_outline,
              title: 'Help & feedback',
              onTap: () => context.push('/help'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: () => _signOut(context),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Row(
              children: [
                const Icon(Icons.logout, color: Color(0xFFD9534F), size: 20),
                const SizedBox(width: 10),
                const Text(
                  'Sign out',
                  style: TextStyle(
                    color: Color(0xFFD9534F),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'DeskFit 1.0.0 · Made for healthier workdays\nGeneral wellness support, not medical advice.',
            textAlign: TextAlign.center,
            style: hint(context, 11.5),
          ),
        ),
      ],
    );
  }
}
