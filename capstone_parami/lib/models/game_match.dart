enum MatchStatus { upcoming, live, finalResult }

extension MatchStatusLabel on MatchStatus {
  String get label => switch (this) {
        MatchStatus.upcoming => 'Upcoming',
        MatchStatus.live => 'LIVE',
        MatchStatus.finalResult => 'Final',
      };
}

class GameMatch {
  final String id;
  final String teamAId;
  final String teamBId;
  final DateTime startTime;
  int scoreA;
  int scoreB;
  MatchStatus status;

  GameMatch({
    required this.id,
    required this.teamAId,
    required this.teamBId,
    required this.startTime,
    this.scoreA = 0,
    this.scoreB = 0,
    this.status = MatchStatus.upcoming,
  });
}