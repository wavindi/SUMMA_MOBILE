import 'package:flutter/material.dart';

class StatePill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const StatePill({super.key, required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.6,
          fontSize: 14,
        ),
      ),
    );
  }
}
