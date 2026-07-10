import 'package:flutter/painting.dart';

/// Apple Design System color palette.
///
/// Conforms to Apple HIG for dark-mode calculator UX:
///   - Pure black `#000000` background (OLED-friendly)
///   - `#FF9F0A` Apple Orange as the primary accent
///   - 8‑color graph palette matching Apple's system vibrancy
///
/// All values are sourced from Apple's Human Interface Guidelines
/// and the iOS Calculator app colour scheme.
class AppleColors {
  // ── Pure Black Background ──────────────────────────
  static const Color background       = Color(0xFF000000); // OLED pure black
  static const Color backgroundAlt    = Color(0xFF0D0D0D); // Near-black surface
  static const Color surface          = Color(0xFF1C1C1E); // Card/panel — Dark Gray
  static const Color surfaceElevated  = Color(0xFF2C2C2E); // Elevated card (modal)

  // ── Button Colors ───────────────────────────────────
  static const Color buttonGray       = Color(0xFF505054); // Number pad buttons
  static const Color buttonGrayAlt    = Color(0xFF3A3A3C); // Operator/func buttons
  static const Color buttonOrange     = Color(0xFFFF9F0A); // Apple Orange accent (=, graph)
  static const Color buttonOrangeDim  = Color(0xCCFF9F0A); // Pressed state with alpha

  // ── Accent ──────────────────────────────────────────
  static const Color accent           = Color(0xFFFF9F0A); // Apple Orange
  static const Color accentBlue       = Color(0xFF0A84FF); // Apple Blue (links)
  static const Color accentGreen      = Color(0xFF30D158); // Apple Green (success)
  static const Color accentRed        = Color(0xFFFF453A); // Apple Red (delete/error)
  static const Color accentYellow     = Color(0xFFFFD60A); // Apple Yellow (warning)

  // ── Text ────────────────────────────────────────────
  static const Color textPrimary      = Color(0xFFFFFFFF); // White — full opacity
  static const Color textSecondary    = Color(0xFFA2A2A6); // Soft Gray — secondary
  static const Color textTertiary     = Color(0xFF636366); // Tertiary — muted
  static const Color textResult       = Color(0xFFFFFFFF); // Result display — white

  // ── Frosted Glass ───────────────────────────────────
  static const Color glassBackground  = Color(0x99FFFFFF); // 60% white → frosted
  static const Color glassBorder      = Color(0x33FFFFFF); // 20% white → subtle rim
  static const Color glassDivider     = Color(0x1AFFFFFF); // 10% white → hairline

  // ── Graph Palette (Apple-inspired) ───────────────────
  static const List<Color> graphPalette = [
    Color(0xFFFF9F0A), // Apple Orange
    Color(0xFF0A84FF), // Apple Blue
    Color(0xFF30D158), // Apple Green
    Color(0xFFFF453A), // Apple Red
    Color(0xFFBF5AF2), // Apple Purple
    Color(0xFFFFD60A), // Apple Yellow
    Color(0xFF64D2FF), // Apple Cyan
    Color(0xFFFF8DA1), // Apple Pink
  ];
}
