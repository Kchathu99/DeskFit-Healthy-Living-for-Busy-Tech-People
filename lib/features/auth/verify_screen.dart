import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../services/auth_service.dart';

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});
  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _verify() async {
    if (_code.text.length != 6) {
      _snack('Enter the 6-digit code');
      return;
    }
    setState(() => _busy = true);
    // TODO: connect to a real code check (see notes after Step 6).
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _busy = false);
    _snack('Demo only: not connected to a backend yet');
  }

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthService>().user?.email ?? 'your email';
    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthIconTile(Icons.mail_outline),
              const SizedBox(height: 20),
              const Text(
                'Check your inbox.',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'We sent a 6-digit code to $email. Enter it below to finish setting up.',
              ),
              const SizedBox(height: 24),
              const Text(
                'Verification code',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Stack(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (int i = 0; i < 6; i++)
                        Container(
                          width: 46,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: i == _code.text.length
                                  ? kGreen
                                  : const Color(0xFFE5E0D2),
                              width: i == _code.text.length ? 2 : 1,
                            ),
                          ),
                          child: Text(
                            i < _code.text.length ? _code.text[i] : '',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  // Invisible field that receives the typing.
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _code,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        showCursor: false,
                        enableInteractiveSelection: false,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(counterText: ''),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Your code expires in 10 minutes.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 24),
              BusyButton(
                label: 'Verify email',
                busy: _busy,
                onPressed: _verify,
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                  backgroundColor: kGreenSoft,
                  foregroundColor: kGreen,
                  minimumSize: const Size.fromHeight(54),
                ),
                onPressed: () => _snack('Demo only: resend not connected yet'),
                child: const Text('Resend code'),
              ),
              Center(
                child: TextButton(
                  onPressed: () => context.read<AuthService>().signOut(),
                  child: const Text('Use a different email'),
                ),
              ),
              const SizedBox(height: 8),
              const InfoBox(
                'No email yet? Check spam or wait a minute before resending. Only the latest code will work.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
