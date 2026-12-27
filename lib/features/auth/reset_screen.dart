import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

class ResetScreen extends StatefulWidget {
  const ResetScreen({super.key});
  @override
  State<ResetScreen> createState() => _ResetScreenState();
}

class _ResetScreenState extends State<ResetScreen> {
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _new.addListener(() => setState(() {}));
    _confirm.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _lenOk => _new.text.length >= 12;
  bool get _symOk => RegExp(r'[0-9\W_]').hasMatch(_new.text);
  bool get _matchOk => _new.text.isNotEmpty && _new.text == _confirm.text;

  Future<void> _save() async {
    if (!(_lenOk && _symOk && _matchOk)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please meet all the password rules')),
      );
      return;
    }
    setState(() => _busy = true);
    // TODO: connect to a real reset flow (see notes after Step 6).
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo only: not connected to a backend yet'),
      ),
    );
    context.go('/signin');
  }

  Widget _rule(String text, bool ok) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: ok ? kGreen : Colors.black38,
        ),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 12.5)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthIconTile(Icons.lock_outline),
              const SizedBox(height: 20),
              const Text(
                'A fresh, secure start.',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                "Choose a password you haven't used before for DeskFit.",
              ),
              const SizedBox(height: 24),
              PasswordField(controller: _new, label: 'New password'),
              const SizedBox(height: 16),
              PasswordField(
                controller: _confirm,
                label: 'Confirm new password',
              ),
              const SizedBox(height: 16),
              _rule('At least 12 characters', _lenOk),
              _rule('Includes a number or symbol', _symOk),
              _rule('Both passwords match', _matchOk),
              const SizedBox(height: 16),
              BusyButton(
                label: 'Save new password',
                busy: _busy,
                onPressed: _save,
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  "You'll return to sign in after saving.",
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
