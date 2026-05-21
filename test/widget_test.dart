import 'package:flutter_test/flutter_test.dart';
import 'package:padel_tiktok/scoring/rules.dart';
import 'package:padel_tiktok/models/match_config.dart';
import 'package:padel_tiktok/models/sport.dart';

void main() {
  test('padel golden point: A wins game at 3-3 with one more point', () {
    final s = MatchState(const MatchConfig(sport: Sport.padel, goldenPoint: true));
    for (var i = 0; i < 3; i++) { s.scorePoint(0); s.scorePoint(1); }
    expect(s.pointLabel(0), '40');
    s.scorePoint(0);
    expect(s.gamesA, 1);
    expect(s.pointsA, 0);
  });

  test('advantage: needs 2-point lead', () {
    final s = MatchState(const MatchConfig(sport: Sport.tennis, goldenPoint: false));
    for (var i = 0; i < 3; i++) { s.scorePoint(0); s.scorePoint(1); }
    s.scorePoint(0);
    expect(s.gamesA, 0);
    expect(s.pointLabel(0), 'AD');
    s.scorePoint(0);
    expect(s.gamesA, 1);
  });
}
