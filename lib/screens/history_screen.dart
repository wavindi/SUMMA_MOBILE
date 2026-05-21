import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/past_match.dart';
import '../services/match_history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<PastMatch> _matches = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final matches = await MatchHistoryService.loadMatches();
      if (mounted) {
        setState(() {
          _matches = matches;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wins = _matches.where((m) => m.won).length;
    final total = _matches.length;
    final winRate = total == 0 ? 0 : (wins / total * 100).round();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.gold),
          onPressed: () => context.pop(),
        ),
        title: const Text('MATCH HISTORY', style: TextStyle(
          fontFamily: 'Anton', fontSize: 18, fontStyle: FontStyle.italic, color: AppColors.gold, letterSpacing: 2)),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
            : _matches.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_rounded, size: 48, color: AppColors.gold.withValues(alpha: 0.3)),
                        const SizedBox(height: 12),
                        const Text('NO MATCHES PLAYED YET', style: TextStyle(
                          fontFamily: 'Anton', color: AppColors.muted, fontSize: 14, fontStyle: FontStyle.italic, letterSpacing: 2)),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      FadeSlideIn(child: _StatsCard(wins: wins, total: total, winRate: winRate)),
                      const SizedBox(height: 16),
                      const _SectionLabel('RECENT MATCHES'),
                      const SizedBox(height: 8),
                      for (var i = 0; i < _matches.length; i++)
                        FadeSlideIn(
                          delay: Duration(milliseconds: 60 * i),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _MatchCard(m: _matches[i]),
                          ),
                        ),
                    ],
                  ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Text(text, style: const TextStyle(
      fontFamily: 'Anton', color: AppColors.gold, fontSize: 12, fontStyle: FontStyle.italic, letterSpacing: 2)),
  );
}

class _StatsCard extends StatelessWidget {
  final int wins, total, winRate;
  const _StatsCard({required this.wins, required this.total, required this.winRate});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gold.withValues(alpha: 0.15), AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Row(children: [
        Expanded(child: _Stat(value: '$total', label: 'PLAYED')),
        Container(width: 1, height: 40, color: AppColors.gold.withValues(alpha: 0.3)),
        Expanded(child: _Stat(value: '$wins', label: 'WINS')),
        Container(width: 1, height: 40, color: AppColors.gold.withValues(alpha: 0.3)),
        Expanded(child: _Stat(value: '$winRate%', label: 'WIN RATE', accent: true)),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  final bool accent;
  const _Stat({required this.value, required this.label, this.accent = false});
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value, style: TextStyle(
        fontFamily: 'Anton', color: accent ? AppColors.gold : AppColors.text,
        fontSize: 24, fontStyle: FontStyle.italic, height: 1)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(
        fontFamily: 'Anton', color: AppColors.muted, fontSize: 9, fontStyle: FontStyle.italic, letterSpacing: 1.4)),
    ]);
  }
}

class _MatchCard extends StatelessWidget {
  final PastMatch m;
  const _MatchCard({required this.m});
  @override
  Widget build(BuildContext context) {
    final winnerA = m.sets.where((s) => s[0] > s[1]).length > m.sets.where((s) => s[1] > s[0]).length;

    return TapScale(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: m.won ? AppColors.ok.withValues(alpha: 0.15) : AppColors.red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(m.won ? 'WIN' : 'LOSS', style: TextStyle(
                fontFamily: 'Anton', color: m.won ? AppColors.ok : AppColors.red,
                fontSize: 10, fontStyle: FontStyle.italic, letterSpacing: 1.4)),
            ),
            const SizedBox(width: 8),
            Text(m.meta, style: const TextStyle(
              fontFamily: 'Anton', color: AppColors.muted, fontSize: 11, fontStyle: FontStyle.italic)),
            const Spacer(),
            Text('${m.dow} · ${m.date}', style: const TextStyle(
              fontFamily: 'Anton', color: AppColors.muted, fontSize: 11, fontStyle: FontStyle.italic)),
          ]),
          const SizedBox(height: 12),
          _TeamLine(name: m.teamA, color: AppColors.teamBlack, isWinner: winnerA, sets: m.sets.map((s) => s[0]).toList()),
          const SizedBox(height: 8),
          _TeamLine(name: m.teamB, color: AppColors.teamYellow, isWinner: !winnerA, sets: m.sets.map((s) => s[1]).toList()),
        ]),
      ),
    );
  }
}

class _TeamLine extends StatelessWidget {
  final String name;
  final Color color;
  final bool isWinner;
  final List<int> sets;
  const _TeamLine({required this.name, required this.color, required this.isWinner, required this.sets});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 24, height: 24, decoration: BoxDecoration(
        color: color, shape: BoxShape.circle,
        border: color == Colors.black ? Border.all(color: AppColors.muted, width: 1) : null,
      )),
      const SizedBox(width: 10),
      Expanded(child: Row(children: [
        Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: TextStyle(fontFamily: 'Anton', color: AppColors.text, fontSize: 14,
            fontStyle: FontStyle.italic, fontWeight: isWinner ? FontWeight.w700 : FontWeight.w400))),
        if (isWinner)
          const Padding(padding: EdgeInsets.only(left: 6),
            child: Icon(Icons.emoji_events, color: AppColors.gold, size: 14)),
      ])),
      for (final s in sets)
        Padding(padding: const EdgeInsets.only(left: 6),
          child: SizedBox(width: 22, child: Text('$s', textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Anton', color: isWinner ? AppColors.text : AppColors.muted,
              fontSize: 16, fontStyle: FontStyle.italic, height: 1)))),
    ]);
  }
}
