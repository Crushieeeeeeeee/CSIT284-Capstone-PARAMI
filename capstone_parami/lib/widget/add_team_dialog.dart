import 'package:flutter/material.dart';

import '../models/score_store.dart';
import '../models/team.dart';

const _palette = [
  0xFFD32F2F, 0xFF1976D2, 0xFF388E3C, 0xFFFBC02D,
  0xFF7B1FA2, 0xFFF57C00, 0xFF00796B, 0xFF455A64,
];

void _snack(BuildContext context, String msg) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

/// Add a team (Create), or edit one when [existing] is given (Update).
Future<void> showAddTeamDialog(BuildContext context, {Team? existing}) async {
  final editing = existing != null;
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  int color = existing?.color ?? _palette.first;
  final colors = [
    if (existing != null && !_palette.contains(existing.color)) existing.color,
    ..._palette,
  ];

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(editing ? 'Edit team' : 'Add team'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Team name'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in colors)
                  GestureDetector(
                    onTap: () => setLocal(() => color = c),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Color(c),
                      child: color == c
                          ? const Icon(Icons.check,
                              size: 16, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(editing ? 'Save' : 'Add'),
          ),
        ],
      ),
    ),
  );

  final name = nameCtrl.text.trim();
  if (ok != true || name.isEmpty) return;
  try {
    if (editing) {
      await store.updateTeam(existing.id, name, color);
      _snack(context, 'Team updated');
    } else {
      await store.addTeam(name, color);
      _snack(context, 'Team added');
    }
  } catch (e) {
    _snack(context, 'Failed: $e');
  }
}