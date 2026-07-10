/// Application-wide constants.
///
/// These values are used across the entire codebase and should never
/// be duplicated inline.
class AppConstants {
  AppConstants._();

  // ── Identification ────────────────────────────────
  static const String appName = 'CalculatorSuite';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // ── UI Defaults ───────────────────────────────────
  static const double defaultAnimationDurationMs = 300;
  static const double fastAnimationDurationMs = 150;

  // ── Expression Limits ─────────────────────────────
  static const int maxExpressionLength = 500;
  static const int maxHistoryEntries = 500;
  static const int maxFunctionCount = 8; // Simultaneous graph functions

  // ── Graph Defaults ────────────────────────────────
  static const double defaultXMin = -10.0;
  static const double defaultXMax = 10.0;
  static const double defaultYMin = -10.0;
  static const double defaultYMax = 10.0;
  static const int defaultGraphPoints = 2000;
  static const int maxGraphPoints = 10000;

  // ── Solver Defaults ───────────────────────────────
  static const int maxIterations = 1000;
  static const double convergenceEpsilon = 1e-12;
  static const double bracketExpansionFactor = 1.6;

  // ── Database ──────────────────────────────────────
  static const String databaseName = 'calculator_suite.db';
  static const int databaseVersion = 1;

  // ── Platform Fonts ────────────────────────────────
  static const String sfProDisplay = 'SF Pro Display';
  static const String sfProText = 'SF Pro Text';
  static const String sfMono = 'SF Mono';
}
