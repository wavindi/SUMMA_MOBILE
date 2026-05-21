import 'package:flutter/material.dart';

class BigScoreDigit extends StatelessWidget {
  final String text;
  final Color color;
  final double size;
  const BigScoreDigit({super.key, required this.text, required this.color, this.size = 240});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w900,
        height: 0.9,
        letterSpacing: -6,
      ),
    );
  }
}
