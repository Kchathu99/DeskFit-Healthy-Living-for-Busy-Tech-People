import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';

class _OnbData {
  final String tag, title, body;
  final IconData icon;
  const _OnbData(this.tag, this.title, this.body, this.icon);
}

const _pages = [
  _OnbData(
    '01 / 03 · FUEL & MOVE',
    'Good food.\nMovement that fits.',
    'Simple meals and short, beginner-friendly workouts. Make room for you, even on busy days.',
    Icons.restaurant,
  ),
  _OnbData(
    '02 / 03 · HYDRATE',
    'A fresh start.\nOne sip at a time.',
    'Set a water goal that works for you. Log a glass in one tap and see your daily rhythm.',
    Icons.water_drop_outlined,
  ),
  _OnbData(
    '03 / 03 · IT WORK MODE',
    'Care for yourself,\nbetween the tabs.',
    'Optional nudges to move, rest your eyes and refuel. Choose your hours, or switch them off anytime.',
    Icons.desktop_windows_outlined,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pages.length - 1) {
      context.push('/signup');
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: kGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.eco, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'DeskFit',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => context.push('/signup'),
                    child: const Text('Skip'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) => _OnbPage(data: _pages[i]),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 6,
                      width: i == _page ? 24 : 6,
                      decoration: BoxDecoration(
                        color: i == _page ? kGreen : kGreenSoft,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _next,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(last ? 'Create my account' : 'Next'),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnbPage extends StatelessWidget {
  final _OnbData data;
  const _OnbPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 260,
            width: double.infinity,
            decoration: BoxDecoration(
              color: kGreenSoft,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(child: Icon(data.icon, size: 96, color: kGreen)),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: kGreenSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              data.tag,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: kGreen,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            data.title,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 12),
          Text(data.body, style: const TextStyle(fontSize: 15, height: 1.5)),
        ],
      ),
    );
  }
}
