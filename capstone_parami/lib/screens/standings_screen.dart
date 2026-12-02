import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/bonus_store.dart';
import '../models/score_store.dart';
import '../models/standing.dart';
import '../models/team.dart';
import '../widget/animated_count.dart';
import '../widget/bonus_points_dialog.dart';
import '../widget/empty_state.dart';
import '../widget/fade_slide_in.dart';

const _medals = [0xFFFFC107, 0xFFB0BEC5, 0xFFBF8F6B]; // gold, silver, bronze

class StandingsScreen extends StatelessWidget {
  /// Asks for the admin PIN. Returns true if correct.
  final Future<bool> Function() requirePin;

  const StandingsScreen({super.key, required this.requirePin});

  Future<void> _adjust(BuildContext context, Team team) async {
    if (!await requirePin() || !context.mounted) return;
    await showBonusPointsDialog(context, team);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([store, bonusStore]),
      builder: (context, _) {
        if (store.error != null) {
          return Center(child: Text('Error: ${store.error}'));
        }
        if (!store.ready) {
          return const Center(child: CircularProgressIndicator());
        }

        final base = computeStandings(store.teams, store.matches);
        if (base.isEmpty) {
          return const EmptyState(
            icon: Icons.leaderboard_outlined,
            title: 'No teams yet',
            hint: 'Teams added in the Teams tab will show up here.',
          );
        }

        // Re-rank with manual adjustments included.
        int total(Standing s) =>
            s.points + bonusStore.entry(s.team.id).points;
        final rows = [...base]..sort((a, b) {
            final byPts = total(b).compareTo(total(a));
            if (byPts != 0) return byPts;
            final byDiff = b.diff.compareTo(a.diff);
            if (byDiff != 0) return byDiff;
            return base.indexOf(a).compareTo(base.indexOf(b));
          });

        bool active(Standing s) =>
            s.played > 0 || !bonusStore.entry(s.team.id).isZero;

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
                    FadeSlideIn(
                      key: ValueKey(rows[i].team.id),
                      index: i,
                      dy: 10,
                      child: _TeamRow(
                        rank: i + 1,
                        standing: rows[i],
                        adj: bonusStore.entry(rows[i].team.id),
                        active: active(rows[i]),
                        onTap: () => _adjust(context, rows[i].team),
                      ),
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
                'count. Manual adjustments set by the admin are added on top. '
                'Ties are broken by point difference.\n'
                'Tap a team to adjust P, W, L or points (admin PIN required).',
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
      child: AnimatedCount(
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
  final BonusEntry adj;
  final bool active;
  final VoidCallback onTap;

  const _TeamRow({
    required this.rank,
    required this.standing,
    required this.adj,
    required this.active,
    required this.onTap,
  });

  String _signed(int v) => v > 0 ? '+$v' : '$v';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = standing;

    final played = math.max(0, s.played + adj.played);
    final wins = math.max(0, s.wins + adj.wins);
    final losses = math.max(0, s.losses + adj.losses);
    final points = s.points + adj.points;

    final diffText = s.diff > 0 ? '+${s.diff}' : '${s.diff}';
    final diffColor = s.diff > 0
        ? const Color(0xFF2E7D32)
        : (s.diff < 0 ? scheme.error : null);

    final medal = (active && rank <= 3) ? _medals[rank - 1] : null;

    // Small summary of manual changes, e.g. "manual: +2 pts · +1 W"
    final parts = <String>[
      if (adj.points != 0) '${_signed(adj.points)} pts',
      if (adj.played != 0) '${_signed(adj.played)} P',
      if (adj.wins != 0) '${_signed(adj.wins)} W',
      if (adj.losses != 0) '${_signed(adj.losses)} L',
    ];
    final manualColor = adj.points < 0
        ? scheme.error
        : (adj.points > 0
            ? const Color(0xFF2E7D32)
            : scheme.onSurfaceVariant);

    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        color: (rank == 1 && active) ? scheme.primaryContainer : null,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.team.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (parts.isNotEmpty)
                          Text(
                            'manual: ${parts.join(' · ')}',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: manualColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _Stat('$played'),
            _Stat('$wins'),
            _Stat('$losses'),
            _Stat(diffText, width: 44, color: diffColor),
            _Stat('$points', width: 40, bold: true),
          ],
        ),
      ),
    );
  }
}