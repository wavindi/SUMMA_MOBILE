import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/past_match.dart';
import '../scoring/rules.dart';
import '../models/sport.dart';

class MatchHistoryService {
  static const _storageKey = 'match_history';

  // Seed default matches if storage is empty
  static final List<PastMatch> _defaultMatches = [
    PastMatch(
      teamA: 'Maldives',
      teamB: 'Rivals',
      badgeA: 3,
      badgeB: 0,
      meta: 'Padel · BO3',
      date: '2026-05-02',
      dow: 'Wed',
      won: true,
      sets: [[6, 3], [4, 6], [7, 5]],
    ),
    PastMatch(
      teamA: 'Aces',
      teamB: 'Lasers',
      badgeA: 1,
      badgeB: 4,
      meta: 'Padel · BO3',
      date: '2026-04-29',
      dow: 'Sun',
      won: false,
      sets: [[3, 6], [5, 7]],
    ),
    PastMatch(
      teamA: 'Court Kings',
      teamB: 'Smash Bros',
      badgeA: 7,
      badgeB: 5,
      meta: 'Tennis · BO5',
      date: '2026-04-26',
      dow: 'Thu',
      won: true,
      sets: [[6, 4], [7, 6], [6, 2]],
    ),
    PastMatch(
      teamA: 'Drop Shots',
      teamB: 'Volley Co',
      badgeA: 6,
      badgeB: 2,
      meta: 'Padel · BO1',
      date: '2026-04-22',
      dow: 'Sun',
      won: false,
      sets: [[5, 7]],
    ),
    PastMatch(
      teamA: 'Maldives',
      teamB: 'Tropic Spin',
      badgeA: 3,
      badgeB: 0,
      meta: 'Padel · BO3',
      date: '2026-04-18',
      dow: 'Wed',
      won: true,
      sets: [[6, 1], [6, 4]],
    ),
  ];

  static Future<List<PastMatch>> loadMatches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonStr = prefs.getString(_storageKey);
      if (jsonStr == null || jsonStr.isEmpty) {
        // First run: save and return default matches
        await saveAllMatches(_defaultMatches);
        return _defaultMatches;
      }
      final List<dynamic> decoded = jsonDecode(jsonStr);
      return decoded.map((item) => PastMatch.fromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error loading match history: $e');
      return _defaultMatches; // fallback
    }
  }

  static Future<void> saveAllMatches(List<PastMatch> matches) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String jsonStr = jsonEncode(matches.map((m) => m.toJson()).toList());
      await prefs.setString(_storageKey, jsonStr);
    } catch (e) {
      debugPrint('Error saving match history: $e');
    }
  }

  static Future<void> addMatch(MatchState state) async {
    final list = await loadMatches();
    
    // Create new PastMatch from current MatchState
    final dows = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final dowStr = dows[now.weekday - 1];

    final sportLabel = state.config.sport.label;
    final metaStr = '$sportLabel · BO${state.config.bestOfSets}';

    // Zip set scores
    final List<List<int>> sets = [];
    for (int i = 0; i < state.setsA.length; i++) {
      sets.add([state.setsA[i], state.setsB[i]]);
    }
    
    final newMatch = PastMatch(
      teamA: state.teamA,
      teamB: state.teamB,
      badgeA: state.config.badgeA,
      badgeB: state.config.badgeB,
      meta: metaStr,
      date: dateStr,
      dow: dowStr,
      won: state.winner == 0,
      sets: sets,
    );

    // Add to the top of the history list
    list.insert(0, newMatch);
    await saveAllMatches(list);
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
