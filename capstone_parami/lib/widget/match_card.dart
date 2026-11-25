import 'package:flutter/material.dart';

import '../models/format.dart';
import '../models/game_match.dart';
import '../models/team.dart';
import 'status_badge.dart';
import 'team_label.dart';

class MatchCard extends StatelessWidget {
  final GameMatch match;
  final Team? teamA;
  final Team? teamB;

  const MatchCard({
    super.key,
    required this.match,
    required this.teamA,
    required this.teamB,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final isLive = match.status == MatchStatus.live;
    final isFinal = match.status == MatchStatus.finalResult;
    final showScore = match.status != MatchStatus.upcoming;
    final aWins = isFinal && match.scoreA > match.scoreB;
    final bWins = isFinal && match.scoreB > match.scoreA;

    TextStyle? scoreStyle(bool dim) => text.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: dim
              ? scheme.outline
              : (isLive ? scheme.primary : scheme.onSurface),
        );

    final Widget center = showScore
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${match.scoreA}', style: scoreStyle(bWins)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('-',
                    style: text.headlineSmall?.copyWith(color: scheme.outline)),
              ),
              Text('${match.scoreB}', style: scoreStyle(aWins)),
            ],
          )
        : Text(
            'VS',
            style: text.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.outline,
            ),
          );

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isLive ? scheme.primary : scheme.outlineVariant,
          width: isLive ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, size: 16, color: scheme.outline),
                    const SizedBox(width: 6),
                    Text(
                      formatTime(match.startTime),
                      style: text.labelLarge
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
                StatusBadge(status: match.status),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: TeamLabel(team: teamA, dimmed: bWins)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: center,
                ),
                Expanded(child: TeamLabel(team: teamB, dimmed: aWins)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}