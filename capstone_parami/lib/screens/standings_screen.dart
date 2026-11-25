import 'package:flutter/material.dart';

import '../models/score_store.dart';
import '../models/standing.dart';
import '../widget/empty_state.dart';

const _medals = [0xFFFFC107, 0xFFB0BEC5, 0xFFBF8F6B]; // gold, silver, bronze

class StandingsScreen extends StatelessWidget {
  const StandingsScreen({super.key});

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

        final rows = computeStandings(store.teams, store.matches);
        if (rows.isEmpty) {
          return const EmptyState(
            icon: Icons.leaderboard_outlined,
            title: 'No teams yet',
            hint: 'Teams added in the Teams tab will show up here.',
          );
        }

        final scheme = Theme.of(context).colorScheme;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 0,
              clipBehavior: Clip.antiAlias,
              color: scheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: scheme.outlineVariant),
              ),
              child: Column(
                children: [
                  const _HeaderRow(),
                  Divider(height: 1, color: scheme.outlineVariant),
                  for (var i = 0; i < rows.length; i++) ...[
                    _TeamRow(
                      rank: i + 1,
                      standing: rows[i],
                      highlight: i == 0 && rows[i].played > 0,
                    ),
                    if (i < rows.length - 1)
                      Divider(height: 1, color: scheme.outlineVariant),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Win = 3 pts, draw = 1 pt, loss = 0. Only matches marked Final '
                'count. Ties are broken by point difference.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String text;
  final double width;
  final bool bold;
  final Color? color;

  const _Stat(this.text, {this.width = 30, this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
    Widget cell(String t, double w) => SizedBox(
        width: w, child: Text(t, textAlign: TextAlign.center, style: style));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          cell('#', 32),
          Expanded(child: Text('TEAM', style: style)),
          cell('P', 30),
          cell('W', 30),
          cell('L', 30),
          cell('+/-', 44),
          cell('PTS', 40),
        ],
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  final int rank;
  final Standing standing;
  final bool highlight;

  const _TeamRow({
    required this.rank,
    required this.standing,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = standing;
    final diffText = s.diff > 0 ? '+${s.diff}' : '${s.diff}';
    final diffColor = s.diff > 0
        ? const Color(0xFF2E7D32)
        : (s.diff < 0 ? scheme.error : null);

    final medal = (s.played > 0 && rank <= 3) ? _medals[rank - 1] : null;

    return Container(
      color: highlight ? scheme.primaryContainer : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Center(
              child: medal != null
                  ? CircleAvatar(
                      radius: 12,
                      backgroundColor: Color(medal),
                      child: Text(
                        '$rank',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    )
                  : Text('$rank',
                      style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 10,
                  backgroundColor: Color(s.team.color),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    s.team.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          _Stat('${s.played}'),
          _Stat('${s.wins}'),
          _Stat('${s.losses}'),
          _Stat(diffText, width: 44, color: diffColor),
          _Stat('${s.points}', width: 40, bold: true),
        ],
      ),
    );
  }
}