/// Mathematical constants used throughout the engine.
class MathConstants {
  MathConstants._();

  /// π (pi) — ratio of circumference to diameter.
  static const double pi = 3.14159265358979323846;

  /// τ (tau) — 2π, the circle constant.
  static const double tau = 6.28318530717958647693;

  /// e — Euler's number, base of natural logarithms.
  static const double e = 2.71828182845904523536;

  /// φ — Golden ratio.
  static const double phi = 1.61803398874989484820;

  /// Machine epsilon for double precision (2^-52).
  static const double epsilon = 2.220446049250313e-16;

  /// Square root of 2.
  static const double sqrt2 = 1.41421356237309504880;

  /// Square root of 3.
  static const double sqrt3 = 1.73205080756887729353;

  /// Conversion factor: degrees → radians.
  static const double degToRad = 0.017453292519943295;

  /// Conversion factor: radians → degrees.
  static const double radToDeg = 57.29577951308232;

  /// Default numerical tolerance for equality comparisons.
  static const double tolerance = 1e-12;

  /// Maximum finite value for safe math operations.
  static const double maxFinite = 1e308;

  /// Minimum finite value for safe math operations.
  static const double minFinite = -1e308;

  /// Checks whether [a] and [b] are approximately equal within [tol].
  static bool approxEqual(double a, double b, {double tol = tolerance}) =>
      (a - b).abs() <= tol;

  /// Returns [x] clamped to a finite range safe for arithmetic.
  static double clampFinite(double x) =>
      x.isNaN || x.isInfinite ? 0.0 : x.clamp(minFinite, maxFinite);

  /// Whether [value] is a valid finite number for math operations.
  static bool isValidNumber(double value) =>
      value.isFinite && !value.isNaN;
}
