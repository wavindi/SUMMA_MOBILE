import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/match_config.dart';
import '../models/remote_code.dart';
import '../scoring/rules.dart';
import '../services/ble_service.dart';
import '../services/match_history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';
import '../widgets/primary_button.dart';

class ScoreboardScreen extends StatefulWidget {
  final MatchConfig config;
  const ScoreboardScreen({super.key, required this.config});

  @override
  State<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends State<ScoreboardScreen> {
  StreamSubscription? _remoteSub;
  late MatchState _matchState;
  Timer? _clockTimer;
  bool _matchSaved = false;

  @override
  void initState() {
    super.initState();
    _matchState = MatchState(widget.config);
    _matchState.addListener(_onMatchStateChanged);

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });

    _remoteSub = BleService.instance.remoteStream.listen((code) {
      if (!mounted) return;
      switch (code) {
        case RemoteCode.addPointA:
          _matchState.scorePoint(0);
          break;
        case RemoteCode.addPointB:
          _matchState.scorePoint(1);
          break;
        case RemoteCode.subtractPoint:
          _matchState.undo();
          break;
        case RemoteCode.reset:
          break;
        case RemoteCode.unknown:
          break;
      }
    });
  }

  @override
  void dispose() {
    _matchState.removeListener(_onMatchStateChanged);
    _clockTimer?.cancel();
    _remoteSub?.cancel();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _onMatchStateChanged() {
    if (_matchState.finished && !_matchSaved) {
      _matchSaved = true;
      _handleMatchFinished();
    }
  }

  void _handleMatchFinished() async {
    await MatchHistoryService.addMatch(_matchState);
    if (!mounted) return;
    _showWinnerOverlay();
  }

  void _showWinnerOverlay() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      pageBuilder: (ctx, _, __) => _WinnerOverlay(
        state: _matchState,
        onDone: () {
          Navigator.of(ctx).pop();
          if (mounted) context.go('/');
        },
        onNewMatch: () {
          Navigator.of(ctx).pop();
          if (mounted) context.go('/setup');
        },
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) return '${d.inHours}:$m:$s';
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return ChangeNotifierProvider.value(
      value: _matchState,
      builder: (context, _) {
        final state = context.watch<MatchState>();
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final ok = await confirmExitMatch(context);
            if (ok && context.mounted) context.go('/setup');
          },
          child: Scaffold(
            backgroundColor: AppColors.bg,
            body: Stack(
              children: [
                // Background image
                Positioned.fill(
                  child: Image.asset(
                    'assets/back.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.expand(),
                  ),
                ),
                // Dark overlay
                Positioned.fill(
                  child: Container(color: Colors.black.withValues(alpha: 0.3)),
                ),
                // Content
                SafeArea(
                  child: Column(children: [
                    // Gold header bar
                    _GoldHeader(state: state, elapsed: _formatDuration(state.elapsed)),
                    // Main scoreboard area
                    Expanded(
                      child: Stack(
                        children: [
                          if (isLandscape)
                            Row(children: [
                              // Black Team (left)
                              Expanded(
                                child: _TeamHalf(
                                  state: state,
                                  side: 0,
                                  isTop: true,
                                  isLandscape: true,
                                ),
                              ),
                              // Yellow Team (right)
                              Expanded(
                                child: _TeamHalf(
                                  state: state,
                                  side: 1,
                                  isTop: false,
                                  isLandscape: true,
                                ),
                              ),
                            ])
                          else
                            Column(children: [
                              // Black Team (top)
                              Expanded(
                                child: _TeamHalf(
                                  state: state,
                                  side: 0,
                                  isTop: true,
                                  isLandscape: false,
                                ),
                              ),
                              // Yellow Team (bottom)
                              Expanded(
                                child: _TeamHalf(
                                  state: state,
                                  side: 1,
                                  isTop: false,
                                  isLandscape: false,
                                ),
                              ),
                            ]),
                          // Center overlays
                          Center(
                            child: isLandscape
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _VSCircle(state: state),
                                      const SizedBox(height: 12),
                                      _SetsPanel(state: state, isLandscape: true),
                                    ],
                                  )
                                : SizedBox(
                                    width: 200,
                                    height: 200,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      clipBehavior: Clip.none,
                                      children: [
                                        _VSCircle(state: state),
                                      ],
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    if (!isLandscape) ...[
                      // Sets panel (bottom in portrait)
                      _SetsPanel(state: state, isLandscape: false),
                      // Action bar (bottom in portrait)
                      _ActionBar(
                        state: state,
                        onSwapSides: () {},
                      ),
                    ],
                  ]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Confirm dialog ───────────────────────────────────────────────────────

Future<bool> confirmExitMatch(BuildContext context) =>
  confirmAction(context,
    title: 'END THE MATCH?',
    message: 'Your current score will be lost.',
    confirmLabel: 'YES, END MATCH',
    cancelLabel: 'KEEP PLAYING',
    icon: Icons.warning_amber_rounded);

Future<bool> confirmAction(BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'YES',
  String cancelLabel = 'CANCEL',
  IconData icon = Icons.warning_amber_rounded,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.7),
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: AppColors.red.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.red, size: 28),
          )),
          const SizedBox(height: 14),
          Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Anton', color: AppColors.gold, fontSize: 22, fontStyle: FontStyle.italic, letterSpacing: 2)),
          const SizedBox(height: 6),
          Text(message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Anton', color: AppColors.muted, fontSize: 13, fontStyle: FontStyle.italic)),
          const SizedBox(height: 22),
          SizedBox(height: 50, child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.gold, AppColors.goldDark]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(fontFamily: 'Anton', fontSize: 14, fontStyle: FontStyle.italic, letterSpacing: 1.5),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(confirmLabel),
            ),
          )),
          const SizedBox(height: 8),
          SizedBox(height: 50, child: TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.text,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(fontFamily: 'Anton', fontSize: 14, fontStyle: FontStyle.italic, letterSpacing: 1.5),
            ),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel),
          )),
        ]),
      ),
    ),
  );
  return ok == true;
}

