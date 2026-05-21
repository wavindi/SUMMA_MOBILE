import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';
import '../widgets/primary_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final name = TextEditingController(text: 'Wajdi');
  final email = TextEditingController(text: 'wajdi@navero.me');
  final handle = TextEditingController(text: 'wajdi');
  final phone = TextEditingController(text: '+216 ••• •••');
  final currentPwd = TextEditingController();
  final newPwd = TextEditingController();
  final confirmPwd = TextEditingController();

  int avatarColor = 3;
  bool showPasswordSection = false;

  @override
  void dispose() {
    name.dispose(); email.dispose(); handle.dispose(); phone.dispose();
    currentPwd.dispose(); newPwd.dispose(); confirmPwd.dispose();
    super.dispose();
  }

  void _save() {
    final problems = <String>[];
    if (name.text.trim().isEmpty) problems.add('Display name can’t be empty');
    if (!email.text.contains('@')) problems.add('Email looks invalid');
    if (showPasswordSection) {
      if (newPwd.text.length < 8) problems.add('New password must be at least 8 characters');
      if (newPwd.text != confirmPwd.text) problems.add('Passwords don’t match');
      if (currentPwd.text.isEmpty) problems.add('Enter your current password');
    }

    if (problems.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(problems.first, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
      ));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: AppColors.ok,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      content: const Text('Profile saved', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
    ));
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.badgeColors[avatarColor];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        title: const Text('Edit profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(onPressed: _save,
            child: const Text('Save', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800))),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Avatar preview
            FadeSlideIn(child: Center(child: Stack(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: color, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 28, spreadRadius: 2)],
                ),
                alignment: Alignment.center,
                child: Text(
                  name.text.isNotEmpty ? name.text.trim().substring(0, 1).toUpperCase() : '?',
                  style: const TextStyle(color: AppColors.text, fontSize: 40, fontWeight: FontWeight.w900)),
              ),
              Positioned(bottom: 0, right: 0, child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accent, shape: BoxShape.circle,
                  border: Border.all(color: AppColors.bg, width: 3)),
                child: const Icon(Icons.camera_alt, color: AppColors.text, size: 14),
              )),
            ]))),
            const SizedBox(height: 18),

            // Avatar color picker
            const FieldLabel('Avatar color'),
            Wrap(spacing: 12, runSpacing: 12, children: [
              for (var i = 0; i < AppColors.badgeColors.length; i++)
                TapScale(
                  onTap: () => setState(() => avatarColor = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    width: i == avatarColor ? 44 : 38, height: i == avatarColor ? 44 : 38,
                    decoration: BoxDecoration(
                      color: AppColors.badgeColors[i], shape: BoxShape.circle,
                      border: Border.all(color: i == avatarColor ? AppColors.text : Colors.transparent, width: 3),
                      boxShadow: i == avatarColor
                        ? [BoxShadow(color: AppColors.badgeColors[i].withValues(alpha: 0.6), blurRadius: 14)]
                        : null,
                    ),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: i == avatarColor ? 1 : 0,
                      child: const Icon(Icons.check, color: AppColors.text, size: 18),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 22),

            const _SectionLabel('PROFILE'),
            const SizedBox(height: 8),
            const FieldLabel('Display name'),
            DarkField(controller: name, hint: 'Your name'),
            const SizedBox(height: 14),
            const FieldLabel('Username'),
            Stack(children: [
              DarkField(controller: handle, hint: 'username'),
              const Positioned(left: 16, top: 0, bottom: 0,
                child: Center(child: Text('@', style: TextStyle(color: AppColors.muted, fontSize: 16, fontWeight: FontWeight.w800)))),
            ]),
            const SizedBox(height: 14),
            const FieldLabel('Email'),
            DarkField(controller: email, hint: 'you@padelclub.com', keyboard: TextInputType.emailAddress),
            const SizedBox(height: 14),
            const FieldLabel('Phone (optional)'),
            DarkField(controller: phone, hint: '+216 ••• •••', keyboard: TextInputType.phone),

            const SizedBox(height: 24),
            const _SectionLabel('SECURITY'),
            const SizedBox(height: 8),
            _PwdToggleTile(
              expanded: showPasswordSection,
              onTap: () => setState(() => showPasswordSection = !showPasswordSection),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 240),
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const FieldLabel('Current password'),
                  DarkField(controller: currentPwd, hint: '••••••••', obscure: true),
                  const SizedBox(height: 12),
                  const FieldLabel('New password'),
                  DarkField(controller: newPwd, hint: 'min. 8 characters', obscure: true),
                  const SizedBox(height: 12),
                  const FieldLabel('Confirm new password'),
                  DarkField(controller: confirmPwd, hint: 'repeat new password', obscure: true),
                ]),
              ),
              crossFadeState: showPasswordSection ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            ),

            const SizedBox(height: 28),
            PrimaryButton(label: 'Save changes', icon: Icons.check, onPressed: _save),
            const SizedBox(height: 12),
            SecondaryButton(label: 'Cancel', icon: Icons.close, onPressed: () => context.pop()),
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
    padding: const EdgeInsets.only(left: 4),
    child: Text(text, style: const TextStyle(
      color: AppColors.muted, fontSize: 11, letterSpacing: 1.6, fontWeight: FontWeight.w800)),
  );
}

class _PwdToggleTile extends StatelessWidget {
  final bool expanded; final VoidCallback onTap;
  const _PwdToggleTile({required this.expanded, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.stroke),
          ),
          child: Row(children: [
            Container(width: 36, height: 36, decoration: BoxDecoration(
              color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.lock_outline, color: AppColors.text, size: 18)),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Change password',
                style: TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w700)),
              SizedBox(height: 2),
              Text('You’ll be signed out of other devices',
                style: TextStyle(color: AppColors.muted, fontSize: 11)),
            ])),
            AnimatedRotation(
              duration: const Duration(milliseconds: 200),
              turns: expanded ? 0.5 : 0,
              child: const Icon(Icons.expand_more, color: AppColors.muted, size: 22),
            ),
          ]),
        ),
      ),
    );
  }
}

