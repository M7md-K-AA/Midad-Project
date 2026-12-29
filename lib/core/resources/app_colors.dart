import 'package:flutter/material.dart';

/// Midad Library Material 3 Color Tokens
/// Strictly derived from the Manuscript & Parchment (Light) and
/// Warm Espresso Charcoal (Dark) Design System.
class AppColors {
  AppColors._();

  // ========================
  // LIGHT MODE (Manuscript & Parchment)
  // ========================
  static const Color lightPrimary = Color(0xFF8E281F); // Muted Crimson / Terracotta
  static const Color lightOnPrimary = Color(0xFFF8EFE2);
  static const Color lightPrimaryContainer = Color(0xFFF2D9D5);
  static const Color lightOnPrimaryContainer = Color(0xFF4A120D);

  static const Color lightSecondary = Color(0xFFA47F40); // Antique Brass
  static const Color lightOnSecondary = Color(0xFF151311);
  static const Color lightSecondaryContainer = Color(0xFFEFE3CD);
  static const Color lightOnSecondaryContainer = Color(0xFF423115);

  static const Color lightBackground = Color(0xFFF8EFE2); // Antique Parchment
  static const Color lightSurface = Color(0xFFF8EFE2);
  static const Color lightSurfaceContainerLow = Color(0xFFEADFCE); // Aged Paper
  static const Color lightSurfaceContainer = Color(0xFFEADFCE);
  static const Color lightSurfaceContainerHigh = Color(0xFFE2D4C0);
  static const Color lightSurfaceContainerHighest = Color(0xFFD9C9B2);

  static const Color lightOnSurface = Color(0xFF221E1A); // Ink Charcoal
  static const Color lightOnSurfaceVariant = Color(0xFF6B5E52); // Muted Sepia
  static const Color lightOutline = Color(0xFF6B5E52);
  static const Color lightOutlineVariant = Color(0xFFD4C3A8);

  static const Color lightSuccess = Color(0xFF2E6F4E);
  static const Color lightWarning = Color(0xFF8C5E14);
  static const Color lightError = Color(0xFFA83228);
  static const Color lightErrorContainer = Color(0xFFF7D9D6);

  // ========================
  // DARK MODE (Warm Espresso Charcoal — NO Pure Black, NO Cold Gray)
  // ========================
  static const Color darkPrimary = Color(0xFFC5A059); // Warm Antique Brass
  static const Color darkOnPrimary = Color(0xFF151311);
  static const Color darkPrimaryContainer = Color(0xFF3B2F1B);
  static const Color darkOnPrimaryContainer = Color(0xFFF0DEC0);

  static const Color darkSecondary = Color(0xFFCC745F); // Muted Terracotta (NO pink)
  static const Color darkOnSecondary = Color(0xFF151311);
  static const Color darkSecondaryContainer = Color(0xFF38211D);
  static const Color darkOnSecondaryContainer = Color(0xFFEED2CD);

  // Tonal Surface Stepping: Level 0 -> Level 1 -> Level 2
  static const Color darkBackground = Color(0xFF151311); // Level 0
  static const Color darkSurface = Color(0xFF151311);
  static const Color darkSurfaceContainerLow = Color(0xFF1F1C18); // Level 1 (Cards/Nav)
  static const Color darkSurfaceContainer = Color(0xFF1F1C18);
  static const Color darkSurfaceContainerHigh = Color(0xFF2A2520); // Level 2 (Inputs/Modals)
  static const Color darkSurfaceContainerHighest = Color(0xFF2A2520);

  static const Color darkOnSurface = Color(0xFFEAE4DC); // Warm Off-White (NO pure white)
  static const Color darkOnSurfaceVariant = Color(0xFF9E9589); // Warm Taupe Gray
  static const Color darkOutline = Color(0xFF857C71);
  static const Color darkOutlineVariant = Color(0xFF38312A); // 1px Warm Bronze Hairline

  static const Color darkSuccess = Color(0xFF72B08E);
  static const Color darkWarning = Color(0xFFD4A857);
  static const Color darkError = Color(0xFFD46A5E);
  static const Color darkErrorContainer = Color(0xFF421F1B);
}
