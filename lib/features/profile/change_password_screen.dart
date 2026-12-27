import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/ui.dart';
import '../../core/widgets.dart';
import '../../services/auth_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _cur = TextEditingController();
  final _new = TextEditingController();
  final _conf = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_cur, _new, _conf]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _cur.dispose();
    _new.dispose();
    _conf.dispose();
    super.dispose();
  }

  bool get _lenOk =>
      _new.text.length >= 12 && RegExp(r'[0-9\W_]').hasMatch(_new.text);
  bool get _diffOk => _new.text.isNotEmpty && _new.text != _cur.text;
  bool get _matchOk => _new.text.isNotEmpty && _new.text == _conf.text;
  bool get _ready => _cur.text.isNotEmpty && _lenOk && _diffOk && _matchOk;

  Future<void> _forgot() async {
    final auth = context.read<AuthService>();
    final email = auth.user?.email;
    if (email == null) return;
    final err = await auth.sendReset(email);
    if (!mounted) return;
    toast(context, err ?? 'We sent a reset link to $email');
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final err = await context.read<AuthService>().changePassword(
      _cur.text,
      _new.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      toast(context, err);
      return;
    }
    toast(context, 'Password updated');
    context.pop();
  }

  Widget _rule(String text, bool ok) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: ok ? context.accent : context.muted,
        ),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 12.5)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SubScreen(
      title: 'Change password',
      bottom: AppButton(
        'Update password',
        icon: Icons.check,
        busy: _busy,
        onPressed: _ready ? _save : null,
      ),
      children: [
        const AuthIconTile(Icons.lock_outline),
        const SizedBox(height: 18),
        const Text(
          'Keep your account\nyours.',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Use a unique password you don't use on other apps.",
          style: hint(context, 13.5),
        ),
        const SizedBox(height: 20),
        PasswordField(controller: _cur, label: 'Current password'),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _forgot,
            child: const Text('Forgot your current password?'),
          ),
        ),
        PasswordField(controller: _new, label: 'New password'),
        const SizedBox(height: 14),
        PasswordField(controller: _conf, label: 'Confirm new password'),
        const SizedBox(height: 16),
        _rule('12+ characters with a number or symbol', _lenOk),
        _rule('Different from your current password', _diffOk),
        _rule('Both new passwords match', _matchOk),
        const SizedBox(height: 10),
        const InfoBox(
          'After saving, your other devices will be asked to sign in again. You stay signed in on this device.',
        ),
      ],
    );
  }
}
