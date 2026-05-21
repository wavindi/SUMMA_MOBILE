import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.gold), onPressed: () => context.pop()),
        title: const Text('HELP & SUPPORT', style: TextStyle(fontFamily: 'Anton', fontSize: 18, fontStyle: FontStyle.italic, color: AppColors.gold, letterSpacing: 2)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            FadeSlideIn(child: _Hero()),
            const SizedBox(height: 18),

            const _Section('GET HELP FAST'),
            _Group(children: [
              _ContactTile(
                icon: Icons.mail_outline, title: 'Email support',
                subtitle: 'support@scorini.app · replies within 24h',
                onTap: () => _toast(context, 'Opening email…'),
              ),
              _ContactTile(
                icon: Icons.chat_bubble_outline, title: 'Live chat',
                subtitle: 'Mon–Fri · 09:00 – 18:00 CET',
                onTap: () => _toast(context, 'Live chat coming soon.'),
              ),
              _ContactTile(
                icon: Icons.bug_report_outlined, title: 'Report a bug',
                subtitle: 'Send logs + screenshot to our team',
                onTap: () => _toast(context, 'Bug report flow opened.'),
              ),
              _ContactTile(
                icon: Icons.lightbulb_outline, title: 'Suggest a feature',
                subtitle: 'Tell us what to build next',
                onTap: () => _toast(context, 'Suggestion form opened.'),
              ),
            ]),

            const SizedBox(height: 18),
            const _Section('FREQUENTLY ASKED'),
            _Group(children: const [
              _Faq(q: 'How do I pair my ESP32 remote?',
                a: 'Go to Match setup → tap “Pair remote” top-right. Make sure the remote is in pairing mode (LED blinking blue). Tap the device when it appears.'),
              _Faq(q: 'What’s the difference between Golden point and Advantage?',
                a: 'Golden point (padel default): at 40-40 the next point wins the game — sudden death. Advantage (tennis default): the leader must win two consecutive points to take the game.'),
              _Faq(q: 'Why do my scores reset when I close the app?',
                a: 'Live matches stay in memory only. Once the match ends, the final result is saved to your history. We’re working on auto-resume — coming soon.'),
              _Faq(q: 'Can I rename teams mid-match?',
                a: 'Yes — tap the team name (or the pencil icon next to it) on the scoreboard to rename it instantly. The new name shows on the billboard too.'),
              _Faq(q: 'Does the billboard work on my phone screen?',
                a: 'Yes. Tapping “Billboard” locks the screen to landscape. Mount your phone on the court fence — you can also tap each side to score from there.'),
              _Faq(q: 'How do I undo a point I added by accident?',
                a: 'Tap the “Undo” button in the action bar at the bottom of the scoreboard, or long-press a team panel.'),
            ]),

            const SizedBox(height: 18),
            const _Section('LEARN'),
            _Group(children: [
              _LinkTile(icon: Icons.menu_book_outlined, title: 'Padel rules cheat sheet',
                onTap: () => _toast(context, 'Opening padel guide…')),
              _LinkTile(icon: Icons.menu_book_outlined, title: 'Tennis scoring 101',
                onTap: () => _toast(context, 'Opening tennis guide…')),
              _LinkTile(icon: Icons.video_library_outlined, title: 'Video tutorials',
                onTap: () => _toast(context, 'Opening tutorials…')),
              _LinkTile(icon: Icons.public, title: 'Visit scorini.app',
                onTap: () => _toast(context, 'Opening site…')),
            ]),

            const SizedBox(height: 18),
            Center(child: Text(
              'SUMMA · v1.0.0\n© 2026 SUMMA. Made for the court.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Anton', color: AppColors.gold.withValues(alpha: 0.4), fontSize: 11, fontStyle: FontStyle.italic, height: 1.5),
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
          child: const Icon(Icons.support_agent, color: AppColors.gold, size: 24)),
        const SizedBox(width: 14),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('WE\'RE HERE TO HELP',
            style: TextStyle(fontFamily: 'Anton', color: AppColors.gold, fontSize: 16, fontStyle: FontStyle.italic, letterSpacing: 1)),
          SizedBox(height: 4),
          Text('Stuck on a feature, found a bug, or want a new mode? Reach out — humans answer.',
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

class _ContactTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  const _ContactTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: AppColors.gold, size: 18)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                style: const TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(subtitle,
                style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            ])),
            const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
          ]),
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final IconData icon; final String title; final VoidCallback onTap;
  const _LinkTile({required this.icon, required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: AppColors.gold, size: 18)),
            const SizedBox(width: 12),
            Expanded(child: Text(title,
              style: const TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w700))),
            const Icon(Icons.open_in_new, color: AppColors.muted, size: 16),
          ]),
        ),
      ),
    );
  }
}

class _Faq extends StatefulWidget {
  final String q; final String a;
  const _Faq({required this.q, required this.a});
  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  bool open = false;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => open = !open),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(widget.q,
                style: const TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w700))),
              AnimatedRotation(
                duration: const Duration(milliseconds: 200),
                turns: open ? 0.5 : 0,
                child: const Icon(Icons.expand_more, color: AppColors.muted, size: 22),
              ),
            ]),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 220),
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(widget.a,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)),
              ),
              crossFadeState: open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            ),
          ]),
        ),
      ),
    );
  }
}
