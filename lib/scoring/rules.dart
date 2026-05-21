import 'package:flutter/foundation.dart';
import '../models/match_config.dart';

enum ScorePhase { midgame, deuce, matchpoint, finished }

const _pointLabels = ['0', '15', '30', '40'];

class MatchState extends ChangeNotifier {
  final MatchConfig config;

  int pointsA = 0;
  int pointsB = 0;
  int gamesA = 0;
  int gamesB = 0;
  final List<int> setsA = [];
  final List<int> setsB = [];
  bool finished = false;
  int? winner;
  int serving = 0; // 0 = team A, 1 = team B
  bool swappedSides = false;

  late String teamA = config.teamA;
  late String teamB = config.teamB;

  DateTime _startTime = DateTime.now();

  MatchState(this.config);

  Duration get elapsed => DateTime.now().difference(_startTime);

  void reset() {
    pointsA = 0;
    pointsB = 0;
    gamesA = 0;
    gamesB = 0;
    setsA.clear();
    setsB.clear();
    finished = false;
    winner = null;
    serving = 0;
    _startTime = DateTime.now();
    notifyListeners();
  }

  void swapServe() { serving = 1 - serving; notifyListeners(); }
  void toggleSides() { swappedSides = !swappedSides; notifyListeners(); }

  String teamName(int side) => side == 0 ? teamA : teamB;

  void renameTeam(int side, String name) {
    final n = name.trim();
    if (n.isEmpty) return;
    if (side == 0) {
      teamA = n;
    } else {
      teamB = n;
    }
    notifyListeners();
  }

  int get setsWonA => setsA.where((g) => g >= 6).length;
  int get setsWonB => setsB.where((g) => g >= 6).length;

  String pointLabel(int side) {
    if (finished) return '-';
    final my = side == 0 ? pointsA : pointsB;
    final opp = side == 0 ? pointsB : pointsA;

    if (my >= 3 && opp >= 3) {
      if (config.goldenPoint) return my > opp ? 'GP' : '40';
      if (my == opp) return '40';
      return my > opp ? 'AD' : '40';
    }
    return _pointLabels[my.clamp(0, 3)];
  }

  ScorePhase get phase {
    if (finished) return ScorePhase.finished;
    final aSets = setsWonA, bSets = setsWonB;
    final toWin = config.setsToWin;
    final atSetPoint = _isPointToWinGame() && _wouldWinSet();
    final atMatchPoint = atSetPoint &&
        ((aSets + (pointsA > pointsB ? 1 : 0) >= toWin) ||
         (bSets + (pointsB > pointsA ? 1 : 0) >= toWin));
    if (atMatchPoint) return ScorePhase.matchpoint;
    if (pointsA >= 3 && pointsB >= 3 && pointsA == pointsB) return ScorePhase.deuce;
    return ScorePhase.midgame;
  }

  bool _isPointToWinGame() {
    if (pointsA >= 3 || pointsB >= 3) {
      if (config.goldenPoint) return pointsA >= 3 && pointsB >= 3 || pointsA >= 3 || pointsB >= 3;
      // advantage rules: leader at 4+ with 1+ lead is at game point
      final lead = (pointsA - pointsB).abs();
      final leader = pointsA > pointsB ? pointsA : pointsB;
      return leader >= 3 && lead >= 1;
    }
    return false;
  }

  bool _wouldWinSet() {
    final lead = pointsA > pointsB ? 0 : 1;
    final myGames = lead == 0 ? gamesA + 1 : gamesB + 1;
    final oppGames = lead == 0 ? gamesB : gamesA;
    return myGames >= 6 && (myGames - oppGames) >= 2 || myGames >= 7;
  }

  void scorePoint(int side) {
    if (finished) return;
    if (side == 0) {
      pointsA++;
    } else {
      pointsB++;
    }
    _resolveGame();
    notifyListeners();
  }

  void removePoint(int side) {
    if (finished) return;
    if (side == 0) {
      if (pointsA > 0) {
        pointsA--;
      }
    } else {
      if (pointsB > 0) {
        pointsB--;
      }
    }
    notifyListeners();
  }

  void undo() {
    if (finished) return;
    if (pointsA > 0 || pointsB > 0) {
      if (pointsA >= pointsB) {
        pointsA = (pointsA - 1).clamp(0, 99);
      } else {
        pointsB = (pointsB - 1).clamp(0, 99);
      }
      notifyListeners();
    }
  }

  void _resolveGame() {
    final a = pointsA, b = pointsB;
    bool aWins = false, bWins = false;
    if (a >= 4 && (a - b) >= 2) aWins = true;
    if (b >= 4 && (b - a) >= 2) bWins = true;
    if (config.goldenPoint && a >= 3 && b >= 3) {
      if (a > b) aWins = true;
      if (b > a) bWins = true;
    }
    if (aWins) {
      gamesA++; pointsA = 0; pointsB = 0; serving = 1 - serving; _resolveSet();
    } else if (bWins) {
      gamesB++; pointsA = 0; pointsB = 0; serving = 1 - serving; _resolveSet();
    }
  }

  void _resolveSet() {
    final won = (gamesA >= 6 && (gamesA - gamesB) >= 2) || gamesA == 7;
    final lost = (gamesB >= 6 && (gamesB - gamesA) >= 2) || gamesB == 7;
    if (won || lost) {
      setsA.add(gamesA);
      setsB.add(gamesB);
      gamesA = 0; gamesB = 0;
      if (setsWonA >= config.setsToWin) { finished = true; winner = 0; }
      if (setsWonB >= config.setsToWin) { finished = true; winner = 1; }
    }
  }
}
