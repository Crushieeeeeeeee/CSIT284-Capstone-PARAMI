import 'package:flutter/material.dart';

import '../models/score_store.dart';
import '../models/standing.dart';
import '../models/team.dart';
import '../widget/add_team_dialog.dart';
import '../widget/empty_state.dart';
import '../widget/fade_slide_in.dart';

class TeamsScreen extends StatelessWidget {
  /// Asks for the admin PIN. Returns true if correct.
  final Future<bool> Function() requirePin;

  const TeamsScreen({super.key, required this.requirePin});

  Future<void> _edit(BuildContext context, Team t) async {
    if (!await requirePin() || !context.mounted) return;
    await showAddTeamDialog(context, existing: t);
  }

  Future<void> _delete(BuildContext context, Team t) async {
    if (!await requirePin() || !context.mounted) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${t.name}?'),
        content: const Text('This also deletes every match this team plays in.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    String msg = 'Team deleted';
    try {
      await store.deleteTeam(t.id);
    } catch (e) {
      msg = 'Failed: $e';
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
        if (store.teams.isEmpty) {
          return const EmptyState(
            icon: Icons.groups_outlined,
            title: 'No teams yet',
            hint: 'Tap Add team to create your first team (admin PIN required).',
          );
        }

        final scheme = Theme.of(context).colorScheme;
        final records = {
          for (final s in computeStandings(store.teams, store.matches))
            s.team.id: s,
        };

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
              child: Text(
                '${store.teams.length} TEAMS',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ),
            for (final (i, t) in store.teams.indexed)
              FadeSlideIn(
                key: ValueKey(t.id),
                index: i,
                child: Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  color: scheme.surfaceContainerLowest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    onTap: () => _edit(context, t),
                    leading: _TeamAvatar(team: t),
                    title: Text(
                      t.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(_record(records[t.id])),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _edit(context, t),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: Icon(Icons.delete_outline, color: scheme.error),
                          onPressed: () => _delete(context, t),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            // Space so the floating button never covers the last card.
            const SizedBox(height: 80),
          ],
        );
      },
    );
  }

  String _record(Standing? s) {
    if (s == null || s.played == 0) return 'No games played yet';
    return '${s.played} played · ${s.wins}W ${s.losses}L · ${s.points} pts';
  }
}

class _TeamAvatar extends StatelessWidget {
  final Team team;
  const _TeamAvatar({required this.team});

  @override
  Widget build(BuildContext context) {
    final color = Color(team.color);
    final onColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    return CircleAvatar(
      radius: 22,
      backgroundColor: color,
      child: Text(
        team.name.isNotEmpty ? team.name[0].toUpperCase() : '?',
        style: TextStyle(
          color: onColor,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    );
  }
}