// ─── Gold Header Bar ──────────────────────────────────────────────────────

class _GoldHeader extends StatelessWidget {
  final MatchState state;
  final String elapsed;
  const _GoldHeader({required this.state, required this.elapsed});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final isComp = state.config.bestOfSets > 1;
    final modeLabel = isComp ? 'COMPETITION' : 'BASIC';
    final modeIcon = isComp ? Icons.emoji_events : Icons.sports_tennis;

    return Container(
      height: isLandscape ? 45 : 60,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.gold, AppColors.goldDark],
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: isLandscape ? 12 : 16),
      child: Row(
        children: [
          // Back + Tournament title
          Expanded(
            child: Row(
              children: [
                GestureDetector(
                  onTap: () async {
                    final ok = await confirmExitMatch(context);
                    if (ok && context.mounted) context.go('/setup');
                  },
                  child: Icon(Icons.arrow_back_ios, color: Colors.black, size: isLandscape ? 14 : 18),
                ),
                SizedBox(width: isLandscape ? 4 : 8),
                Flexible(
                  child: Text(
                    'ULTIMA X GYM',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Anton',
                      color: Colors.black,
                      fontSize: isLandscape ? 11 : 14,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Timer (centered)
          Text(
            elapsed,
            style: TextStyle(
              fontFamily: 'Anton',
              color: Colors.black,
              fontSize: isLandscape ? 20 : 26,
              fontStyle: FontStyle.italic,
              letterSpacing: 2,
            ),
          ),
          // LIVE indicator + Mode + Logo
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // LIVE dot pill
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isLandscape ? 6 : 10,
                    vertical: isLandscape ? 2 : 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: isLandscape ? 6 : 8,
                        height: isLandscape ? 6 : 8,
                        decoration: const BoxDecoration(
                          color: AppColors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text('LIVE', style: TextStyle(
                        fontFamily: 'Anton',
                        color: Colors.black,
                        fontSize: isLandscape ? 8 : 10,
                        fontStyle: FontStyle.italic,
                      )),
                    ],
                  ),
                ),
                if (isLandscape) ...[
                  const SizedBox(width: 6),
                  // COMPETITION / BASIC pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(modeIcon, color: Colors.black, size: 10),
                        const SizedBox(width: 4),
                        Text(
                          modeLabel,
                          style: const TextStyle(
                            fontFamily: 'Anton',
                            color: Colors.black,
                            fontSize: 8,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(width: isLandscape ? 6 : 8),
                // Logo
                Container(
                  width: isLandscape ? 28 : 36,
                  height: isLandscape ? 28 : 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black.withValues(alpha: 0.1), width: 2),
                  ),
                  child: ClipOval(
                    child: Image.asset('assets/logo.png', fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text('S', style: TextStyle(fontFamily: 'Anton', color: Colors.black, fontSize: isLandscape ? 12 : 16)),
                      )),
                  ),
                ),
                SizedBox(width: isLandscape ? 6 : 8),
                Text(
                  'SUMMA',
                  style: TextStyle(
                    fontFamily: 'Anton',
                    color: Colors.black,
                    fontSize: isLandscape ? 12 : 15,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Team Half ────────────────────────────────────────────────────────────

class _TeamHalf extends StatefulWidget {
  final MatchState state;
  final int side;
  final bool isTop;
  final bool isLandscape;
  const _TeamHalf({
    required this.state,
    required this.side,
    required this.isTop,
    this.isLandscape = false,
  });
  @override
  State<_TeamHalf> createState() => _TeamHalfState();
}

class _TeamHalfState extends State<_TeamHalf> {
  int _floaterSeq = 0;
  final List<int> _floaters = [];

  void _onScore() {
    HapticFeedback.lightImpact();
    widget.state.scorePoint(widget.side);
    final id = ++_floaterSeq;
    setState(() => _floaters.add(id));
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _floaters.remove(id));
    });
  }

  bool get _isBlackTeam => widget.side == 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final pts = s.pointLabel(widget.side);
    final games = widget.side == 0 ? s.gamesA : s.gamesB;
    final teamName = s.teamName(widget.side);
    final isLandscape = widget.isLandscape;

    return GestureDetector(
      onTap: _onScore,
      child: Container(
        decoration: BoxDecoration(
          gradient: _isBlackTeam
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF2C2C2C).withValues(alpha: 0.45),
                    const Color(0xFF1A1A1A).withValues(alpha: 0.45),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.gold.withValues(alpha: 0.25),
                    AppColors.goldDark.withValues(alpha: 0.25),
                  ],
                ),
          border: Border(
            right: (_isBlackTeam && isLandscape)
                ? BorderSide(color: AppColors.gold.withValues(alpha: 0.3), width: 1)
                : BorderSide.none,
            left: (!_isBlackTeam && isLandscape)
                ? BorderSide(color: const Color(0xFF2C2C2C).withValues(alpha: 0.3), width: 1)
                : BorderSide.none,
            bottom: (_isBlackTeam && !isLandscape)
                ? BorderSide(color: AppColors.gold.withValues(alpha: 0.3), width: 1)
                : BorderSide.none,
            top: (!_isBlackTeam && !isLandscape)
                ? BorderSide(color: const Color(0xFF2C2C2C).withValues(alpha: 0.3), width: 1)
                : BorderSide.none,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isLandscape ? 12 : 20,
                vertical: isLandscape ? 6 : 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Team label banner
                  _TeamLabelBanner(
                    teamName: teamName,
                    isBlackTeam: _isBlackTeam,
                    isTop: widget.isTop,
                    isLandscape: isLandscape,
                  ),
                  // Score + Games
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Main score
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                            child: Text(
                              pts,
                              key: ValueKey(pts),
                              style: TextStyle(
                                fontFamily: 'Anton',
                                color: AppColors.text,
                                fontSize: isLandscape ? 120 : 100,
                                fontStyle: FontStyle.italic,
                                height: 1,
                              ),
                            ),
                          ),
                          SizedBox(height: isLandscape ? 4 : 8),
                          // Games count
                          Text(
                            '$games',
                            style: TextStyle(
                              fontFamily: 'Anton',
                              color: _isBlackTeam ? AppColors.gold : AppColors.text,
                              fontSize: isLandscape ? 36 : 40,
                              fontStyle: FontStyle.italic,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // +1 floaters
            ..._floaters.map((id) => Positioned.fill(
              key: ValueKey(id),
              child: IgnorePointer(child: _Floater(color: _isBlackTeam ? AppColors.gold : AppColors.text)),
            )),
          ],
        ),
      ),
    );
  }
}

// ─── Team Label Banner (clip-path style) ──────────────────────────────────

class _TeamLabelBanner extends StatelessWidget {
  final String teamName;
  final bool isBlackTeam;
  final bool isTop;
  final bool isLandscape;
  const _TeamLabelBanner({
    required this.teamName,
    required this.isBlackTeam,
    required this.isTop,
    this.isLandscape = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isBlackTeam
        ? AppColors.gold.withValues(alpha: 0.9)
        : const Color(0xFF2C2C2C).withValues(alpha: 0.9);
    final textColor = isBlackTeam ? Colors.black : AppColors.gold;
    final circleColor = isBlackTeam ? Colors.black : AppColors.gold;

    return Align(
      alignment: isBlackTeam ? Alignment.centerLeft : Alignment.centerRight,
      child: ClipPath(
        clipper: isBlackTeam ? _LeftBannerClipper() : _RightBannerClipper(),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            isBlackTeam ? 16 : (isLandscape ? 30 : 40),
            isLandscape ? 6 : 10,
            isBlackTeam ? (isLandscape ? 30 : 40) : 16,
            isLandscape ? 6 : 10,
          ),
          color: bgColor,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: isBlackTeam
                ? [
                    Container(
                      width: isLandscape ? 14 : 18,
                      height: isLandscape ? 14 : 18,
                      decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
                    ),
                    SizedBox(width: isLandscape ? 6 : 10),
                    Text(
                      teamName.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Anton',
                        color: textColor,
                        fontSize: isLandscape ? 14 : 18,
                        fontStyle: FontStyle.italic,
                        letterSpacing: isLandscape ? 1.2 : 2,
                      ),
                    ),
                  ]
                : [
                    Text(
                      teamName.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Anton',
                        color: textColor,
                        fontSize: isLandscape ? 14 : 18,
                        fontStyle: FontStyle.italic,
                        letterSpacing: isLandscape ? 1.2 : 2,
                      ),
                    ),
                    SizedBox(width: isLandscape ? 6 : 10),
                    Container(
                      width: isLandscape ? 14 : 18,
                      height: isLandscape ? 14 : 18,
                      decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

class _LeftBannerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - 24, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _RightBannerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(24, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

// ─── VS Circle ────────────────────────────────────────────────────────────

class _VSCircle extends StatelessWidget {
  final MatchState state;
  const _VSCircle({required this.state});

  @override
  Widget build(BuildContext context) {
    final phase = state.phase;
    if (phase == ScorePhase.matchpoint) {
      return Pulse(
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.red, Color(0xFFCC0000)],
            ),
            border: Border.all(color: Colors.black.withValues(alpha: 0.3), width: 2),
            boxShadow: [BoxShadow(color: AppColors.red.withValues(alpha: 0.5), blurRadius: 20)],
          ),
          alignment: Alignment.center,
          child: const Text('MP', style: TextStyle(
            fontFamily: 'Anton', color: Colors.white, fontSize: 22, fontStyle: FontStyle.italic)),
        ),
      );
    }

    if (phase == ScorePhase.deuce) {
      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.gold, AppColors.goldDark],
          ),
          border: Border.all(color: Colors.black.withValues(alpha: 0.3), width: 2),
        ),
        alignment: Alignment.center,
        child: const Text('DEUCE', style: TextStyle(
          fontFamily: 'Anton', color: Colors.black, fontSize: 14, fontStyle: FontStyle.italic)),
      );
    }

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gold, AppColors.goldDark],
        ),
        border: Border.all(color: Colors.black.withValues(alpha: 0.3), width: 2),
      ),
      alignment: Alignment.center,
      child: const Text('VS', style: TextStyle(
        fontFamily: 'Anton', color: Colors.black, fontSize: 26, fontStyle: FontStyle.italic)),
    );
  }
}

