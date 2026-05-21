import 'sport.dart';

class MatchConfig {
  final Sport sport;
  final String teamA;
  final String teamB;
  final int badgeA;
  final int badgeB;
  final int bestOfSets;
  final bool goldenPoint;

  const MatchConfig({
    required this.sport,
    this.teamA = 'Team A',
    this.teamB = 'Team B',
    this.badgeA = 3, // LED blue
    this.badgeB = 7, // grey
    this.bestOfSets = 3,
    this.goldenPoint = true,
  });

  int get setsToWin => (bestOfSets ~/ 2) + 1;

  MatchConfig copyWith({
    String? teamA, String? teamB, int? badgeA, int? badgeB,
    int? bestOfSets, bool? goldenPoint,
  }) => MatchConfig(
    sport: sport,
    teamA: teamA ?? this.teamA,
    teamB: teamB ?? this.teamB,
    badgeA: badgeA ?? this.badgeA,
    badgeB: badgeB ?? this.badgeB,
    bestOfSets: bestOfSets ?? this.bestOfSets,
    goldenPoint: goldenPoint ?? this.goldenPoint,
  );
}
