import 'package:flutter/material.dart';

/// Design tokens from Stitch — Modern Pokédex Redesign.
abstract final class AppColors {
  static const primary = Color(0xFF4648D4);
  static const primaryContainer = Color(0xFF6063EE);
  static const onPrimary = Color(0xFFFFFFFF);
  static const background = Color(0xFFF8F9FF);
  static const onBackground = Color(0xFF0B1C30);
  static const onSurface = Color(0xFF0B1C30);
  static const onSurfaceVariant = Color(0xFF464554);
  static const surface = Color(0xFFF8F9FF);
  static const surfaceContainer = Color(0xFFE5EEFF);
  static const surfaceContainerHigh = Color(0xFFDCE9FF);
  static const surfaceContainerHighest = Color(0xFFD3E4FE);
  static const surfaceContainerLow = Color(0xFFEFF4FF);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFD3E4FE);
  static const outline = Color(0xFF767586);
  static const outlineVariant = Color(0xFFC7C4D7);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const secondary = Color(0xFF006C49);
  static const secondaryContainer = Color(0xFF6CF8BB);
  static const tertiary = Color(0xFF904900);

  static const cardGrass = Color(0xFFDEF3E7);
  static const cardFire = Color(0xFFFDE9E4);
  static const cardWater = Color(0xFFE0F1FF);
  static const cardElectric = Color(0xFFFFF9E1);

  static const chipGrass = Color(0xFF48D0B0);
  static const chipFire = Color(0xFFFB6C6C);
  static const chipWater = Color(0xFF76BDFE);
  static const chipElectric = Color(0xFFFFCE4B);
  static const chipFlying = Color(0xFFA890F0);
  static const chipPoison = Color(0xFFB47AEA);
  static const chipNormal = Color(0xFF9AA0B5);

  static const statBar = Color(0xFFFF5F6D);
  static const fireGradientStart = Color(0xFFFF7A45);
  static const fireGradientEnd = Color(0xFFFFB347);

  static List<BoxShadow> shadowL1 = [
    BoxShadow(
      color: primary.withValues(alpha: 0.05),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> shadowL2 = [
    BoxShadow(
      color: primary.withValues(alpha: 0.1),
      blurRadius: 30,
      offset: const Offset(0, 8),
    ),
  ];
}
