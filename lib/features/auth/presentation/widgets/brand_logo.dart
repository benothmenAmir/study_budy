import 'package:flutter/material.dart';

/// StudyBuddy logo from the Stitch design (rounded tile with soft glow).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          'assets/images/studybuddy_logo.jpg',
          fit: BoxFit.cover,
          semanticLabel: 'StudyBuddy AI logo',
          errorBuilder: (_, _, _) =>
              Icon(Icons.menu_book_rounded, color: theme.colorScheme.primary),
        ),
      ),
    );
  }
}
