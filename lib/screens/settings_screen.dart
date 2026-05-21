import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool soundFx = true;
  bool autoBillboard = false;
  String language = 'en';
  String tieBreak = 'standard';

  String _langLabel(String code) => switch (code) {
    'en' => 'English',
    'fr' => 'Français',
    'ar' => 'العربية',
    _ => code,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.gold), onPressed: () => context.pop()),
        title: const Text('SETTINGS', style: TextStyle(
          fontFamily: 'Anton', fontSize: 18, fontStyle: FontStyle.italic, color: AppColors.gold, letterSpacing: 2)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const _SectionLabel('GAMEPLAY'),
            _Group(children: [
              _SwitchTile(
                icon: Icons.bolt, title: 'SOUND EFFECTS',
                subtitle: 'Score chimes & game-over fanfare',
                value: soundFx, onChanged: (v) => setState(() => soundFx = v),
              ),
              _ChooserTile(
                icon: Icons.casino, title: 'TIEBREAK RULES',
                value: tieBreak == 'standard' ? 'Standard 7-pt' : 'Super 10-pt',
                options: const ['standard', 'super'],
                labels: const ['Standard 7-pt', 'Super 10-pt'],
                onSelect: (v) => setState(() => tieBreak = v),
              ),
            ]),

            const SizedBox(height: 18),
            const _SectionLabel('BILLBOARD'),
            _Group(children: [
              _SwitchTile(
                icon: Icons.cast_connected, title: 'AUTO-LAUNCH BILLBOARD',
                subtitle: 'Open landscape view when match starts',
                value: autoBillboard, onChanged: (v) => setState(() => autoBillboard = v),
              ),
              _NavTile(icon: Icons.settings_remote, title: 'PAIR ESP32 REMOTE',
                onTap: () => context.push('/pair')),
              _NavTile(icon: Icons.history, title: 'MATCH HISTORY',
                onTap: () => context.push('/history')),
            ]),

            const SizedBox(height: 18),
            const _SectionLabel('PREFERENCES'),
            _Group(children: [
              _ChooserTile(
                icon: Icons.translate, title: 'LANGUAGE',
                value: _langLabel(language),
                options: const ['en', 'fr', 'ar'],
                labels: const ['English', 'Français', 'العربية'],
                onSelect: (v) => setState(() => language = v),
              ),
            ]),

            const SizedBox(height: 18),
            const _SectionLabel('ABOUT'),
            _Group(children: [
              _NavTile(icon: Icons.shield_outlined, title: 'PRIVACY & DATA',
                onTap: () => context.push('/privacy')),
              _NavTile(icon: Icons.help_outline, title: 'HELP & SUPPORT',
                onTap: () => context.push('/help')),
              _NavTile(icon: Icons.info_outline, title: 'ABOUT SUMMA', trailing: 'v1.0.0', onTap: () {}),
            ]),

            const SizedBox(height: 24),
            Center(child: Text('SUMMA · Made for the court · 2026',
              style: TextStyle(fontFamily: 'Anton', color: AppColors.gold.withValues(alpha: 0.4),
                fontSize: 11, fontStyle: FontStyle.italic, letterSpacing: 1))),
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
          height: 1, color: AppColors.gold.withValues(alpha: 0.15)));
      }
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(children: tiles),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon; final String title; final String? subtitle;
  final bool value; final ValueChanged<bool> onChanged;
  const _SwitchTile({required this.icon, required this.title, this.subtitle,
    required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      activeThumbColor: AppColors.gold,
      activeTrackColor: AppColors.gold.withValues(alpha: 0.3),
      value: value, onChanged: onChanged,
      secondary: Container(width: 36, height: 36,
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: AppColors.gold, size: 18)),
      title: Text(title, style: const TextStyle(
        fontFamily: 'Anton', color: AppColors.text, fontSize: 13, fontStyle: FontStyle.italic, letterSpacing: 1)),
      subtitle: subtitle == null ? null : Text(subtitle!,
        style: const TextStyle(fontFamily: 'Anton', color: AppColors.muted, fontSize: 10, fontStyle: FontStyle.italic)),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon; final String title; final String? trailing; final VoidCallback onTap;
  const _NavTile({required this.icon, required this.title, this.trailing, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(children: [
            Container(width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: AppColors.gold, size: 18)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: const TextStyle(
              fontFamily: 'Anton', color: AppColors.text, fontSize: 13, fontStyle: FontStyle.italic, letterSpacing: 1))),
            if (trailing != null) Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(trailing!, style: const TextStyle(
                fontFamily: 'Anton', color: AppColors.muted, fontSize: 11, fontStyle: FontStyle.italic)),
            ),
            const Icon(Icons.chevron_right, color: AppColors.gold, size: 20),
          ]),
        ),
      ),
    );
  }
}

class _ChooserTile extends StatelessWidget {
  final IconData icon; final String title; final String value;
  final List<String> options; final List<String> labels;
  final ValueChanged<String> onSelect;
  const _ChooserTile({required this.icon, required this.title, required this.value,
    required this.options, required this.labels, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return _NavTile(icon: icon, title: title, trailing: value, onTap: () async {
      final picked = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(999))),
          const SizedBox(height: 12),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(alignment: Alignment.centerLeft, child: Text(title,
              style: const TextStyle(fontFamily: 'Anton', color: AppColors.gold, fontSize: 18, fontStyle: FontStyle.italic, letterSpacing: 2)))),
          const SizedBox(height: 8),
          for (var i = 0; i < options.length; i++) ListTile(
            title: Text(labels[i], style: const TextStyle(
              fontFamily: 'Anton', color: AppColors.text, fontStyle: FontStyle.italic)),
            trailing: options[i] == value ? const Icon(Icons.check, color: AppColors.gold) : null,
            onTap: () => Navigator.of(ctx).pop(options[i]),
          ),
          const SizedBox(height: 8),
        ])),
      );
      if (picked != null) onSelect(picked);
    });
  }
}
