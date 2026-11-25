import 'package:flutter/material.dart';

import '../models/format.dart';
import '../models/game_match.dart';
import '../models/score_store.dart';
import '../widget/empty_state.dart';
import '../widget/match_card.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  String _dayHeader(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = day.difference(today).inDays;
    final base = formatDay(day);
    if (diff == 0) return 'Today · $base';
    if (diff == 1) return 'Tomorrow · $base';
    if (diff == -1) return 'Yesterday · $base';
    return base;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.error != null) {
          return Center(child: Text('Error: ${store.error}'));
        }
        if (!store.ready) {
          return const Center(child: CircularProgressIndicator());
        }

        final matches = [...store.matches]
          ..sort((a, b) => a.startTime.compareTo(b.startTime));

        if (matches.isEmpty) {
          return const EmptyState(
            icon: Icons.event_busy_outlined,
            title: 'No matches scheduled yet',
            hint: 'Tap Add match to schedule one (admin PIN required).',
          );
        }

        // Group by calendar day.
        final groups = <DateTime, List<GameMatch>>{};
        for (final m in matches) {
          final day =
              DateTime(m.startTime.year, m.startTime.month, m.startTime.day);
          groups.putIfAbsent(day, () => []).add(m);
        }

        final scheme = Theme.of(context).colorScheme;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final entry in groups.entries) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
                child: Text(
                  _dayHeader(entry.key).toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              for (final m in entry.value)
                MatchCard(
                  match: m,
                  teamA: store.teamById(m.teamAId),
                  teamB: store.teamById(m.teamBId),
                ),
            ],
            // Space so the floating button never covers the last card.
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }
}