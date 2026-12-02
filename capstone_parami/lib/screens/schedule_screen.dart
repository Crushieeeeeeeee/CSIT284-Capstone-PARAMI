
import 'package:flutter/material.dart';

import '../models/format.dart';
import '../models/game_match.dart';
import '../models/score_store.dart';
import '../widget/empty_state.dart';
import '../widget/fade_slide_in.dart';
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

  Widget _buildHeader(BuildContext context, int matchCount) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primary,
            scheme.primary.withValues(alpha: 0.65),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'INTRAMURALS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Match Schedule',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Stay updated with all upcoming games.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(
                Icons.sports_score_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '$matchCount scheduled ${matchCount == 1 ? 'match' : 'matches'}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayHeader(BuildContext context, DateTime day) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _dayHeader(day).toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                  ),
            ),
          ),
          Icon(
            Icons.event_rounded,
            size: 18,
            color: scheme.primary,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.error != null) {
          return Center(
            child: Text('Error: ${store.error}'),
          );
        }

        if (!store.ready) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final matches = [...store.matches]
          ..sort((a, b) => a.startTime.compareTo(b.startTime));

        if (matches.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildHeader(context, 0),
              const SizedBox(height: 30),
              const EmptyState(
                icon: Icons.event_busy_outlined,
                title: 'No matches scheduled yet',
                hint: 'Tap Add match to schedule one (admin PIN required).',
              ),
            ],
          );
        }

        // Group matches by calendar day.
        final groups = <DateTime, List<GameMatch>>{};

        for (final match in matches) {
          final day = DateTime(
            match.startTime.year,
            match.startTime.month,
            match.startTime.day,
          );

          groups.putIfAbsent(day, () => []).add(match);
        }

        var index = 0;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FadeSlideIn(
              index: index++,
              dy: 10,
              child: _buildHeader(context, matches.length),
            ),

            const SizedBox(height: 12),

            for (final entry in groups.entries) ...[
              FadeSlideIn(
                key: ValueKey('day-${entry.key}'),
                index: index++,
                dy: 8,
                child: _buildDayHeader(context, entry.key),
              ),

              for (final match in entry.value)
                FadeSlideIn(
                  key: ValueKey(match.id),
                  index: index++,
                  child: MatchCard(
                    match: match,
                    teamA: store.teamById(match.teamAId),
                    teamB: store.teamById(match.teamBId),
                  ),
                ),
            ],

            const SizedBox(height: 90),
          ],
        );
      },
    );
  }
}
