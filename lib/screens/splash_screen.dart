import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Full-screen splash image matching SUMMAV3.
/// Tap anywhere to dismiss → navigate to mode selection.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (mounted) context.go('/setup');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _dismiss,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            return Opacity(
              opacity: Curves.easeOut.transform(_c.value),
              child: child,
            );
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Splash image
              Image.asset(
                'assets/splash.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/splash.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.expand(),
                ),
              ),
              // Subtle tap hint at bottom
              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: _c.value > 0.8 ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 600),
                  child: const Center(
                    child: Text(
                      'TAP TO START',
                      style: TextStyle(
                        fontFamily: 'Anton',
                        color: Color(0x88D4AF37),
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 6,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