// ─── Sets Panel ───────────────────────────────────────────────────────────

class _SetsPanel extends StatelessWidget {
  final MatchState state;
  final bool isLandscape;
  const _SetsPanel({required this.state, this.isLandscape = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isLandscape ? 130 : null,
      margin: isLandscape ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 80, vertical: 8),
      padding: isLandscape
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
          : const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: isLandscape ? 0.95 : 0.85),
        borderRadius: BorderRadius.circular(isLandscape ? 14 : 16),
        border: Border.all(color: AppColors.red.withValues(alpha: isLandscape ? 0.9 : 0.8), width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('SETS', style: TextStyle(
            fontFamily: 'Anton', color: AppColors.red, fontSize: isLandscape ? 10 : 12, fontStyle: FontStyle.italic, letterSpacing: 1)),
          SizedBox(height: isLandscape ? 2 : 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${state.setsWonA}', style: TextStyle(
                fontFamily: 'Anton', color: AppColors.red, fontSize: isLandscape ? 32 : 36, fontStyle: FontStyle.italic)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isLandscape ? 6 : 8),
                child: Text(':', style: TextStyle(
                  fontFamily: 'Anton', color: AppColors.red, fontSize: isLandscape ? 24 : 28, fontStyle: FontStyle.italic)),
              ),
              Text('${state.setsWonB}', style: TextStyle(
                fontFamily: 'Anton', color: AppColors.red, fontSize: isLandscape ? 32 : 36, fontStyle: FontStyle.italic)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Action Bar ───────────────────────────────────────────────────────────

class _ActionBar extends StatelessWidget {
  final MatchState state;
  final VoidCallback onSwapSides;
  const _ActionBar({required this.state, required this.onSwapSides});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Expanded(child: _ActionBtn(
            icon: Icons.undo_rounded, label: 'UNDO',
            onTap: () { HapticFeedback.lightImpact(); state.undo(); },
          )),
          Expanded(child: _ActionBtn(
            icon: Icons.refresh_rounded, label: 'RESET',
            onTap: () async {
              final confirm = await confirmAction(context,
                title: 'RESET MATCH?',
                message: 'This will clear all scores and sets.',
                confirmLabel: 'RESET',
                cancelLabel: 'CANCEL',
              );
              if (confirm) state.reset();
            },
          )),
          Expanded(child: _ActionBtn(
            icon: Icons.history_rounded, label: 'HISTORY',
            onTap: () => context.push('/history'),
          )),
          Expanded(child: _ActionBtn(
            icon: Icons.cast_rounded, label: 'BILLBOARD',
            accent: true,
            onTap: () => context.push('/billboard', extra: state),
          )),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accent;
  const _ActionBtn({required this.icon, required this.label, required this.onTap, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: accent
            ? BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.gold.withValues(alpha: 0.2), AppColors.goldDark.withValues(alpha: 0.2)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: accent ? AppColors.gold : AppColors.text, size: 20),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(
              fontFamily: 'Anton',
              color: accent ? AppColors.gold : AppColors.muted,
              fontSize: 9,
              fontStyle: FontStyle.italic,
              letterSpacing: 0.8,
            )),
          ],
        ),
      ),
    );
  }
}

