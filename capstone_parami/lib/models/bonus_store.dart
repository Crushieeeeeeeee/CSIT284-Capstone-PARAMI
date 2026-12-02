import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Manual adjustments for one team, added on top of its match results.
class BonusEntry {
  final int points;
  final int played;
  final int wins;
  final int losses;

  const BonusEntry({
    this.points = 0,
    this.played = 0,
    this.wins = 0,
    this.losses = 0,
  });

  static const zero = BonusEntry();

  bool get isZero =>
      points == 0 && played == 0 && wins == 0 && losses == 0;

  factory BonusEntry.fromMap(Map<String, dynamic> m) => BonusEntry(
        points: (m['points'] as num?)?.toInt() ?? 0,
        played: (m['played'] as num?)?.toInt() ?? 0,
        wins: (m['wins'] as num?)?.toInt() ?? 0,
        losses: (m['losses'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'points': points,
        'played': played,
        'wins': wins,
        'losses': losses,
      };
}

/// Stored in Firestore: collection `bonus_points`, one doc per team id.
class BonusStore extends ChangeNotifier {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('bonus_points');

  Map<String, BonusEntry> _entries = {};
  StreamSubscription? _sub;

  /// Adjustments for a team (all zero if none).
  BonusEntry entry(String teamId) => _entries[teamId] ?? BonusEntry.zero;

  /// Start listening for live updates. Safe to call more than once.
  void start() {
    _sub ??= _col.snapshots().listen(
      (snap) {
        _entries = {
          for (final d in snap.docs) d.id: BonusEntry.fromMap(d.data()),
        };
        notifyListeners();
      },
      onError: (e) => debugPrint('bonus_points error: $e'),
    );
  }

  /// Save a team's adjustments. All zeros removes the document.
  Future<void> set(String teamId, BonusEntry e) {
    if (e.isZero) return _col.doc(teamId).delete();
    return _col.doc(teamId).set(e.toMap());
  }
}

final bonusStore = BonusStore();