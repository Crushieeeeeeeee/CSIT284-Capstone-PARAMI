import 'package:flutter/material.dart';

import '../models/team.dart';

class TeamLabel extends StatelessWidget {
  final Team? team;
  final bool dimmed;

  const TeamLabel({super.key, required this.team, this.dimmed = false});

  @override
  Widget build(BuildContext context) {
    final color = Color(team?.color ?? 0xFF9E9E9E);
    final onColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    final name = team?.name ?? '?';

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: dimmed ? 0.55 : 1,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: color,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                color: onColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}