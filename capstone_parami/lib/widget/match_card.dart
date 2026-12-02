
import 'package:flutter/material.dart';

import '../models/game_match.dart';
import '../models/team.dart';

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

  String get _statusText {
    return switch (match.status) {
      MatchStatus.upcoming => 'UPCOMING',
      MatchStatus.live => 'LIVE',
      MatchStatus.finalResult => 'FINISHED',
    };
  }

  Color _teamColor(Team? team) {
    if (team == null) return Colors.blueGrey;
    return Color(team.color);
  }

  Widget _buildTeam(
    String name,
    int score,
    Color color,
  ) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.shield_rounded,
              color: color,
              size: 32,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$score',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final isLive = match.status == MatchStatus.live;

    final statusColor = isLive
        ? Colors.red
        : match.status == MatchStatus.finalResult
            ? Colors.green
            : scheme.primary;

    final time = TimeOfDay.fromDateTime(
      match.startTime,
    ).format(context);

    return Card(
      elevation: 2,
      color: scheme.surface,
      margin: const EdgeInsets.symmetric(
        horizontal: 2,
        vertical: 7,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.sports_basketball_rounded,
                      size: 17,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'INTRAMURALS',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    _statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            Row(
              children: [
                _buildTeam(
                  teamA?.name ?? 'Unknown Team',
                  match.scoreA,
                  _teamColor(teamA),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                  ),
                  child: Text(
                    'VS',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),

                _buildTeam(
                  teamB?.name ?? 'Unknown Team',
                  match.scoreB,
                  _teamColor(teamB),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Divider(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
              height: 1,
            ),

            const SizedBox(height: 13),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: scheme.primary,
                ),
                const SizedBox(width: 7),
                Text(
                  time,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
