import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'game_match.dart';
import 'team.dart';

/// Firestore-backed store. Screens listen to it and rebuild on every change,
/// so score updates show up live on every device.
class ScoreStore extends ChangeNotifier {
  List<Team> teams = [];
  List<GameMatch> matches = [];
  bool ready = false;
  String? error;

  bool _teamsLoaded = false;
  bool _matchesLoaded = false;
  StreamSubscription<dynamic>? _teamSub;
  StreamSubscription<dynamic>? _matchSub;

  // Looked up lazily so this file can be imported before Firebase starts.
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _teams => _db.collection('teams');
  CollectionReference<Map<String, dynamic>> get _matches => _db.collection('matches');

  static String _statusToString(MatchStatus s) => switch (s) {
        MatchStatus.upcoming => 'upcoming',
        MatchStatus.live => 'live',
        MatchStatus.finalResult => 'final',
      };

  static MatchStatus _statusFromString(String? s) => switch (s) {
        'live' => MatchStatus.live,
        'final' => MatchStatus.finalResult,
        _ => MatchStatus.upcoming,
      };

  // ---------- READ (live listeners) ----------
  void start() {
    _teamSub = _teams.snapshots().listen((snap) {
      teams = snap.docs.map((d) {
        final x = d.data();
        return Team(
          id: d.id,
          name: x['name'] as String? ?? 'Unknown',
          color: (x['color'] as num?)?.toInt() ?? 0xFF607D8B,
        );
      }).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      _teamsLoaded = true;
      _refresh();
    }, onError: _onError);

    _matchSub = _matches.orderBy('startTime').snapshots().listen((snap) {
      matches = snap.docs.map((d) {
        final x = d.data();
        final ts = x['startTime'];
        return GameMatch(
          id: d.id,
          teamAId: x['teamAId'] as String? ?? '',
          teamBId: x['teamBId'] as String? ?? '',
          startTime: ts is Timestamp ? ts.toDate() : DateTime.now(),
          scoreA: (x['scoreA'] as num?)?.toInt() ?? 0,
          scoreB: (x['scoreB'] as num?)?.toInt() ?? 0,
          status: _statusFromString(x['status'] as String?),
        );
      }).toList();
      _matchesLoaded = true;
      _refresh();
    }, onError: _onError);
  }

  void _refresh() {
    ready = _teamsLoaded && _matchesLoaded;
    notifyListeners();
  }

  void _onError(Object e) {
    error = e.toString();
    notifyListeners();
  }

  Team? teamById(String id) {
    for (final t in teams) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---------- CREATE ----------
  Future<void> addTeam(String name, int color) =>
      _teams.add({'name': name, 'color': color});

  Future<void> addMatch(String teamAId, String teamBId, DateTime startTime) =>
      _matches.add({
        'teamAId': teamAId,
        'teamBId': teamBId,
        'scoreA': 0,
        'scoreB': 0,
        'startTime': Timestamp.fromDate(startTime),
        'status': 'upcoming',
      });

  // ---------- UPDATE ----------
  Future<void> updateMatch(
    String id, {
    required int scoreA,
    required int scoreB,
    required MatchStatus status,
  }) =>
      _matches.doc(id).update({
        'scoreA': scoreA,
        'scoreB': scoreB,
        'status': _statusToString(status),
      });

  Future<void> updateTeam(String id, String name, int color) =>
      _teams.doc(id).update({'name': name, 'color': color});

  // ---------- DELETE ----------
  Future<void> deleteMatch(String id) => _matches.doc(id).delete();

  /// Deletes the team and every match it plays in.
  Future<void> deleteTeam(String id) async {
    final batch = _db.batch();
    batch.delete(_teams.doc(id));
    for (final m in matches) {
      if (m.teamAId == id || m.teamBId == id) {
        batch.delete(_matches.doc(m.id));
      }
    }
    await batch.commit();
  }

  // ---------- Sample data ----------
  Future<void> seedSampleData() async {
    final base = DateTime.now();
    DateTime at(int dayOffset, int hour) =>
        DateTime(base.year, base.month, base.day + dayOffset, hour);

    final batch = _db.batch();
    final samples = {
      'red': ('Red Dragons', 0xFFD32F2F),
      'blue': ('Blue Eagles', 0xFF1976D2),
      'green': ('Green Hornets', 0xFF388E3C),
      'yellow': ('Yellow Tigers', 0xFFFBC02D),
    };
    samples.forEach((id, t) {
      batch.set(_teams.doc(id), {'name': t.$1, 'color': t.$2});
    });

    final fixtures = [
      ('red', 'blue', at(0, 14)),
      ('green', 'yellow', at(0, 16)),
      ('red', 'green', at(1, 14)),
      ('blue', 'yellow', at(1, 16)),
      ('red', 'yellow', at(2, 14)),
      ('blue', 'green', at(2, 16)),
    ];
    for (final f in fixtures) {
      batch.set(_matches.doc(), {
        'teamAId': f.$1,
        'teamBId': f.$2,
        'scoreA': 0,
        'scoreB': 0,
        'startTime': Timestamp.fromDate(f.$3),
        'status': 'upcoming',
      });
    }
    await batch.commit();
  }

  @override
  void dispose() {
    _teamSub?.cancel();
    _matchSub?.cancel();
    super.dispose();
  }
}

/// One shared instance for the whole app.
final store = ScoreStore();