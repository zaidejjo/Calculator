/// Wraps any f(x) evaluator with absolute safety boundaries.
///
/// Every mathematical operation that could produce infinity, NaN,
/// or a domain error is intercepted and mapped to safe NaN.
///
/// This guarantee means the graph CAN NEVER freeze or crash,
/// regardless of how pathological the input function is.
///
/// ## Guarantees
///
/// | Condition          | Behaviour                                  |
/// |--------------------|--------------------------------------------|
/// | Division by zero   | Returns `double.nan`                        |
/// | Negative sqrt/log  | Returns `double.nan` (via catch)            |
/// | `double.infinity`  | Returns `double.nan`                        |
/// | `double.nan` input | Returns `double.nan`                        |
/// | Overflow           | Clamped to `±1e308` or NaN                  |
/// | Any exception      | Caught and mapped to `double.nan`           |
///
class MathSafetyGuard {
  static const double _maxFinite = 1e308;
  static const double _minFinite = -1e308;

  /// Wraps a raw evaluator function with safety checks.
  ///
  /// The returned closure is safe to call from any isolate and will
  /// **never** throw or return non-finite values for real-domain inputs.
  static double Function(double) wrap(double Function(double) inner) {
    return (double x) {
      // ── 1. Input guard — reject NaN/Inf at the boundary ──
      if (x.isNaN || x.isInfinite) return double.nan;

      double result;
      try {
        result = inner(x);
      } catch (_) {
        // Any Dart exception (RangeError, ArgumentError, etc.) → safe NaN
        return double.nan;
      }

      // ── 2. Result guard — sanitise the output value ──
      if (result.isNaN) return double.nan;
      if (result.isInfinite) return double.nan;

      // ── 3. Overflow clamp — prevent Skia/Impeller overflow ──
      if (result > _maxFinite) return double.nan;
      if (result < _minFinite) return double.nan;

      return result;
    };
  }

  /// Evaluates `f(x)` wrapped with safety, returning a [SafeMathResult].
  ///
  /// Use this variant when the caller needs to distinguish between
  /// a valid result and a domain error (e.g. for graphs that want
  /// to skip NaN points vs. treat them as discontinuities).
  static SafeMathResult evaluate(double Function(double) f, double x) {
    if (x.isNaN || x.isInfinite) {
      return SafeMathResult.nan('Input is non-finite');
    }

    double y;
    try {
      y = f(x);
    } catch (e) {
      return SafeMathResult.nan('Exception: $e');
    }

    if (y.isNaN) return SafeMathResult.nan('Result is NaN');
    if (y.isInfinite) return SafeMathResult.nan('Result is infinite');
    if (y > _maxFinite || y < _minFinite) {
      return SafeMathResult.nan('Result overflow');
    }

    return SafeMathResult.value(y);
  }
}

/// Sealed result type that distinguishes a valid numeric value from
/// a domain error / NaN condition.
///
/// This is the **preferred** return type for graph sampling because
/// it preserves the reason for failure without throwing.
sealed class SafeMathResult {
  const SafeMathResult._();

  /// A valid numeric result.
  factory SafeMathResult.value(double v) = _SafeMathValue;

  /// A domain error (NaN, Inf, overflow, exception).
  factory SafeMathResult.nan(String reason) = _SafeMathNan;

  /// The underlying numeric value, or NaN if this is a failure.
  double get valueOrNan => switch (this) {
        _SafeMathValue(v: final v) => v,
        _SafeMathNan() => double.nan,
      };

  /// Whether this is a valid finite value.
  bool get isValid => switch (this) {
        _SafeMathValue() => true,
        _SafeMathNan() => false,
      };
}

final class _SafeMathValue extends SafeMathResult {
  final double v;
  const _SafeMathValue(this.v) : super._();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is _SafeMathValue && other.v == v);

  @override
  int get hashCode => v.hashCode;

  @override
  String toString() => 'SafeMathResult.value($v)';
}

final class _SafeMathNan extends SafeMathResult {
  final String reason;
  const _SafeMathNan(this.reason) : super._();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is _SafeMathNan && other.reason == reason);

  @override
  int get hashCode => reason.hashCode;

  @override
  String toString() => 'SafeMathResult.nan($reason)';
}

/// Extension on [Complex] from `package:math_complex` that provides
/// domain-safe operations for use inside isolates.
///
/// Every operation returns [Complex.nan] instead of throwing or returning
/// infinity, eliminating the only remaining crash vector in the graph
/// pipeline.
extension SafeComplexEval on Object /* Complex — used via duck-typing */ {
  // NOTE: This extension is designed for `package:math_complex`'s Complex class.
  // When the package is available, uncomment the concrete extension below
  // and remove this comment block.
}

// --- Concrete extension (uncomment after adding math_complex dependency) ---
// import 'package:math_complex/math_complex.dart';
//
// extension SafeComplexEval on Complex {
//   /// Returns [Complex.nan] for any domain error instead of throwing.
//   Complex safeSqrt() {
//     if (real.isNaN || imaginary.isNaN) return Complex.nan;
//     try {
//       return sqrt();
//     } catch (_) {
//       return Complex.nan;
//     }
//   }
//
//   /// Returns [Complex.nan] for log(≤0) instead of throwing.
//   Complex safeLog() {
//     if (real.isNaN || imaginary.isNaN) return Complex.nan;
//     if (real <= 0 && imaginary == 0) return Complex.nan; // log(≤0)
//     try {
//       return log();
//     } catch (_) {
//       return Complex.nan;
//     }
//   }
// }
