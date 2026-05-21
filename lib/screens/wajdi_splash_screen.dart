import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// A premium, cinematic introductory splash screen displaying "WAJDI".
/// The letters elegantly fade and scale in while the tracking (letter spacing)
/// contracts from a cinematic spread down to a modern, clean spacing.
class WajdiSplashScreen extends StatefulWidget {
  const WajdiSplashScreen({super.key});

  @override
  State<WajdiSplashScreen> createState() => _WajdiSplashScreenState();
}

class _WajdiSplashScreenState extends State<WajdiSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _trackingAnimation;
  late final Animation<double> _subtitleOpacity;

  bool _isNavigating = false;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    // Fade-in the main brand title
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      ),
    );

    // Softly scale up the title (camera dolly-in feel)
    _scaleAnimation = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    // Cinematic tracking (letter-spacing) contraction
    _trackingAnimation = Tween<double>(begin: 28.0, end: 12.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    // Staggered subtitle fade-in ("PRESENTS")
    _subtitleOpacity = Tween<double>(begin: 0.0, end: 0.7).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.9, curve: Curves.easeIn),
      ),
    );

    // Start the cinematic animation
    _controller.forward();

    // Auto navigate after animation and brief pause
    _navigationTimer = Timer(const Duration(milliseconds: 3200), _navigateToNext);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _navigateToNext() {
    if (_isNavigating) return;
    setState(() {
      _isNavigating = true;
    });
    if (mounted) {
      // Transition to the standard tap-to-start splash screen
      context.go('/splash');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _navigateToNext, // Tap anywhere to skip intro
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: [
            // Soft glowing radial background to provide depth
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.85,
                  colors: [
                    Color(0x18D4AF37), // Extremely subtle gold aura
                    Colors.black,
                  ],
                  stops: [0.0, 1.0],
                ),
              ),
            ),
            // Decorative subtle background ring representing the brand's eye logo
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value * 0.12, // extremely subtle
                    child: Transform.scale(
                      scale: _scaleAnimation.value * 1.1,
                      child: Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFD4AF37),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Cinematic Text Layout
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Main Title "WAJDI"
                          Text(
                            'WAJDI',
                            style: TextStyle(
                              fontFamily: 'Anton',
                              fontSize: 54,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                              letterSpacing: _trackingAnimation.value,
                              shadows: const [
                                Shadow(
                                  color: Color(0x33D4AF37),
                                  blurRadius: 15,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Subtitle "PRESENTS"
                          Opacity(
                            opacity: _subtitleOpacity.value,
                            child: const Text(
                              'P R E S E N T S',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFD4AF37),
                                letterSpacing: 8.0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Skip indicator at the bottom right
            Positioned(
              bottom: 24,
              right: 24,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Opacity(
                    opacity: (_fadeAnimation.value > 0.5) ? 0.35 : 0.0,
                    child: child,
                  );
                },
                child: const Text(
                  'TAP TO SKIP',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
