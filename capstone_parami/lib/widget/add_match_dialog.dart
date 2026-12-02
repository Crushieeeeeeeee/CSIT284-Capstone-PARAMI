
import 'package:flutter/material.dart';

import '../models/format.dart';
import '../models/score_store.dart';
import '../models/team.dart';

void _snack(BuildContext context, String msg) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg)),
  );
}

/// Dialog to schedule a new match (Create).
Future<void> showAddMatchDialog(BuildContext context) async {
  // Check if at least 2 teams exist.
  if (store.teams.length < 2) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Not enough teams'),
        content: const Text(
          'Add at least 2 teams in the Teams tab before scheduling a match.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    return;
  }

  // Default teams.
  String a = store.teams[0].id;
  String b = store.teams[1].id;

  final now = DateTime.now();
  DateTime when = DateTime(
    now.year,
    now.month,
    now.day,
    now.hour + 1,
  );

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        DropdownButton<String> picker(
          String value,
          void Function(String) on,
        ) {
          return DropdownButton<String>(
            isExpanded: true,
            value: value,
            items: [
              for (final Team t in store.teams)
                DropdownMenuItem(
                  value: t.id,
                  child: Text(t.name),
                ),
            ],
            onChanged: (v) {
              if (v != null) {
                setLocal(() => on(v));
              }
            },
          );
        }

        return AlertDialog(
          title: const Text('Add match'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              picker(a, (v) => a = v),

              const Text('vs'),

              picker(b, (v) => b = v),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: when,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (d != null) {
                          setLocal(() {
                            when = DateTime(
                              d.year,
                              d.month,
                              d.day,
                              when.hour,
                              when.minute,
                            );
                          });
                        }
                      },
                      child: Text(formatDay(when)),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay.fromDateTime(when),
                        );

                        if (t != null) {
                          setLocal(() {
                            when = DateTime(
                              when.year,
                              when.month,
                              when.day,
                              t.hour,
                              t.minute,
                            );
                          });
                        }
                      },
                      child: Text(formatTime(when)),
                    ),
                  ),
                ],
              ),

              if (a == b)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Pick two different teams',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),

            FilledButton(
              onPressed: a == b
                  ? null
                  : () => Navigator.pop(ctx, true),
              child: const Text('Add'),
            ),
          ],
        );
      },
    ),
  );

  if (ok != true) return;

  try {
    await store.addMatch(a, b, when);
    _snack(context, 'Match added');
  } catch (e) {
    _snack(context, 'Failed: $e');
  }
}
