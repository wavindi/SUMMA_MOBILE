import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/anim.dart';
import '../widgets/primary_button.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget step(int i, Widget child) =>
      FadeSlideIn(delay: Duration(milliseconds: 80 * i), child: child);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(children: [
        Positioned(top: -120, right: -80, child: IgnorePointer(child: Container(
          width: 320, height: 320,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [
            AppColors.accent.withValues(alpha: 0.20), Colors.transparent,
          ])),
        ))),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                step(0, const Align(alignment: Alignment.centerLeft, child: WordmarkLogo(size: 26))),
                const SizedBox(height: 36),
                step(1, const Text('Sign in to keep\nyour matches',
                  style: TextStyle(color: AppColors.text, fontSize: 30, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.5))),
                const SizedBox(height: 8),
                step(2, const Text('Your scoreboards, history & remote settings stay synced.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13))),
                const SizedBox(height: 28),
                step(3, const FieldLabel('Email')),
                step(3, const DarkField(hint: 'you@padelclub.com', keyboard: TextInputType.emailAddress)),
                const SizedBox(height: 14),
                step(4, const FieldLabel('Password')),
                step(4, const DarkField(hint: '••••••••••', obscure: true)),
                step(5, Align(alignment: Alignment.centerRight, child: TextButton(
                  onPressed: () {},
                  child: const Text('Forgot?', style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600))))),
                const SizedBox(height: 8),
                step(6, PrimaryButton(label: 'Sign in', onPressed: () => context.go('/setup'))),
                const SizedBox(height: 16),
                step(7, Row(children: const [
                  Expanded(child: Divider(color: AppColors.stroke)),
                  Padding(padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or', style: TextStyle(color: AppColors.muted))),
                  Expanded(child: Divider(color: AppColors.stroke)),
                ])),
                const SizedBox(height: 16),
                step(8, SecondaryButton(label: 'Continue with Apple', icon: Icons.apple, onPressed: () => context.go('/setup'))),
                const SizedBox(height: 12),
                step(9, SecondaryButton(label: 'Continue with Google', icon: Icons.g_mobiledata, onPressed: () => context.go('/setup'))),
                const SizedBox(height: 28),
                step(10, Center(child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                  const Text("New here? ", style: TextStyle(color: AppColors.muted)),
                  GestureDetector(
                    onTap: () => context.push('/signup'),
                    child: const Text('Sign up', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                  ),
                ]))),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
