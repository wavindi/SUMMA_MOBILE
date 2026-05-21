import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'billboard/billboard_screen.dart';
import 'models/match_config.dart';
import 'models/sport.dart';
import 'scoring/rules.dart';
import 'screens/help_screen.dart';
import 'screens/history_screen.dart';
import 'screens/match_setup_screen.dart';
import 'screens/pair_remote_screen.dart';
import 'screens/privacy_screen.dart';
import 'screens/scoreboard_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/wajdi_splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const SummaApp());
}

class SummaApp extends StatelessWidget {
  const SummaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SUMMA_Mobile',
      debugShowCheckedModeBanner: false,
      theme: buildDarkTheme(),
      themeMode: ThemeMode.dark,
      routerConfig: _router,
    );
  }
}

CustomTransitionPage<T> _slidePage<T>(Widget child, {Offset begin = const Offset(0.06, 0)}) {
  return CustomTransitionPage<T>(
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    child: child,
    transitionsBuilder: (context, anim, secondary, child) {
      final eased = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: eased,
        child: SlideTransition(
          position: Tween(begin: begin, end: Offset.zero).animate(eased),
          child: child,
        ),
      );
    },
  );
}

CustomTransitionPage<T> _fadePage<T>(Widget child) {
  return CustomTransitionPage<T>(
    transitionDuration: const Duration(milliseconds: 480),
    child: child,
    transitionsBuilder: (context, anim, secondary, child) =>
        FadeTransition(opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut), child: child),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', pageBuilder: (_, s) => _fadePage(const WajdiSplashScreen())),
    GoRoute(path: '/splash', pageBuilder: (_, s) => _fadePage(const SplashScreen())),
    GoRoute(path: '/setup', pageBuilder: (_, s) => _fadePage(const MatchSetupScreen())),
    GoRoute(
      path: '/pair',
      pageBuilder: (_, state) {
        final cfg = state.extra as MatchConfig? ?? const MatchConfig(sport: Sport.padel);
        return _slidePage(PairRemoteScreen(config: cfg));
      },
    ),
    GoRoute(path: '/history', pageBuilder: (_, s) => _slidePage(const HistoryScreen())),
    GoRoute(path: '/settings', pageBuilder: (_, s) => _slidePage(const SettingsScreen())),
    GoRoute(path: '/privacy', pageBuilder: (_, s) => _slidePage(const PrivacyScreen())),
    GoRoute(path: '/help', pageBuilder: (_, s) => _slidePage(const HelpScreen())),
    GoRoute(
      path: '/score',
      pageBuilder: (_, state) {
        final cfg = state.extra as MatchConfig? ?? const MatchConfig(sport: Sport.padel);
        return _slidePage(ScoreboardScreen(config: cfg));
      },
    ),
    GoRoute(
      path: '/score-quick',
      pageBuilder: (_, s) => _slidePage(const ScoreboardScreen(config: MatchConfig(sport: Sport.padel))),
    ),
    GoRoute(
      path: '/billboard',
      pageBuilder: (_, state) {
        final s = state.extra as MatchState;
        final auto = state.uri.queryParameters['auto'] == 'true';
        return _fadePage(BillboardScreen(state: s, auto: auto));
      },
    ),
  ],
);
