import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/catalog.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';

class SessionScreen extends StatefulWidget {
  final Workout workout;
  const SessionScreen({super.key, required this.workout});
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late final List<Exercise> _ex = widget.workout.exercises;
  int _i = 0;
  late int _left = _ex[0].minutes * 60;
  int _elapsed = 0;
  bool _paused = false;
  final _skipped = <int>{};
  final _start = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (_paused || !mounted) return;
    _elapsed++;
    _left--;
    if (_left <= 0) {
      _advance();
    } else {
      setState(() {});
    }
  }

  void _advance() {
    if (_i >= _ex.length - 1) {
      _finish();
    } else {
      setState(() {
        _i++;
        _left = _ex[_i].minutes * 60;
      });
    }
  }

  void _skip() {
    _skipped.add(_i);
    _advance();
  }

  void _finish() {
    _timer?.cancel();
    final done = _ex.length - _skipped.length;
    if (done == 0) {
      context.pop();
      return;
    }
    final minutes = math.max(1, (_elapsed / 60).round());
    final w = widget.workout;
    final id = context.read<AppData>().addSession(
      workoutId: w.id,
      title: w.title,
      minutes: minutes,
      exercises: done,
    );
    context.pushReplacement(
      '/session-done',
      extra: SessionResult(
        id: id,
        title: w.title,
        level: w.level,
        place: w.place,
        minutes: minutes,
        done: done,
        total: _ex.length,
        start: _start,
        end: DateTime.now(),
      ),
    );
  }

  Future<void> _close() async {
    setState(() => _paused = true);
    final end = await confirmDialog(
      context,
      title: 'End this workout?',
      body: "That's okay. You can start again whenever you like. This session won't be saved.",
      yes: 'End workout',
      no: 'Keep going',
    );
    if (!mounted) return;
    if (end) {
      context.pop();
    } else {
      setState(() => _paused = false);
    }
  }

  void _adapt() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Make it your own',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            const Text('• Use a smaller range of motion.'),
            const SizedBox(height: 6),
            const Text('• Move more slowly, or hold on to a stable surface.'),
            const SizedBox(height: 6),
            const Text('• Sit down for any standing movement.'),
            const SizedBox(height: 6),
            const Text('• Skip it. That counts as listening to your body.'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.workout;
    final e = _ex[_i];
    const green = Color(0xFF2E7D5B);

    return Scaffold(
      backgroundColor: kGreenDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        w.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _close,
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'EXERCISE ${_i + 1} OF ${_ex.length}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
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
                        '${clock(_elapsed)} elapsed',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var n = 0; n < _ex.length; n++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: n < _i
                                ? kGreenSoft
                                : (n == _i ? kOrange : Colors.white24),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                Center(
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Icon(w.icon, size: 64, color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    e.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    e.cue,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Text(
                    clock(_left),
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Center(
                  child: Text(
                    'remaining · ${e.minutes}-minute exercise',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: green),
                  onPressed: () => setState(() => _paused = !_paused),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_paused ? 'Resume workout' : 'Pause workout'),
                      const SizedBox(width: 8),
                      Icon(_paused ? Icons.play_arrow : Icons.pause, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white12,
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: _adapt,
                        icon: const Icon(Icons.tune, size: 18),
                        label: const Text('Adapt'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white12,
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: _skip,
                        icon: const Icon(Icons.skip_next, size: 18),
                        label: const Text('Skip'),
                      ),
                    ),
                  ],
                ),
                if (_i < _ex.length - 1) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: kOrange,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'UP NEXT',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10.5,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              Text(
                                '${_ex[_i + 1].name} · ${_ex[_i + 1].minutes} min',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    "Stop if you feel pain or unwell. It's okay to finish early.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
