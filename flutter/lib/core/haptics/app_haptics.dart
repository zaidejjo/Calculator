import 'package:flutter/services.dart';

/// Unified haptic feedback interface for the Apple Design System.
///
/// Maps to `UIFeedbackGenerator` on iOS and `VibrationEffect` on Android.
///
/// ## Usage
/// ```dart
/// AppHaptics.lightTap();   // Squircle button press
/// AppHaptics.mediumTap();  // Equals / action button
/// AppHaptics.selection();  // Selection change, toggle
/// AppHaptics.warning();    // Error state, invalid input
/// ```
class AppHaptics {
  AppHaptics._(); // utility class — no instances

  /// Light impact — used for digit/operator button presses.
  ///
  /// Maps to `UIImpactFeedbackGenerator(style: .light)` on iOS.
  static void lightTap() {
    HapticFeedback.lightImpact();
  }

  /// Medium impact — used for primary actions (Evaluate, Equals, Graph).
  ///
  /// Maps to `UIImpactFeedbackGenerator(style: .medium)` on iOS.
  static void mediumTap() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy impact — used for destructive actions (Clear All, Delete).
  ///
  /// Maps to `UIImpactFeedbackGenerator(style: .heavy)` on iOS.
  static void heavyTap() {
    HapticFeedback.heavyImpact();
  }

  /// Selection feedback — used for toggle switches, radio buttons,
  /// angle mode changes (Deg ↔ Rad).
  ///
  /// Maps to `UISelectionFeedbackGenerator.selectionChanged()` on iOS.
  static void selection() {
    HapticFeedback.selectionClick();
  }

  /// Warning feedback — used on error states, invalid expressions,
  /// or when a boundary is reached.
  ///
  /// Maps to `UINotificationFeedbackGenerator(type: .warning)` on iOS.
  static void warning() {
    HapticFeedback.mediumImpact(); // closest available in Flutter HapticFeedback
  }

  /// Error feedback — used on critical errors.
  ///
  /// Maps to `UINotificationFeedbackGenerator(type: .error)` on iOS.
  static void error() {
    HapticFeedback.heavyImpact();
  }

  /// Success feedback — used after successful save, export, etc.
  ///
  /// Maps to `UINotificationFeedbackGenerator(type: .success)` on iOS.
  static void success() {
    HapticFeedback.mediumImpact();
  }
}
