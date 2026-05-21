import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../scoring/rules.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';

class BillboardScreen extends StatefulWidget {
  final MatchState state;
  final bool auto;
  const BillboardScreen({super.key, required this.state, this.auto = false});
  @override
  State<BillboardScreen> createState() => _BillboardScreenState();
}

class _BillboardScreenState extends State<BillboardScreen> {
  Orientation? _lastOrientation;
  final List<_Burst> _bursts = [];
  int _burstSeq = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.auto) {
      final orientation = MediaQuery.of(context).orientation;
      if (orientation == Orientation.portrait) {
        if (_lastOrientation == null || _lastOrientation == Orientation.landscape) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
              Navigator.of(context).maybePop();
            }
          });
        }
      }
      _lastOrientation = orientation;
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _scoreAt(int side, Offset pos, Color color) {
    widget.state.scorePoint(side);
    final id = ++_burstSeq;
    setState(() => _bursts.add(_Burst(id: id, pos: pos, color: color)));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.auto) {
      final orientation = MediaQuery.of(context).orientation;
      if (orientation == Orientation.portrait &&
          (_lastOrientation == null || _lastOrientation == Orientation.landscape)) {
        return const Scaffold(backgroundColor: Colors.black, body: SizedBox.shrink());
      }
    }

    return ChangeNotifierProvider.value(
      value: widget.state,
      child: Consumer<MatchState>(builder: (context, s, _) {
        final phase = s.phase;
        final ptsA = s.pointLabel(0);
        final ptsB = s.pointLabel(1);

        // SUMMAV3 style: Black team left, Gold team right
        const leftBg = Color(0xFF1A1A1A); // Black team

        final leftSide = 0;
        final rightSide = 1;

        final leftIsBlack = leftSide == 0;
        final rightIsBlack = rightSide == 0;

        final leftLabel = leftIsBlack ? s.teamA : s.teamB;
        final rightLabel = rightIsBlack ? s.teamA : s.teamB;

        final leftPts = leftIsBlack ? ptsA : ptsB;
        final rightPts = rightIsBlack ? ptsA : ptsB;

        final leftFgColor = leftIsBlack ? AppColors.text : AppColors.gold;
        final rightFgColor = rightIsBlack ? AppColors.text : AppColors.gold;

        final leftGradient = leftIsBlack
            ? [leftBg.withValues(alpha: 0.7), Colors.black.withValues(alpha: 0.5)]
            : [AppColors.gold.withValues(alpha: 0.15), Colors.black.withValues(alpha: 0.5)];

        final rightGradient = rightIsBlack
            ? [leftBg.withValues(alpha: 0.7), Colors.black.withValues(alpha: 0.5)]
            : [AppColors.gold.withValues(alpha: 0.15), Colors.black.withValues(alpha: 0.5)];

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(children: [
            // Background
            Positioned.fill(
              child: Image.asset('assets/back.jpg', fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox.expand()),
            ),
            Positioned.fill(child: Container(color: Colors.black.withValues(alpha: 0.4))),

            Row(children: [
              Expanded(child: _TapHalf(
                onTapAt: (p) => _scoreAt(leftSide, p, leftFgColor),
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  s.removePoint(leftSide);
                },
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: leftGradient,
                    ),
                    border: Border(right: BorderSide(color: AppColors.gold.withValues(alpha: 0.3), width: 1)),
                  ),
                  child: _Half(fg: leftFgColor, label: leftLabel, isBlack: leftIsBlack, points: leftPts),
                ),
              )),
              Expanded(child: _TapHalf(
                onTapAt: (p) => _scoreAt(rightSide, p, rightFgColor),
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  s.removePoint(rightSide);
                },
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight, end: Alignment.bottomLeft,
                      colors: rightGradient,
                    ),
                    border: Border(left: BorderSide(color: AppColors.bg.withValues(alpha: 0.3), width: 1)),
                  ),
                  child: _Half(fg: rightFgColor, label: rightLabel, isBlack: rightIsBlack, points: rightPts, mirror: true),
                ),
              )),
            ]),

            // Tap ripples
            for (final b in _bursts)
              RippleBurst(
                key: ValueKey(b.id), center: b.pos, color: b.color,
                onDone: () => setState(() => _bursts.removeWhere((x) => x.id == b.id)),
              ),

            // Top hint
            Positioned(top: 10, left: 0, right: 0, child: Center(child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(999)),
              child: const Text('TAP A SIDE TO SCORE', style: TextStyle(
                fontFamily: 'Anton', color: AppColors.gold, fontSize: 9, fontStyle: FontStyle.italic, letterSpacing: 1.6)),
            ))),

            Positioned(top: 8, left: 8, child: _IconBtn(icon: Icons.close, onTap: () => Navigator.of(context).maybePop())),
            Positioned(top: 8, right: 8, child: Row(children: [
              _IconBtn(icon: Icons.undo, onTap: s.undo),
            ])),

            // VS circle
            Center(child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: c)),
              child: phase == ScorePhase.midgame
                ? Container(
                    key: const ValueKey('vs'),
                    width: 70, height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [AppColors.gold, AppColors.goldDark]),
                      border: Border.all(color: Colors.black.withValues(alpha: 0.3), width: 2),
                    ),
                    alignment: Alignment.center,
                    child: const Text('VS', style: TextStyle(
                      fontFamily: 'Anton', color: Colors.black, fontSize: 24, fontStyle: FontStyle.italic)),
                  )
                : (phase == ScorePhase.matchpoint
                  ? Pulse(key: const ValueKey('mp'), child: _CenterPill(text: 'MATCH POINT', bg: AppColors.red))
                  : phase == ScorePhase.deuce
                    ? _CenterPill(key: const ValueKey('d'), text: 'DEUCE', bg: AppColors.gold)
                    : _CenterPill(key: const ValueKey('f'), text: 'MATCH OVER', bg: AppColors.ok)),
            )),

            // Sets strip
            Positioned(left: 0, right: 0, bottom: 10, child: IgnorePointer(child: _SetStrip(state: s))),
          ]),
        );
      }),
    );
  }
}

