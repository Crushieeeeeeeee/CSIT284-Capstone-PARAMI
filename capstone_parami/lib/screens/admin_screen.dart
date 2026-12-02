import 'package:flutter/material.dart';

import '../models/format.dart';
import '../models/game_match.dart';
import '../models/score_store.dart';
import '../models/team.dart';
import '../widget/add_match_dialog.dart';
import '../widget/add_team_dialog.dart';
import '../widget/score_control.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String? _selectedId;

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _run(Future<void> Function() action, String okMsg) async {
    try {
      await action();
      _snack(okMsg);
    } catch (e) {
      _snack('Failed: $e');
    }
  }

  Future<bool> _confirm(String title, String body) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    return ok == true;
  }

  String _label(GameMatch m) =>
      '${store.teamById(m.teamAId)?.name ?? '?'} vs '
      '${store.teamById(m.teamBId)?.name ?? '?'} · '
      '${formatDay(m.startTime)} ${formatTime(m.startTime)}';

  // ---------- DELETE ----------
  Future<void> _deleteMatch(GameMatch m) async {
    if (!await _confirm('Delete match?', _label(m))) return;
    setState(() => _selectedId = null);
    await _run(() => store.deleteMatch(m.id), 'Match deleted');
  }

  Future<void> _deleteTeam(Team t) async {
    if (!await _confirm('Delete ${t.name}?',
        'This also deletes every match this team plays in.')) {
      return;
    }
    setState(() => _selectedId = null);
    await _run(() => store.deleteTeam(t.id), 'Team deleted');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin'),
        actions: [
          IconButton(
            tooltip: 'Add team',
            icon: const Icon(Icons.group_add),
            onPressed: () => showAddTeamDialog(context),
          ),
          IconButton(
            tooltip: 'Add match',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => showAddMatchDialog(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (store.error != null) {
            return Center(child: Text('Error: ${store.error}'));
          }
          if (!store.ready) {
            return const Center(child: CircularProgressIndicator());
          }
          if (store.teams.isEmpty && store.matches.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No data yet.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    icon: const Icon(Icons.cloud_upload),
                    label: const Text('Seed sample data'),
                    onPressed: () =>
                        _run(store.seedSampleData, 'Sample data added'),
                  ),
                ],
              ),
            );
          }

          GameMatch? selected;
          for (final m in store.matches) {
            if (m.id == _selectedId) selected = m;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Select match',
                  border: OutlineInputBorder(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: selected?.id,
                    hint: const Text('Choose a match'),
                    items: [
                      for (final m in store.matches)
                        DropdownMenuItem(
                          value: m.id,
                          child:
                              Text(_label(m), overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _selectedId = v),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.05),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: selected == null
                      ? const Center(
                          key: ValueKey('none'),
                          child: Text(
                              'Pick a match to edit its score, or tap + to add one.'))
                      : _Editor(
                          key: ValueKey(selected.id),
                          match: selected,
                          onDelete: () => _deleteMatch(selected!),
                        ),
                ),
              ),
              const SizedBox(height: 32),
              Text('Teams', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in store.teams)
                    InputChip(
                      avatar: CircleAvatar(backgroundColor: Color(t.color)),
                      label: Text(t.name),
                      onDeleted: () => _deleteTeam(t),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Editor extends StatefulWidget {
  final GameMatch match;
  final VoidCallback onDelete;
  const _Editor({super.key, required this.match, required this.onDelete});

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late int _a = widget.match.scoreA;
  late int _b = widget.match.scoreB;
  late MatchStatus _status = widget.match.status;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    String msg = 'Saved';
    try {
      await store.updateMatch(
        widget.match.id,
        scoreA: _a,
        scoreB: _b,
        status: _status,
      );
    } catch (e) {
      msg = 'Save failed: $e';
    }
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final teamA = store.teamById(widget.match.teamAId);
    final teamB = store.teamById(widget.match.teamBId);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ScoreControl(
                name: teamA?.name ?? 'Team A',
                value: _a,
                onChanged: (v) => setState(() => _a = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ScoreControl(
                name: teamB?.name ?? 'Team B',
                value: _b,
                onChanged: (v) => setState(() => _b = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<MatchStatus>(
            segments: [
              for (final s in MatchStatus.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {_status},
            onSelectionChanged: (set) => setState(() => _status = set.first),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving...' : 'Save'),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        ),
      ],
    );
  }
}