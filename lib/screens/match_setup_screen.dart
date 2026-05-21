import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/match_config.dart';
import '../models/sport.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';

/// Mode selection screen matching SUMMAV3's premium card-based UI.
/// Three cards: BASIC, COMPETITION, TOURNAMENT (locked).
class MatchSetupScreen extends StatefulWidget {
  const MatchSetupScreen({super.key});
  @override
  State<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  void _selectMode(String mode) {
    final int bestOf;
    switch (mode) {
      case 'basic':
        bestOf = 3;
        break;
      case 'competition':
        bestOf = 3;
        break;
      default:
        return; // tournament is locked
    }

    final cfg = MatchConfig(
      sport: Sport.padel,
      teamA: 'BLACK TEAM',
      teamB: 'YELLOW TEAM',
      badgeA: 0, // black
      badgeB: 1, // gold
      bestOfSets: bestOf,
      goldenPoint: true,
    );
    context.push('/pair', extra: cfg);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final isWide = screenWidth > 600 || isLandscape;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.2,
            colors: [
              Color(0xFF1D242D),
              Color(0xFF0A0D12),
              Color(0xFF02040A),
            ],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar with settings/history
              Padding(
                padding: EdgeInsets.fromLTRB(8, isLandscape ? 0 : 8, 8, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.history, color: AppColors.muted, size: 24),
                      onPressed: () => context.push('/history'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, color: AppColors.muted, size: 24),
                      onPressed: () => context.push('/settings'),
                    ),
                  ],
                ),
              ),
              if (!isLandscape) const Spacer(flex: 2) else const SizedBox(height: 10),
              // Title
              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: Column(
                  children: [
                    Text(
                      'SELECT MATCH MODE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Anton',
                        color: AppColors.gold,
                        fontSize: isLandscape ? 24 : 32,
                        fontWeight: FontWeight.w400,
                        letterSpacing: isLandscape ? 4 : 6,
                      ),
                    ),
                    SizedBox(height: isLandscape ? 8 : 16),
                    Container(
                      width: isLandscape ? 48 : 64,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppColors.gold,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isLandscape ? 20 : 40),
              // Cards
              Expanded(
                flex: isLandscape ? 15 : 8,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: isWide ? (isLandscape ? 20 : 48) : 20),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: FadeSlideIn(
                              delay: const Duration(milliseconds: 200),
                              child: _ModeCard(
                                mode: 'basic',
                                onTap: () => _selectMode('basic'),
                              ),
                            )),
                            SizedBox(width: isLandscape ? 12 : 20),
                            Expanded(child: FadeSlideIn(
                              delay: const Duration(milliseconds: 350),
                              child: _ModeCard(
                                mode: 'competition',
                                onTap: () => _selectMode('competition'),
                              ),
                            )),
                            SizedBox(width: isLandscape ? 12 : 20),
                            Expanded(child: FadeSlideIn(
                              delay: const Duration(milliseconds: 500),
                              child: const _ModeCard(mode: 'tournament'),
                            )),
                          ],
                        )
                      : Column(
                          children: [
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 200),
                              child: _ModeCard(
                                mode: 'basic',
                                onTap: () => _selectMode('basic'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            FadeSlideIn(
                              delay: const Duration(milliseconds: 350),
                              child: _ModeCard(
                                mode: 'competition',
                                onTap: () => _selectMode('competition'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const FadeSlideIn(
                              delay: Duration(milliseconds: 500),
                              child: _ModeCard(mode: 'tournament'),
                            ),
                          ],
                        ),
                ),
              ),
              if (!isLandscape) const Spacer() else const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatefulWidget {
  final String mode;
  final VoidCallback? onTap;
  const _ModeCard({required this.mode, this.onTap});
  @override
  State<_ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<_ModeCard> {
  bool _pressed = false;

  bool get _isLocked => widget.mode == 'tournament';

  @override
  Widget build(BuildContext context) {
    final isLocked = _isLocked;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return GestureDetector(
      onTapDown: isLocked ? null : (_) => setState(() => _pressed = true),
      onTapUp: isLocked ? null : (_) => setState(() => _pressed = false),
      onTapCancel: isLocked ? null : () => setState(() => _pressed = false),
      onTap: isLocked ? null : widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          vertical: isLandscape ? 16 : 28,
          horizontal: isLandscape ? 16 : 24,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isLocked
              ? const Color(0x0AFFFFFF)
              : _pressed
                  ? const Color(0x30D4AF37)
                  : const Color(0x12D4AF37),
          border: Border.all(
            color: isLocked
                ? const Color(0x4DB4B4B4)
                : _pressed
                    ? AppColors.gold
                    : const Color(0x66D4AF37),
            width: isLocked ? 1 : 2,
          ),
        ),
        child: Stack(
          children: [
            // PREMIUM ribbon for tournament
            if (isLocked)
              Positioned(
                top: -4,
                right: -16,
                child: Transform.rotate(
                  angle: 0.61, // ~35 degrees
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 3),
                    color: const Color(0x14FFFFFF),
                    child: const Text(
                      'PREMIUM',
                      style: TextStyle(
                        fontFamily: 'Anton',
                        color: Color(0xFFDDDDDD),
                        fontSize: 10,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                ),
              ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                SizedBox(
                  width: isLandscape ? 60 : 80,
                  height: isLandscape ? 60 : 80,
                  child: _buildIcon(),
                ),
                const SizedBox(height: 12),
                // Mode name
                Text(
                  _modeName,
                  style: TextStyle(
                    fontFamily: 'Anton',
                    color: isLocked ? const Color(0xFFD4D4D4) : AppColors.text,
                    fontSize: isLandscape ? 20 : 28,
                    letterSpacing: isLandscape ? 2 : 4,
                  ),
                ),
                const SizedBox(height: 10),
                // Pills
                _buildPills(),
                const SizedBox(height: 12),
                // Tagline
                Text(
                  _tagline,
                  style: TextStyle(
                    color: isLocked
                        ? const Color(0x88DCDCDC)
                        : const Color(0x88FFFFFF),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String get _modeName => switch (widget.mode) {
    'basic' => 'BASIC',
    'competition' => 'COMPETITION',
    'tournament' => 'TOURNAMENT',
    _ => '',
  };

  String get _tagline => switch (widget.mode) {
    'basic' => 'Casual · Décontracté',
    'competition' => 'Official · Officiel',
    'tournament' => 'Coming soon · Bientôt',
    _ => '',
  };

  Widget _buildIcon() {
    final color = _isLocked ? const Color(0xFFC9C9C9) : AppColors.gold;
    return switch (widget.mode) {
      'basic' => CustomPaint(painter: _BasicIconPainter(color)),
      'competition' => CustomPaint(painter: _CompetitionIconPainter(color)),
      'tournament' => CustomPaint(painter: _TournamentIconPainter(color)),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _buildPills() {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    if (widget.mode == 'basic') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Pill(label: '3', isLandscape: isLandscape),
          SizedBox(width: isLandscape ? 6 : 10),
          Text('↔', style: TextStyle(
            color: AppColors.gold.withValues(alpha: 0.85), fontSize: isLandscape ? 18 : 24)),
        ],
      );
    }
    if (widget.mode == 'competition') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final n in ['1', '3', '5', '7']) ...[
            _Pill(label: n, isLandscape: isLandscape),
            if (n != '7') SizedBox(width: isLandscape ? 4 : 8),
          ],
        ],
      );
    }
    // Tournament - lock icon
    return Icon(Icons.lock_outline, color: const Color(0xFFC9C9C9), size: isLandscape ? 28 : 36);
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool isLandscape;
  const _Pill({required this.label, this.isLandscape = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: isLandscape ? 30 : 40,
      height: isLandscape ? 30 : 40,
      decoration: const BoxDecoration(
        color: AppColors.gold,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Anton',
          color: const Color(0xFF0A0D12),
          fontSize: isLandscape ? 14 : 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ── Custom Painters for Mode Card Icons ──

class _BasicIconPainter extends CustomPainter {
  final Color color;
  _BasicIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    // Racquet head (ellipse)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.35), width: size.width * 0.6, height: size.height * 0.55),
      paint,
    );

    // Handle
    final handlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width / 2, size.height * 0.62),
      Offset(size.width / 2, size.height * 0.95),
      handlePaint,
    );

    // Center dot
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.32),
      size.width * 0.1,
      Paint()..color = color.withValues(alpha: 0.25),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CompetitionIconPainter extends CustomPainter {
  final Color color;
  _CompetitionIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final w = size.width;
    final h = size.height;

    // Trophy cup
    final path = Path()
      ..moveTo(w * 0.3, h * 0.15)
      ..lineTo(w * 0.3, h * 0.3)
      ..quadraticBezierTo(w * 0.3, h * 0.45, w * 0.4, h * 0.5)
      ..lineTo(w * 0.35, h * 0.7)
      ..lineTo(w * 0.65, h * 0.7)
      ..lineTo(w * 0.6, h * 0.5)
      ..quadraticBezierTo(w * 0.7, h * 0.45, w * 0.7, h * 0.3)
      ..lineTo(w * 0.7, h * 0.15)
      ..close();
    canvas.drawPath(path, paint);

    // Base
    final fillPaint = Paint()..color = color;
    canvas.drawRect(Rect.fromLTWH(w * 0.25, h * 0.7, w * 0.5, h * 0.08), fillPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.2, h * 0.78, w * 0.6, h * 0.06), const Radius.circular(3)),
      fillPaint,
    );

    // Top rim
    canvas.drawLine(Offset(w * 0.25, h * 0.15), Offset(w * 0.75, h * 0.15),
      Paint()..color = color..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TournamentIconPainter extends CustomPainter {
  final Color color;
  _TournamentIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Podium bars
    canvas.drawRect(Rect.fromLTWH(w * 0.35, h * 0.4, w * 0.3, h * 0.4),
      Paint()..color = color.withValues(alpha: 0.85));
    canvas.drawRect(Rect.fromLTWH(w * 0.05, h * 0.6, w * 0.3, h * 0.2),
      Paint()..color = color.withValues(alpha: 0.55));
    canvas.drawRect(Rect.fromLTWH(w * 0.65, h * 0.5, w * 0.3, h * 0.3),
      Paint()..color = color.withValues(alpha: 0.7));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
