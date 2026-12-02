
import 'package:flutter/material.dart';

import '../theme/theme_controller.dart';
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

  static const String _adminPin = '2468';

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
          decoration: const InputDecoration(
            hintText: 'Enter 4-digit PIN',
          ),
          onSubmitted: (value) {
            Navigator.pop(ctx, value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx, controller.text);
            },
            child: const Text('Enter'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (!mounted || entered == null) {
      return false;
    }

    if (entered == _adminPin) {
      return true;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Incorrect PIN. Please try again.'),
      ),
    );

    return false;
  }

  Future<void> _openAdmin() async {
    final authorized = await _askPin();

    if (authorized && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AdminScreen(),
        ),
      );
    }
  }

  Future<void> _addMatch() async {
    final authorized = await _askPin();

    if (authorized && mounted) {
      await showAddMatchDialog(context);
    }
  }

  Future<void> _addTeam() async {
    final authorized = await _askPin();

    if (authorized && mounted) {
      await showAddTeamDialog(context);
    }
  }

  Widget? _fab() {
    final scheme = Theme.of(context).colorScheme;

    switch (_index) {
      case 0:
        return FloatingActionButton.extended(
          key: const ValueKey('fab-match'),
          heroTag: null,
          onPressed: _addMatch,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 5,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Add Match',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 2:
        return FloatingActionButton.extended(
          key: const ValueKey('fab-team'),
          heroTag: null,
          onPressed: _addTeam,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 5,
          icon: const Icon(Icons.group_add_rounded),
          label: const Text(
            'Add Team',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      default:
        return null;
    }
  }

  Widget _buildPage() {
    switch (_index) {
      case 0:
        return const ScheduleScreen();

      case 1:
        return StandingsScreen(
          requirePin: _askPin,
        );

      case 2:
        return TeamsScreen(
          requirePin: _askPin,
        );

      default:
        return const ScheduleScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: _openAdmin,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sports_basketball_rounded),
              SizedBox(width: 10),
              Text(
                'Intrams Scoreboard',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle dark mode',
            onPressed: () => toggleTheme(context),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return RotationTransition(
                  turns: Tween<double>(
                    begin: 0.75,
                    end: 1,
                  ).animate(animation),
                  child: FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                );
              },
              child: Icon(
                brightness == Brightness.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                key: ValueKey(brightness),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: PageWidth(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey(_index),
            child: _buildPage(),
          ),
        ),
      ),

      floatingActionButton: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) {
          return ScaleTransition(
            scale: animation,
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        child: _fab() ??
            const SizedBox.shrink(
              key: ValueKey('no-fab'),
            ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() {
            _index = index;
          });
        },
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withOpacity(0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined),
            selectedIcon: Icon(Icons.leaderboard),
            label: 'Standings',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Teams',
          ),
        ],
      ),
    );
  }
}
