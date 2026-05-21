import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.text), onPressed: () => context.pop()),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Create your\nplayer profile',
                style: TextStyle(color: AppColors.text, fontSize: 30, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.5)),
              const SizedBox(height: 8),
              const Text('Pick a handle. We’ll save your match history under it.',
                style: TextStyle(color: AppColors.muted, fontSize: 13)),
              const SizedBox(height: 28),
              const FieldLabel('Display name'),
              const DarkField(hint: 'e.g. Wajdi'),
              const SizedBox(height: 14),
              const FieldLabel('Email'),
              const DarkField(hint: 'you@padelclub.com', keyboard: TextInputType.emailAddress),
              const SizedBox(height: 14),
              const FieldLabel('Password'),
              const DarkField(hint: 'min. 8 characters', obscure: true),
              const SizedBox(height: 22),
              PrimaryButton(label: 'Create account', onPressed: () => context.go('/setup')),
              const SizedBox(height: 32),
              Center(child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                const Text("Already have an account? ", style: TextStyle(color: AppColors.muted)),
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Text('Sign in', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                ),
              ])),
            ],
          ),
        ),
      ),
    );
  }
}
