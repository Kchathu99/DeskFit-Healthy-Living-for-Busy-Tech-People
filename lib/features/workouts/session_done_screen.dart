import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';

class SessionDoneScreen extends StatefulWidget {
  final SessionResult result;
  const SessionDoneScreen({super.key, required this.result});
  @override
  State<SessionDoneScreen> createState() => _SessionDoneScreenState();
}

class _SessionDoneScreenState extends State<SessionDoneScreen> {
  static const _feels = ['A little much', 'Just right', 'Very easy'];
  int? _feel;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final day = DateFormat('EEE, MMM d').format(r.start);
    final span = '${timeOf(r.start)}–${timeOf(r.end)}';

    Widget stat(String big, String small) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            big,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            small,
            style: const TextStyle(color: Colors.white70, fontSize: 11.5),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'A moment for you',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: context.soft,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, size: 44, color: context.accent),
              ),
            ),
            const SizedBox(height: 14),
            const Center(child: Pill('SESSION SAVED')),
            const SizedBox(height: 14),
            const Center(
              child: Text(
                'You showed up.',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Your ${r.title.toLowerCase()} is complete. A little movement is time well spent.',
                textAlign: TextAlign.center,
                style: hint(context, 13.5),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: kGreenDark,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      stat('${r.minutes} min', 'Duration'),
                      stat('${r.done} / ${r.total}', 'Exercises'),
                      stat(
                        r.level == 'Beginner' ? 'Gentle' : r.level,
                        'Intensity',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$day · $span · ${r.place}',
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SectionTitle('How did that feel?'),
            AppSegmented(
              options: _feels,
              index: _feel ?? -1,
              onChanged: (i) {
                setState(() => _feel = i);
                context.read<AppData>().setSessionFeel(r.id, _feels[i]);
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Your check-in is just for you. Adjust next time if you need to.',
              style: hint(context, 12),
            ),
            const SizedBox(height: 22),
            AppButton(
              'Back to today',
              icon: Icons.arrow_forward,
              onPressed: () => goTab(context, 0),
            ),
            const SizedBox(height: 10),
            AppButton(
              'View my progress',
              tonal: true,
              onPressed: () => goTab(context, 3),
            ),
          ],
        ),
      ),
    );
  }
}
