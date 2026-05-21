import 'package:flutter/material.dart';

/// Wrap any tappable in a quick scale-down feedback.
class TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final BorderRadius? borderRadius;
  const TapScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
    this.borderRadius,
  });
  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 90), value: 1,
  );

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  void _down(_) => _c.animateTo(widget.scale, curve: Curves.easeOut);
  void _up(_) => _c.animateTo(1, curve: Curves.easeOutBack);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _down, onTapUp: _up, onTapCancel: () => _c.animateTo(1),
      onTap: widget.onTap, onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.scale(scale: _c.value, child: child),
        child: widget.child,
      ),
    );
  }
}

/// Slide-and-fade entry, optionally delayed for staggered sequences.
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset from;
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 480),
    this.from = const Offset(0, 16),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration + delay,
      curve: Interval(
        delay.inMilliseconds / (duration + delay).inMilliseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: from * (1 - t), child: child),
      ),
      child: child,
    );
  }
}

/// Animated swap when a label/number changes.
class AnimatedSwap extends StatelessWidget {
  final String value;
  final TextStyle style;
  final TextAlign textAlign;
  final Duration duration;
  final Axis axis;
  const AnimatedSwap({
    super.key,
    required this.value,
    required this.style,
    this.textAlign = TextAlign.center,
    this.duration = const Duration(milliseconds: 280),
    this.axis = Axis.vertical,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) {
        final slide = Tween<Offset>(
          begin: axis == Axis.vertical ? const Offset(0, 0.4) : const Offset(0.4, 0),
          end: Offset.zero,
        ).animate(anim);
        return ClipRect(child: SlideTransition(
          position: slide,
          child: FadeTransition(opacity: anim, child: child),
        ));
      },
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.center,
        children: [...previous, if (current != null) current],
      ),
      child: Text(value,
        key: ValueKey(value),
        textAlign: textAlign,
        style: style),
    );
  }
}

/// Soft pulsing scale — for "DEUCE" / "MATCH POINT" pills, status dots, etc.
class Pulse extends StatefulWidget {
  final Widget child;
  final double minScale;
  final double maxScale;
  final Duration duration;
  const Pulse({
    super.key,
    required this.child,
    this.minScale = 0.96,
    this.maxScale = 1.06,
    this.duration = const Duration(milliseconds: 1100),
  });
  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => Transform.scale(
        scale: widget.minScale + (widget.maxScale - widget.minScale) * Curves.easeInOut.transform(_c.value),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Expanding ripple at a tap position. One-shot.
class RippleBurst extends StatefulWidget {
  final Offset center;
  final Color color;
  final double maxRadius;
  final VoidCallback? onDone;
  const RippleBurst({super.key, required this.center, required this.color, this.maxRadius = 220, this.onDone});
  @override
  State<RippleBurst> createState() => _RippleBurstState();
}

class _RippleBurstState extends State<RippleBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520))
    ..forward().whenComplete(() => widget.onDone?.call());

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = Curves.easeOut.transform(_c.value);
        return CustomPaint(
          painter: _RipplePainter(widget.center, widget.color, widget.maxRadius * t, 1 - t),
          child: const SizedBox.expand(),
        );
      },
    ));
  }
}

class _RipplePainter extends CustomPainter {
  final Offset c; final Color color; final double r; final double alpha;
  _RipplePainter(this.c, this.color, this.r, this.alpha);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: alpha * 0.45);
    canvas.drawCircle(c, r, paint);
    final stroke = Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(c, r, stroke);
  }
  @override
  bool shouldRepaint(covariant _RipplePainter old) => old.r != r || old.alpha != alpha;
}
