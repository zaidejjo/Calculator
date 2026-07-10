import 'package:flutter/painting.dart';

import 'apple_colors.dart';

/// SF Pro typography scale for the Apple Design System.
///
/// ## Font Families
///   - **SF Pro Display**: Large result display, hero titles
///   - **SF Pro Text**: Button labels, body text, axis labels
///   - **SF Mono**: Monospace expression input
///
/// Every style accepts a [scale] factor for responsive sizing
/// (e.g. `1.0` for iPhone baseline, `1.2` for iPad).
class AppleTextStyles {
  // ── Font family constants ───────────────────────────
  static const String sfProDisplay  = 'SF Pro Display';
  static const String sfProText     = 'SF Pro Text';
  static const String sfMono        = 'SF Mono'; // For expressions

  // ── Expression Input (SF Mono, monospace) ────────────
  static TextStyle expressionInput({double scale = 1.0}) => TextStyle(
        fontFamily: sfMono,
        fontSize: 20 * scale,
        fontWeight: FontWeight.w400,
        color: AppleColors.textPrimary,
        height: 1.4,
        letterSpacing: 0.5,
      );

  // ── Result Display (SF Pro Display, bold) ────────────
  static TextStyle resultDisplay({double scale = 1.0}) => TextStyle(
        fontFamily: sfProDisplay,
        fontSize: 32 * scale,
        fontWeight: FontWeight.w700,
        color: AppleColors.textResult,
        height: 1.1,
        letterSpacing: -0.5, // Tight tracking for large display
      );

  // ── Small Result (secondary result lines) ────────────
  static TextStyle resultSmall({double scale = 1.0}) => TextStyle(
        fontFamily: sfProDisplay,
        fontSize: 24 * scale,
        fontWeight: FontWeight.w600,
        color: AppleColors.textSecondary,
        height: 1.2,
        letterSpacing: -0.3,
      );

  // ── Button Labels ────────────────────────────────────
  static TextStyle buttonDigit({double scale = 1.0}) => TextStyle(
        fontFamily: sfProText,
        fontSize: 24 * scale,
        fontWeight: FontWeight.w400,
        color: AppleColors.textPrimary,
      );

  static TextStyle buttonOperator({double scale = 1.0}) => TextStyle(
        fontFamily: sfProText,
        fontSize: 22 * scale,
        fontWeight: FontWeight.w500,
        color: AppleColors.accent,
      );

  static TextStyle buttonEquals({double scale = 1.0}) => TextStyle(
        fontFamily: sfProText,
        fontSize: 26 * scale,
        fontWeight: FontWeight.w600,
        color: AppleColors.textPrimary,
      );

  static TextStyle buttonSmall({double scale = 1.0}) => TextStyle(
        fontFamily: sfProText,
        fontSize: 14 * scale,
        fontWeight: FontWeight.w500,
        color: AppleColors.textTertiary,
      );

  // ── Headings ─────────────────────────────────────────
  static TextStyle heading({double scale = 1.0}) => TextStyle(
        fontFamily: sfProDisplay,
        fontSize: 17 * scale,
        fontWeight: FontWeight.w600,
        color: AppleColors.textPrimary,
        letterSpacing: 0.2,
      );

  static TextStyle headingLarge({double scale = 1.0}) => TextStyle(
        fontFamily: sfProDisplay,
        fontSize: 22 * scale,
        fontWeight: FontWeight.w700,
        color: AppleColors.textPrimary,
        letterSpacing: 0.0,
      );

  // ── Graph Axis Labels ────────────────────────────────
  static TextStyle axisLabel({double scale = 1.0}) => TextStyle(
        fontFamily: sfProText,
        fontSize: 11 * scale,
        fontWeight: FontWeight.w400,
        color: AppleColors.textSecondary,
      );

  // ── Body & Caption ───────────────────────────────────
  static TextStyle body({double scale = 1.0}) => TextStyle(
        fontFamily: sfProText,
        fontSize: 15 * scale,
        fontWeight: FontWeight.w400,
        color: AppleColors.textPrimary,
        height: 1.4,
      );

  static TextStyle caption({double scale = 1.0}) => TextStyle(
        fontFamily: sfProText,
        fontSize: 12 * scale,
        fontWeight: FontWeight.w400,
        color: AppleColors.textTertiary,
        height: 1.2,
      );

  // ── History Panel ────────────────────────────────────
  static TextStyle historyExpression({double scale = 1.0}) => TextStyle(
        fontFamily: sfMono,
        fontSize: 14 * scale,
        fontWeight: FontWeight.w400,
        color: AppleColors.textSecondary,
        height: 1.3,
      );

  static TextStyle historyResult({double scale = 1.0}) => TextStyle(
        fontFamily: sfProText,
        fontSize: 16 * scale,
        fontWeight: FontWeight.w500,
        color: AppleColors.textPrimary,
        height: 1.2,
      );
}