// ─── Floater (+1) ─────────────────────────────────────────────────────────

class _Floater extends StatefulWidget {
  final Color color;
  const _Floater({required this.color});
  @override
  State<_Floater> createState() => _FloaterState();
}

class _FloaterState extends State<_Floater> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 700))..forward();
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: _c, builder: (_, __) {
      final t = _c.value;
      return Opacity(
        opacity: (1 - t).clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, -28 * t),
          child: Center(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: widget.color, borderRadius: BorderRadius.circular(999),
              boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.6), blurRadius: 14)]),
            child: const Text('+1', style: TextStyle(
              fontFamily: 'Anton', color: Colors.black, fontSize: 18, fontStyle: FontStyle.italic, letterSpacing: 1)),
          )),
        ),
      );
    });
  }
}

// ─── 2-Stage Winner Overlay ───────────────────────────────────────────────

class _WinnerOverlay extends StatefulWidget {
  final MatchState state;
  final VoidCallback onDone;
  final VoidCallback onNewMatch;
  const _WinnerOverlay({required this.state, required this.onDone, required this.onNewMatch});
  @override
  State<_WinnerOverlay> createState() => _WinnerOverlayState();
}

class _WinnerOverlayState extends State<_WinnerOverlay> {
  int _stage = 1;
  Timer? _stageTimer;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    // Auto-advance to stage 2 after 15s
    _stageTimer = Timer(const Duration(seconds: 15), () {
      if (mounted) setState(() => _stage = 2);
    });
    // Auto-dismiss after 60s
    _dismissTimer = Timer(const Duration(seconds: 60), () {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _stageTimer?.cancel();
    _dismissTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) return '${d.inHours}:$m:$s';
    return '${m}m ${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final winnerIdx = s.winner ?? 0;
    final winnerName = s.teamName(winnerIdx);
    final isBlack = winnerIdx == 0;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return GestureDetector(
      onTap: () {
        if (_stage == 1) {
          _stageTimer?.cancel();
          setState(() => _stage = 2);
        } else {
          widget.onNewMatch();
        }
      },
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.black.withValues(alpha: 0.96),
                const Color(0xFF141414).withValues(alpha: 0.98),
              ],
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: _stage == 1
                ? _buildStage1(winnerName, isBlack, isLandscape)
                : _buildStage2(s, winnerIdx, winnerName, isBlack, isLandscape),
          ),
        ),
      ),
    );
  }

  Widget _buildStage1(String winnerName, bool isBlack, bool isLandscape) {
    return Column(
      key: const ValueKey('stage1'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Trophy
        Icon(Icons.emoji_events, color: AppColors.gold, size: isLandscape ? 64 : 120),
        SizedBox(height: isLandscape ? 12 : 24),
        Text('MATCH WINNER', style: TextStyle(
          fontFamily: 'Anton', color: AppColors.gold, fontSize: isLandscape ? 26 : 36, fontStyle: FontStyle.italic, letterSpacing: isLandscape ? 3 : 4)),
        SizedBox(height: isLandscape ? 8 : 16),
        Container(
          padding: EdgeInsets.symmetric(horizontal: isLandscape ? 24 : 32, vertical: isLandscape ? 10 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: AppColors.gold.withValues(alpha: 0.2),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.5), width: 2),
          ),
          child: Text(
            winnerName.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Anton',
              color: isBlack ? AppColors.text : AppColors.gold,
              fontSize: isLandscape ? 22 : 32,
              fontStyle: FontStyle.italic,
              letterSpacing: 2,
            ),
          ),
        ),
        SizedBox(height: isLandscape ? 20 : 40),
        Text('TAP TO CONTINUE', style: TextStyle(
          fontFamily: 'Anton', color: AppColors.gold.withValues(alpha: 0.5), fontSize: isLandscape ? 11 : 14, fontStyle: FontStyle.italic, letterSpacing: 2)),
      ],
    );
  }

  Widget _buildStage2(MatchState s, int winnerIdx, String winnerName, bool isBlack, bool isLandscape) {
    return SafeArea(
      child: Padding(
        key: const ValueKey('stage2'),
        padding: EdgeInsets.all(isLandscape ? 10 : 20),
        child: Column(
          children: [
            // Header row
            Container(
              padding: EdgeInsets.only(bottom: isLandscape ? 8 : 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.6), width: isLandscape ? 2 : 3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.emoji_events, color: AppColors.gold, size: isLandscape ? 28 : 48),
                  SizedBox(width: isLandscape ? 10 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('MATCH WINNER', style: TextStyle(
                          fontFamily: 'Anton', color: AppColors.gold, fontSize: isLandscape ? 13 : 20, fontStyle: FontStyle.italic, letterSpacing: isLandscape ? 2 : 4)),
                        Text(winnerName.toUpperCase(), style: TextStyle(
                          fontFamily: 'Anton', color: isBlack ? AppColors.text : AppColors.gold, fontSize: isLandscape ? 16 : 24, fontStyle: FontStyle.italic, letterSpacing: isLandscape ? 2 : 3)),
                      ],
                    ),
                  ),
                  // Stats
                  Row(children: [
                    _StatBox(label: 'Final Sets', value: '${s.setsWonA}-${s.setsWonB}'),
                    SizedBox(width: isLandscape ? 4 : 8),
                    _StatBox(label: 'Duration', value: _formatDuration(s.elapsed)),
                  ]),
                ],
              ),
            ),
            SizedBox(height: isLandscape ? 8 : 20),
            // Sets breakdown table
            Expanded(
              child: Container(
                padding: EdgeInsets.all(isLandscape ? 8 : 16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(isLandscape ? 12 : 20),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.6), width: isLandscape ? 2 : 3),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.only(bottom: isLandscape ? 6 : 12),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.7), width: isLandscape ? 2 : 3)),
                      ),
                      child: Center(
                        child: Text('SETS BREAKDOWN', style: TextStyle(
                          fontFamily: 'Anton', color: AppColors.gold, fontSize: isLandscape ? 14 : 22, fontStyle: FontStyle.italic, letterSpacing: isLandscape ? 2 : 4)),
                      ),
                    ),
                    SizedBox(height: isLandscape ? 4 : 8),
                    // Table header
                    Container(
                      padding: EdgeInsets.symmetric(vertical: isLandscape ? 6 : 12),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [AppColors.gold, AppColors.goldDark]),
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text('SET', textAlign: TextAlign.center, style: TextStyle(
                            fontFamily: 'Anton', color: Colors.black, fontSize: isLandscape ? 10 : 14, fontStyle: FontStyle.italic, letterSpacing: isLandscape ? 1 : 2))),
                          Expanded(child: Text('BLACK', textAlign: TextAlign.center, style: TextStyle(
                            fontFamily: 'Anton', color: Colors.black, fontSize: isLandscape ? 10 : 14, fontStyle: FontStyle.italic, letterSpacing: isLandscape ? 1 : 2))),
                          Expanded(child: Text('YELLOW', textAlign: TextAlign.center, style: TextStyle(
                            fontFamily: 'Anton', color: Colors.black, fontSize: isLandscape ? 10 : 14, fontStyle: FontStyle.italic, letterSpacing: isLandscape ? 1 : 2))),
                          Expanded(child: Text('WINNER', textAlign: TextAlign.center, style: TextStyle(
                            fontFamily: 'Anton', color: Colors.black, fontSize: isLandscape ? 10 : 14, fontStyle: FontStyle.italic, letterSpacing: isLandscape ? 1 : 2))),
                        ],
                      ),
                    ),
                    // Table rows
                    Expanded(
                      child: ListView.builder(
                        itemCount: s.setsA.length,
                        itemBuilder: (ctx, i) {
                          final blackWin = s.setsA[i] > s.setsB[i];
                          return Container(
                            padding: EdgeInsets.symmetric(vertical: isLandscape ? 6 : 12),
                            decoration: BoxDecoration(
                              color: i.isEven ? Colors.white.withValues(alpha: 0.02) : Colors.white.withValues(alpha: 0.06),
                              border: Border(bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.2))),
                            ),
                            child: Row(
                              children: [
                                Expanded(child: Text('Set ${i + 1}', textAlign: TextAlign.center, style: TextStyle(
                                  fontFamily: 'Anton', color: AppColors.text, fontSize: isLandscape ? 12 : 16, fontStyle: FontStyle.italic))),
                                Expanded(child: Text('${s.setsA[i]}', textAlign: TextAlign.center, style: TextStyle(
                                  fontFamily: 'Anton', color: blackWin ? AppColors.gold : AppColors.text, fontSize: isLandscape ? 12 : 16,
                                  fontStyle: FontStyle.italic, fontWeight: blackWin ? FontWeight.w700 : FontWeight.w400))),
                                Expanded(child: Text('${s.setsB[i]}', textAlign: TextAlign.center, style: TextStyle(
                                  fontFamily: 'Anton', color: !blackWin ? AppColors.gold : AppColors.text, fontSize: isLandscape ? 12 : 16,
                                  fontStyle: FontStyle.italic, fontWeight: !blackWin ? FontWeight.w700 : FontWeight.w400))),
                                Expanded(child: Text(blackWin ? 'BLACK' : 'YELLOW', textAlign: TextAlign.center, style: TextStyle(
                                  fontFamily: 'Anton', color: AppColors.text, fontSize: isLandscape ? 12 : 16, fontStyle: FontStyle.italic))),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: isLandscape ? 8 : 16),
            // Bottom buttons
            Row(children: [
              Expanded(child: SecondaryButton(label: 'GO TO HISTORY', icon: Icons.history, onPressed: () {
                Navigator.of(context).pop();
                context.go('/setup');
                context.push('/history');
              })),
              SizedBox(width: isLandscape ? 8 : 12),
              Expanded(child: PrimaryButton(label: 'NEW MATCH', onPressed: widget.onNewMatch)),
            ]),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isLandscape ? 8 : 14, vertical: isLandscape ? 4 : 10),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(isLandscape ? 10 : 14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6), width: isLandscape ? 1.5 : 2),
      ),
      child: Column(
        children: [
          Text(label.toUpperCase(), style: TextStyle(
            fontFamily: 'Anton', color: AppColors.gold, fontSize: isLandscape ? 8 : 10, fontStyle: FontStyle.italic, letterSpacing: 1)),
          SizedBox(height: isLandscape ? 2 : 4),
          Text(value, style: TextStyle(
            fontFamily: 'Anton', color: AppColors.text, fontSize: isLandscape ? 14 : 20, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}
