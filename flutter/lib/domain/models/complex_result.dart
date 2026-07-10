import 'dart:math' show atan2, sqrt;

import 'calculation.dart';

/// Represents a complex-valued evaluation result.
///
/// Unlike [Solution] (which holds multiple roots), this is the
/// result of evaluating a single expression that may return a
/// complex number.
class ComplexResult {
  /// The real component.
  final double real;

  /// The imaginary component.
  final double imaginary;

  /// The angle mode used during evaluation (for trig functions).
  final AngleMode angleMode;

  const ComplexResult({
    required this.real,
    this.imaginary = 0.0,
    this.angleMode = AngleMode.radians,
  });

  /// Zero result.
  static const ComplexResult zero = ComplexResult(real: 0.0, imaginary: 0.0);

  /// NaN result (error / domain failure).
  static const ComplexResult nan = ComplexResult(
    real: double.nan,
    imaginary: double.nan,
  );

  // ── Computed properties ────────────────────────────
  bool get isReal => imaginary == 0.0;
  bool get isComplex => imaginary != 0.0;
  bool get isNaN => real.isNaN || imaginary.isNaN;
  bool get isFinite => real.isFinite && imaginary.isFinite;

  double get magnitude => sqrt(real * real + imaginary * imaginary);
  double get phase => atan2(imaginary, real);

  /// Returns the complex conjugate.
  ComplexResult get conjugate =>
      ComplexResult(real: real, imaginary: -imaginary, angleMode: angleMode);

  /// Returns this result as a formatted string.
  String get displayValue {
    if (isNaN) return 'NaN';
    if (!isFinite) return '∞';
    if (isReal) {
      if (real == real.roundToDouble() && real.abs() < 1e12) {
        return real.toInt().toString();
      }
      return _fmt(real);
    }
    if (imaginary >= 0) {
      return '${_fmt(real)} + ${_fmt(imaginary)}i';
    } else {
      return '${_fmt(real)} - ${_fmt(-imaginary)}i';
    }
  }

  static String _fmt(double v) => v.toStringAsFixed(6);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComplexResult &&
          other.real == real &&
          other.imaginary == imaginary &&
          other.angleMode == angleMode);

  @override
  int get hashCode => Object.hash(real, imaginary, angleMode);

  @override
  String toString() =>
      'ComplexResult(${displayValue}, $angleMode)';
}
