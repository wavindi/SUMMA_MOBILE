import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/match_history_service.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';
import '../widgets/primary_button.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.gold), onPressed: () => context.pop()),
        title: const Text('PRIVACY & DATA', style: TextStyle(fontFamily: 'Anton', fontSize: 18, fontStyle: FontStyle.italic, color: AppColors.gold, letterSpacing: 2)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            FadeSlideIn(child: _Hero()),
            const SizedBox(height: 18),

            const _Section('WHAT WE COLLECT'),
            const _Group(children: [
              _Item(icon: Icons.account_circle_outlined, title: 'Account info',
                body: 'Email, display name, avatar — used only to sign you in and sync your matches between devices.'),
              _Item(icon: Icons.scoreboard_outlined, title: 'Match data',
                body: 'Final scores, set history, sport, opponent names you typed. Stored on our servers so your history follows you.'),
              _Item(icon: Icons.bluetooth_outlined, title: 'ESP32 remote IDs',
                body: 'Bluetooth identifiers of paired remotes, kept locally on your device. Never uploaded.'),
              _Item(icon: Icons.tune, title: 'App preferences',
                body: 'Theme, language, billboard layout. Synced to your account so your settings travel with you.'),
            ]),

            const SizedBox(height: 18),
            const _Section('WHAT WE DON’T DO'),
            const _Group(children: [
              _Item(icon: Icons.location_off_outlined, title: 'No location tracking',
                body: 'We never read your GPS or court coordinates.'),
              _Item(icon: Icons.contacts_outlined, title: 'No contacts access',
                body: 'Player names you enter are typed by you — we never read your address book.'),
              _Item(icon: Icons.ad_units_outlined, title: 'No ads, no third-party trackers',
                body: 'No analytics SDK sells your behaviour. Diagnostics are anonymous and opt-in.'),
              _Item(icon: Icons.sell_outlined, title: 'We don’t sell your data',
                body: 'Ever. Not to brands, not to clubs, not to marketers.'),
            ]),

            const SizedBox(height: 18),
            const _Section('YOUR CONTROLS'),
            const _Group(children: [
              _Item(icon: Icons.download_outlined, title: 'Export your data',
                body: 'Download a JSON of every match you’ve ever scored. Tap below.'),
              _Item(icon: Icons.delete_forever_outlined, title: 'Delete account',
                body: 'Permanently erase your account, history, and any synced settings within 30 days.'),
              _Item(icon: Icons.shield_moon_outlined, title: 'Diagnostics',
                body: 'Anonymous crash & performance reports. Off by default — turn on if you want to help us debug.'),
            ]),

            const SizedBox(height: 22),
            SecondaryButton(label: 'Export my data (JSON)', icon: Icons.file_download_outlined,
              onPressed: () => _toast(context, 'Export started — we’ll email you the link.')),
            const SizedBox(height: 12),
            SecondaryButton(label: 'Delete my account', icon: Icons.delete_forever_outlined,
              onPressed: () => _toast(context, 'Open account deletion flow…')),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Reset local match history',
              icon: Icons.restore_rounded,
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.surfaceAlt,
                    title: const Text('Reset history?', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
                    content: const Text('This will delete all your local match history and reload seed matches. Are you sure?', style: TextStyle(color: AppColors.muted)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel', style: TextStyle(color: AppColors.text))),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reset', style: TextStyle(color: AppColors.danger))),
                    ],
                  ),
                );
                if (confirm == true) {
                  await MatchHistoryService.clearHistory();
                  if (context.mounted) {
                    _toast(context, 'Match history has been reset.');
                  }
                }
              },
            ),
            const SizedBox(height: 18),

            Center(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Last updated · 04 May 2026\nFull policy at summa.app/privacy',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Anton', color: AppColors.gold.withValues(alpha: 0.4), fontSize: 11, fontStyle: FontStyle.italic, height: 1.5),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    backgroundColor: AppColors.surface,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    content: Text(text, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600)),
  ));
}

class _Hero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [AppColors.gold.withValues(alpha: 0.18), AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.shield_outlined, color: AppColors.gold, size: 24)),
        const SizedBox(width: 14),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('YOUR DATA, YOUR MATCH',
            style: TextStyle(fontFamily: 'Anton', color: AppColors.gold, fontSize: 16, fontStyle: FontStyle.italic, letterSpacing: 1)),
          SizedBox(height: 4),
          Text('SUMMA stores only what\'s needed to score and sync. No ads, no sales, no surprises.',
            style: TextStyle(fontFamily: 'Anton', color: AppColors.muted, fontSize: 12, fontStyle: FontStyle.italic, height: 1.4)),
        ])),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  final String text;
  const _Section(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 8),
    child: Text(text, style: const TextStyle(
      fontFamily: 'Anton', color: AppColors.gold, fontSize: 12, fontStyle: FontStyle.italic, letterSpacing: 2)),
  );
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});
  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      tiles.add(children[i]);
      if (i < children.length - 1) {
        tiles.add(Container(margin: const EdgeInsets.symmetric(horizontal: 14),
          height: 1, color: AppColors.stroke));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.stroke),
      ),
      child: Column(children: tiles),
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _Item({required this.icon, required this.title, required this.body});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.gold, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
            style: const TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.45)),
        ])),
      ]),
    );
  }
}
