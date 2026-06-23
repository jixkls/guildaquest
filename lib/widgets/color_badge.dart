import 'package:flutter/material.dart';

/// Selo colorido usado para status, risco e dificuldade:
/// texto sobre fundo translúcido com borda na mesma cor.
class ColorBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool small;

  const ColorBadge({
    super.key,
    required this.label,
    required this.color,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: small ? 11 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
