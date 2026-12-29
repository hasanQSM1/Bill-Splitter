import 'package:flutter/material.dart';
import 'app_theme.dart';

class GlassStyles {
  static const double cardRadius = 24.0;
  static const double inputRadius = 16.0;
  static const double pillRadius = 999.0;

  static BoxDecoration bentoGlassDecoration({bool isHighlighted = false}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(cardRadius),
      color: isHighlighted
          ? AppTheme.deepOrange.withValues(alpha: 0.16)
          : AppTheme.slateSurface.withValues(alpha: 0.72),
      border: Border.all(
        color: isHighlighted
            ? AppTheme.deepOrange.withValues(alpha: 0.55)
            : AppTheme.slateBorder,
        width: 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.18),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }
}