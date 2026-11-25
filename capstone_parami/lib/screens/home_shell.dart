import 'package:flutter/material.dart';

import '../widget/add_match_dialog.dart';
import '../widget/add_team_dialog.dart';
import '../widget/page_width.dart';
import 'admin_screen.dart';
import 'schedule_screen.dart';
import 'standings_screen.dart';
import 'teams_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  static const _adminPin = '2468'; // change this

  /// Shows the PIN dialog. Returns true only if the PIN is correct.
  Future<bool> _askPin() async {
    final controller = TextEditingController();
    final entered = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin PIN'),
        content: TextField(
          controller: controller,
          autofocus: true,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 4,
          decoration: const InputDecoration(hintText: '4-digit PIN'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Enter'),
          ),
        ],
      ),
    );
    if (!mounted || entered == null) return false;

    if (entered == _adminPin) return true;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Wrong PIN')));
    return false;
  }

  Future<void> _openAdmin() async {
    if (await _askPin() && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminScreen()),
      );
    }
  }

  Future<void> _addMatch() async {
    if (await _askPin() && mounted) {
      await showAddMatchDialog(context);
    }
  }

  Future<void> _addTeam() async {
    if (await _askPin() && mounted) {
      await showAddTeamDialog(context);
    }
  }

  Widget? _fab() {
    return switch (_index) {
      0 => FloatingActionButton.extended(
          onPressed: _addMatch,
          icon: const Icon(Icons.add),
          label: const Text('Add match'),
        ),
      2 => FloatingActionButton.extended(
          onPressed: _addTeam,
          icon: const Icon(Icons.group_add),
          label: const Text('Add team'),
        ),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Long-press the title to open the hidden admin screen.
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: _openAdmin,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sports_basketball),
              SizedBox(width: 10),
              Text(
                'Intrams Scoreboard',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
      body: PageWidth(
        child: IndexedStack(
          index: _index,
          children: [
            const ScheduleScreen(),
            const StandingsScreen(),
            TeamsScreen(requirePin: _askPin),
          ],
        ),
      ),
      floatingActionButton: _fab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'Schedule'),
          NavigationDestination(
              icon: Icon(Icons.leaderboard_outlined),
              selectedIcon: Icon(Icons.leaderboard),
              label: 'Standings'),
          NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups),
              label: 'Teams'),
        ],
      ),
    );
  }
}