class _Burst {
  final int id; final Offset pos; final Color color;
  _Burst({required this.id, required this.pos, required this.color});
}

class _TapHalf extends StatelessWidget {
  final Widget child;
  final void Function(Offset) onTapAt;
  final VoidCallback? onLongPress;
  const _TapHalf({required this.child, required this.onTapAt, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    Offset? down;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) => down = d.globalPosition,
      onTap: () { if (down != null) onTapAt(down!); },
      onLongPress: onLongPress,
      child: child,
    );
  }
}

class _Half extends StatelessWidget {
  final Color fg;
  final String label;
  final bool isBlack;
  final String points;
  final bool mirror;
  const _Half({required this.fg, required this.label, required this.isBlack,
    required this.points, this.mirror = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
      child: Stack(children: [
        Align(alignment: mirror ? Alignment.topRight : Alignment.topLeft, child: Row(children: [
          if (mirror) Text(label.toUpperCase(), style: TextStyle(
            fontFamily: 'Anton', color: fg, fontSize: 16, fontStyle: FontStyle.italic, letterSpacing: 1.4)),
          if (mirror) const SizedBox(width: 10),
          Container(width: 22, height: 22, decoration: BoxDecoration(
            color: isBlack ? Colors.black : AppColors.gold, shape: BoxShape.circle,
            border: isBlack ? Border.all(color: AppColors.muted, width: 1) : null,
            boxShadow: [BoxShadow(color: (isBlack ? Colors.black : AppColors.gold).withValues(alpha: 0.5), blurRadius: 8)])),
          if (!mirror) const SizedBox(width: 10),
          if (!mirror) Text(label.toUpperCase(), style: TextStyle(
            fontFamily: 'Anton', color: fg, fontSize: 16, fontStyle: FontStyle.italic, letterSpacing: 1.4)),
        ])),
        Center(child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, anim) {
            final slide = Tween<Offset>(begin: const Offset(0, -0.35), end: Offset.zero).animate(anim);
            return ClipRect(child: SlideTransition(position: slide, child: FadeTransition(opacity: anim, child: child)));
          },
          layoutBuilder: (current, previous) => Stack(alignment: Alignment.center,
            children: [...previous, ?current]),
          child: FittedBox(
            key: ValueKey(points),
            child: Text(points, style: TextStyle(
              fontFamily: 'Anton', color: fg, fontSize: 320, fontStyle: FontStyle.italic, height: 0.85, letterSpacing: -16))),
        )),
      ]),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 36, height: 36, child: Icon(icon, color: AppColors.gold, size: 18)),
      ),
    );
  }
}

class _CenterPill extends StatelessWidget {
  final String text; final Color bg;
  const _CenterPill({super.key, required this.text, required this.bg});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: bg.withValues(alpha: 0.55), blurRadius: 24, spreadRadius: 2)],
      ),
      child: Text(text, style: const TextStyle(
        fontFamily: 'Anton', color: AppColors.text, fontSize: 16, fontStyle: FontStyle.italic, letterSpacing: 2)),
    );
  }
}

class _SetStrip extends StatelessWidget {
  final MatchState state;
  const _SetStrip({required this.state});
  @override
  Widget build(BuildContext context) {
    final cells = <List<int>>[];
    for (var i = 0; i < state.setsA.length; i++) {
      cells.add([state.setsA[i], state.setsB[i]]);
    }
    cells.add([state.gamesA, state.gamesB]);

    return Center(child: AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12)],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < cells.length; i++) ...[
          if (i > 0) Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('·', style: TextStyle(fontFamily: 'Anton', color: AppColors.gold.withValues(alpha: 0.5)))),
          Text('${cells[i][0]} · ${cells[i][1]}', style: const TextStyle(
            fontFamily: 'Anton', color: AppColors.gold, fontSize: 12, fontStyle: FontStyle.italic, letterSpacing: 1)),
        ],
      ]),
    ));
  }
}
