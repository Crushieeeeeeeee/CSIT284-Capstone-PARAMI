import 'package:flutter/material.dart';

import '../models/bonus_store.dart';
import '../models/team.dart';
import 'animated_count.dart';

String _signed(int v) => v > 0 ? '+$v' : '$v';

/// Dialog to adjust Points / Played / Wins / Losses for one team.
Future<void> showBonusPointsDialog(BuildContext context, Team team) async {
  final start = bonusStore.entry(team.id);
  int points = start.points;
  int played = start.played;
  int wins = start.wins;
  int losses = start.losses;

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final scheme = Theme.of(ctx).colorScheme;

        Widget stepper(String label, int value, void Function(int) apply) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(label,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                IconButton.filledTonal(
                  onPressed: () => setLocal(() => apply(-1)),
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 52,
                  child: Center(
                    child: AnimatedCount(
                      _signed(value),
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                  ),
                ),
                IconButton.filled(
                  onPressed: () => setLocal(() => apply(1)),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          );
        }

        return AlertDialog(
          title: Text('Adjust standings · ${team.name}'),
          content: SizedBox(
            width: 340,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Added on top of the team\'s match results. '
                    'Changing W or L also changes P.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  stepper('Points (PTS)', points, (d) => points += d),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final n in [2, 3, 5])
                        ActionChip(
                          label: Text('+$n'),
                          onPressed: () => setLocal(() => points += n),
                        ),
                    ],
                  ),
                  const Divider(height: 24),
                  stepper('Played (P)', played, (d) => played += d),
                  stepper('Wins (W)', wins, (d) {
                    wins += d;
                    played += d;
                  }),
                  stepper('Losses (L)', losses, (d) {
                    losses += d;
                    played += d;
                  }),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setLocal(() {
                        points = 0;
                        played = 0;
                        wins = 0;
                        losses = 0;
                      }),
                      child: const Text('Reset all to 0'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    ),
  );

  if (ok != true) return;
  String msg = 'Standings updated';
  try {
    await bonusStore.set(
      team.id,
      BonusEntry(
        points: points,
        played: played,
        wins: wins,
        losses: losses,
      ),
    );
  } catch (e) {
    msg = 'Failed: $e';
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}