import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/ui.dart';
import '../../models/models.dart';
import '../../services/app_data.dart';

/// Add a water log for [day], or edit/delete an existing [log].
Future<void> showWaterLogDialog(
  BuildContext context, {
  WaterLog? log,
  required DateTime day,
}) async {
  final data = context.read<AppData>();
  final ctrl = TextEditingController(text: '${log?.ml ?? 250}');
  var time = TimeOfDay.fromDateTime(log?.at ?? DateTime.now());
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: Text(log == null ? 'Add a log' : 'Edit log'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (ml)'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final t = await showTimePicker(context: ctx, initialTime: time);
                if (t != null) setS(() => time = t);
              },
              icon: const Icon(Icons.schedule),
              label: Text(hhmm(time)),
            ),
          ],
        ),
        actions: [
          if (log != null)
            TextButton(
              onPressed: () {
                data.deleteWater(log.id);
                Navigator.pop(ctx);
              },
              child: const Text('Delete'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final ml = int.tryParse(ctrl.text.trim());
              if (ml == null || ml < 1 || ml > 5000) {
                toast(ctx, 'Enter an amount between 1 and 5000 ml');
                return;
              }
              final at = DateTime(
                day.year,
                day.month,
                day.day,
                time.hour,
                time.minute,
              );
              if (log == null) {
                data.addWater(ml, at);
              } else {
                data.updateWater(log.id, ml, at);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
