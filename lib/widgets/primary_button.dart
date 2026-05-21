import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  final Color? fg;
  const PrimaryButton({super.key, required this.label, this.onPressed, this.icon, this.color, this.fg});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed != null
              ? const LinearGradient(colors: [AppColors.gold, AppColors.goldDark])
              : null,
          color: onPressed == null ? AppColors.surface : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: fg ?? Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(
              fontFamily: 'Anton',
              fontSize: 16,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w400,
              letterSpacing: 1.5,
            ),
          ),
          onPressed: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
              Text(label.toUpperCase()),
            ],
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  const SecondaryButton({super.key, required this.label, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          side: const BorderSide(color: AppColors.gold, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(
            fontFamily: 'Anton',
            fontSize: 15,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w400,
            letterSpacing: 1.5,
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 20, color: AppColors.gold), const SizedBox(width: 10)],
            Text(label.toUpperCase()),
          ],
        ),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(text.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Anton',
        color: AppColors.gold,
        fontSize: 12,
        fontStyle: FontStyle.italic,
        letterSpacing: 2.0,
        fontWeight: FontWeight.w400,
      )),
  );
}

class DarkField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboard;
  const DarkField({super.key, this.controller, required this.hint, this.obscure = false, this.keyboard});
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    obscureText: obscure,
    keyboardType: keyboard,
    style: const TextStyle(
      fontFamily: 'Anton',
      color: AppColors.text,
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w400,
      fontSize: 15,
    ),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.muted, fontFamily: 'Anton', fontStyle: FontStyle.italic),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.stroke)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.gold, width: 1.5)),
    ),
  );
}

class WordmarkLogo extends StatelessWidget {
  final double size;
  const WordmarkLogo({super.key, this.size = 28});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo image or fallback
        Container(
          width: size * 1.6,
          height: size * 1.6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.3), width: 2),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/logo.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Center(
                child: Text('S',
                  style: TextStyle(
                    fontFamily: 'Anton',
                    color: AppColors.gold,
                    fontSize: size * 0.7,
                    fontStyle: FontStyle.italic,
                  )),
              ),
            ),
          ),
        ),
        SizedBox(width: size * 0.4),
        Text('SUMMA',
          style: TextStyle(
            fontFamily: 'Anton',
            color: AppColors.text,
            fontSize: size * 0.7,
            fontStyle: FontStyle.italic,
            letterSpacing: 2,
          )),
      ],
    );
  }
}
