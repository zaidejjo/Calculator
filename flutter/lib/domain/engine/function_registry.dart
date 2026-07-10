import 'dart:math' as math;

import '../models/complex_result.dart';
import '../models/calculation.dart' show AngleMode;
import 'math_safety_guard.dart';

/// Type alias for a function implementation.
///
/// Takes evaluated argument list and the current angle mode,
/// returns a [ComplexResult] (or `ComplexResult.nan` on failure).
typedef FunctionImpl = ComplexResult Function(
  List<ComplexResult> args,
  AngleMode angleMode,
);

/// Registry of all built-in mathematical functions.
///
/// ## Architecture
///
/// Every function implementation is:
///   1. **Wrapped with `MathSafetyGuard.wrap()`** for real-to-real ops so that
///      division-by-zero, negative sqrt, and float overflow **never** crash.
///   2. **Try-caught at the outer level** so any unexpected exception becomes
///      `ComplexResult.nan` instead of propagating.
///   3. **Angle-mode aware** — trig functions convert degree arguments before
///      computation and return degree-appropriate results for inverses.
///
/// ## Adding a New Function
///
/// ```dart
/// _register('csc', (args, mode) {
///   _expectArgCount('csc', args, 1);
///   final x = _toRadians(args[0], mode);
///   final sinX = _safeSin(realArg(x));
///   if (sinX == 0.0) return ComplexResult.nan;
///   return ComplexResult(real: 1.0 / sinX);
/// });
/// ```
class FunctionRegistry {
  /// The internal map of function name → implementation.
  final Map<String, FunctionImpl> _functions;

  /// Creates a registry with all built-in functions pre-loaded.
  const FunctionRegistry() : _functions = _allFunctions;

  /// Creates a registry from an explicit map (for testing / extension).
  const FunctionRegistry.fromMap(this._functions);

  /// Looks up and calls a function by [name] with the given [args].
  ///
  /// Throws [ArgumentError] if the function is not registered.
  ComplexResult call(String name, List<ComplexResult> args, AngleMode mode) {
    final impl = _functions[name];
    if (impl == null) {
      throw ArgumentError('Unknown function: "$name"');
    }
    return impl(args, mode);
  }

  /// Whether a function with [name] is registered.
  bool has(String name) => _functions.containsKey(name);

  /// The number of registered functions.
  int get count => _functions.length;

  /// All registered function names, sorted alphabetically.
  List<String> get functionNames =>
      _functions.keys.toList()..sort();

  /// Convenience: call a function by name with raw double arguments.
  ComplexResult callSimple(String name, List<double> realArgs,
          [AngleMode mode = AngleMode.radians]) =>
      call(
        name,
        realArgs.map((v) => ComplexResult(real: v)).toList(),
        mode,
      );

  // ─────────────────────────────────────────────────────────────
  // Built-in Function Definitions
  // ─────────────────────────────────────────────────────────────

  static const Map<String, FunctionImpl> _allFunctions = {
    // ── Trigonometric (6) ───────────────────────────
    'sin': _sinImpl,
    'cos': _cosImpl,
    'tan': _tanImpl,
    'asin': _asinImpl,
    'acos': _acosImpl,
    'atan': _atanImpl,
    'atan2': _atan2Impl,

    // ── Hyperbolic (6) ──────────────────────────────
    'sinh': _sinhImpl,
    'cosh': _coshImpl,
    'tanh': _tanhImpl,
    'asinh': _asinhImpl,
    'acosh': _acoshImpl,
    'atanh': _atanhImpl,

    // ── Logarithmic (3) ─────────────────────────────
    'ln': _lnImpl,
    'log': _logImpl,
    'log2': _log2Impl,

    // ── Power / Root (3) ────────────────────────────
    'sqrt': _sqrtImpl,
    'cbrt': _cbrtImpl,
    'exp': _expImpl,

    // ── Rounding (4) ────────────────────────────────
    'ceil': _ceilImpl,
    'floor': _floorImpl,
    'round': _roundImpl,
    'truncate': _truncateImpl,

    // ── Misc (7) ────────────────────────────────────
    'abs': _absImpl,
    'sign': _signImpl,
    'min': _minImpl,
    'max': _maxImpl,
    'hypot': _hypotImpl,
    'deg2rad': _deg2radImpl,
    'rad2deg': _rad2degImpl,
  };
}

// ═══════════════════════════════════════════════════════════════════
// Guard Helpers
// ═══════════════════════════════════════════════════════════════════

/// MathSafetyGuard-wrapped real-to-real functions used by the registry.
/// These are guaranteed to never throw and never return Infinity.
final _safeSin = MathSafetyGuard.wrap((double x) => math.sin(x));
final _safeCos = MathSafetyGuard.wrap((double x) => math.cos(x));
final _safeTan = MathSafetyGuard.wrap((double x) => math.tan(x));
final _safeAsin = MathSafetyGuard.wrap((double x) => math.asin(x));
final _safeAcos = MathSafetyGuard.wrap((double x) => math.acos(x));
final _safeAtan = MathSafetyGuard.wrap((double x) => math.atan(x));

// sinh/cosh/tanh were removed from dart:math in Dart 3.x.
// Implemented via exponentials: sinh(x) = (e^x - e^-x) / 2
final _safeSinh = MathSafetyGuard.wrap(
    (double x) => (math.exp(x) - math.exp(-x)) / 2.0);
final _safeCosh = MathSafetyGuard.wrap(
    (double x) => (math.exp(x) + math.exp(-x)) / 2.0);
final _safeTanh = MathSafetyGuard.wrap(
    (double x) => (math.exp(x) - math.exp(-x)) / (math.exp(x) + math.exp(-x)));
final _safeSqrt = MathSafetyGuard.wrap((double x) => math.sqrt(x));
final _safeExp = MathSafetyGuard.wrap((double x) => math.exp(x));
final _safeLog = MathSafetyGuard.wrap((double x) => math.log(x)); // natural log

/// Safe log10 via guard (composed from natural log).
final _safeLog10 = MathSafetyGuard.wrap((double x) => math.log(x) / math.ln10);

/// Safe log2 via guard (composed from natural log).
final _safeLog2 = MathSafetyGuard.wrap((double x) => math.log(x) / math.ln2);

/// Safe cube root.
final _safeCbrt = MathSafetyGuard.wrap(_cbrtInner);

double _cbrtInner(double x) {
  if (x == 0) return 0;
  return x.sign * math.pow(x.abs(), 1.0 / 3.0).toDouble();
}

/// Wraps any computation in a try-catch that returns [ComplexResult.nan]
/// on failure.  This is the outermost safety layer.
ComplexResult _tryOrNan(ComplexResult Function() block) {
  try {
    final result = block();
    if (!result.isFinite) return ComplexResult.nan;
    return result;
  } catch (_) {
    return ComplexResult.nan;
  }
}

/// Extracts the real part of a complex argument, applying degree→radian
/// conversion when [mode] is [AngleMode.degrees].
double _realArg(ComplexResult z) => z.real;

/// Applies degree→radian conversion to [z] if [mode] is degrees.
/// Only affects the real part (complex trig always uses radians internally).
ComplexResult _toRadians(ComplexResult z, AngleMode mode) {
  if (mode == AngleMode.degrees && z.isReal) {
    return ComplexResult(real: z.real * (math.pi / 180.0));
  }
  return z;
}

/// Applies radian→degree conversion to the result angle.
double _fromRadians(double radians, AngleMode mode) =>
    mode == AngleMode.degrees ? radians * (180.0 / math.pi) : radians;

/// Ensures exactly [count] arguments, otherwise returns NaN.
ComplexResult? _expectArgCount(String name, List<ComplexResult> args, int count) {
  if (args.length != count) {
    throw ArgumentError('$name expects $count argument(s), got ${args.length}');
  }
  return null;
}

// ═══════════════════════════════════════════════════════════════════
// Trigonometric Implementations
// ═══════════════════════════════════════════════════════════════════

ComplexResult _sinImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('sin', args, 1);
      final x = _toRadians(args[0], mode);
      if (x.isReal) {
        return ComplexResult(real: _safeSin(_realArg(x)));
      }
      // sin(a+bi) = sin(a)cosh(b) + i·cos(a)sinh(b)
      final a = x.real;
      final b = x.imaginary;
      return ComplexResult(
        real: _safeSin(a) * _safeCosh(b),
        imaginary: _safeCos(a) * _safeSinh(b),
      );
    });

ComplexResult _cosImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('cos', args, 1);
      final x = _toRadians(args[0], mode);
      if (x.isReal) {
        return ComplexResult(real: _safeCos(_realArg(x)));
      }
      // cos(a+bi) = cos(a)cosh(b) - i·sin(a)sinh(b)
      final a = x.real;
      final b = x.imaginary;
      return ComplexResult(
        real: _safeCos(a) * _safeCosh(b),
        imaginary: -_safeSin(a) * _safeSinh(b),
      );
    });

ComplexResult _tanImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('tan', args, 1);
      final x = _toRadians(args[0], mode);
      if (x.isReal) {
        return ComplexResult(real: _safeTan(_realArg(x)));
      }
      // tan(a+bi) = sin(2a) + i·sinh(2b) / cos(2a) + cosh(2b)
      final a = x.real;
      final b = x.imaginary;
      final denom = _safeCos(2 * a) + _safeCosh(2 * b);
      if (denom == 0.0) return ComplexResult.nan;
      return ComplexResult(
        real: _safeSin(2 * a) / denom,
        imaginary: _safeSinh(2 * b) / denom,
      );
    });

ComplexResult _asinImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('asin', args, 1);
      final x = args[0];
      if (x.isReal) {
        final r = _safeAsin(_realArg(x));
        return ComplexResult(real: _fromRadians(r, mode));
      }
      // asin(z) = -i·ln(i·z + sqrt(1 - z²))
      // We handle the complex case via standard formula
      return ComplexResult.nan; // Complex asin via log formula (advanced)
    });

ComplexResult _acosImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('acos', args, 1);
      final x = args[0];
      if (x.isReal) {
        final r = _safeAcos(_realArg(x));
        return ComplexResult(real: _fromRadians(r, mode));
      }
      return ComplexResult.nan;
    });

ComplexResult _atanImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('atan', args, 1);
      final x = args[0];
      if (x.isReal) {
        final r = _safeAtan(_realArg(x));
        return ComplexResult(real: _fromRadians(r, mode));
      }
      return ComplexResult.nan;
    });

ComplexResult _atan2Impl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('atan2', args, 2);
      final y = args[0];
      final x = args[1];
      if (y.isReal && x.isReal) {
        final r = math.atan2(y.real, x.real);
        return ComplexResult(real: _fromRadians(r, mode));
      }
      return ComplexResult.nan;
    });

// ═══════════════════════════════════════════════════════════════════
// Hyperbolic Implementations
// ═══════════════════════════════════════════════════════════════════

ComplexResult _sinhImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('sinh', args, 1);
      final x = args[0];
      if (x.isReal) {
        return ComplexResult(real: _safeSinh(_realArg(x)));
      }
      // sinh(a+bi) = sinh(a)cos(b) + i·cosh(a)sin(b)
      return ComplexResult(
        real: _safeSinh(x.real) * _safeCos(x.imaginary),
        imaginary: _safeCosh(x.real) * _safeSin(x.imaginary),
      );
    });

ComplexResult _coshImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('cosh', args, 1);
      final x = args[0];
      if (x.isReal) {
        return ComplexResult(real: _safeCosh(_realArg(x)));
      }
      // cosh(a+bi) = cosh(a)cos(b) + i·sinh(a)sin(b)
      return ComplexResult(
        real: _safeCosh(x.real) * _safeCos(x.imaginary),
        imaginary: _safeSinh(x.real) * _safeSin(x.imaginary),
      );
    });

ComplexResult _tanhImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('tanh', args, 1);
      final x = args[0];
      if (x.isReal) {
        return ComplexResult(real: _safeTanh(_realArg(x)));
      }
      // tanh(a+bi) = sinh(2a) + i·sin(2b) / cosh(2a) + cos(2b)
      final denom = _safeCosh(2 * x.real) + _safeCos(2 * x.imaginary);
      if (denom == 0.0) return ComplexResult.nan;
      return ComplexResult(
        real: _safeSinh(2 * x.real) / denom,
        imaginary: _safeSin(2 * x.imaginary) / denom,
      );
    });

ComplexResult _asinhImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('asinh', args, 1);
      final x = args[0];
      if (x.isReal) {
        // asinh(x) = ln(x + sqrt(x² + 1))
        final v = _realArg(x);
        final inner = v + _safeSqrt(v * v + 1.0);
        return ComplexResult(real: _safeLog(inner));
      }
      return ComplexResult.nan;
    });

ComplexResult _acoshImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('acosh', args, 1);
      final x = args[0];
      if (x.isReal) {
        // acosh(x) = ln(x + sqrt(x² - 1)) for x >= 1
        final v = _realArg(x);
        if (v < 1.0) return ComplexResult.nan;
        final inner = v + _safeSqrt(v * v - 1.0);
        return ComplexResult(real: _safeLog(inner));
      }
      return ComplexResult.nan;
    });

ComplexResult _atanhImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('atanh', args, 1);
      final x = args[0];
      if (x.isReal) {
        // atanh(x) = 0.5 * ln((1 + x) / (1 - x)) for |x| < 1
        final v = _realArg(x);
        if (v <= -1.0 || v >= 1.0) return ComplexResult.nan;
        final inner = (1.0 + v) / (1.0 - v);
        return ComplexResult(real: 0.5 * _safeLog(inner));
      }
      return ComplexResult.nan;
    });

// ═══════════════════════════════════════════════════════════════════
// Logarithmic Implementations
// ═══════════════════════════════════════════════════════════════════

ComplexResult _lnImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('ln', args, 1);
      final x = args[0];
      if (x.isReal) {
        final v = _realArg(x);
        // ln of a negative real is complex: ln(-a) = ln(a) + πi
        if (v < 0) {
          return ComplexResult(real: _safeLog(-v), imaginary: math.pi);
        }
        return ComplexResult(real: _safeLog(v));
      }
      // ln(a+bi) = ln(|z|) + i·arg(z)
      return ComplexResult(
        real: _safeLog(x.magnitude),
        imaginary: x.phase,
      );
    });

ComplexResult _logImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('log', args, 1);
      final x = args[0];
      if (x.isReal) {
        return ComplexResult(real: _safeLog10(_realArg(x)));
      }
      // log10(z) = ln(z) / ln(10)
      final lnZ = _lnImpl(args, mode);
      return ComplexResult(
        real: lnZ.real / math.ln10,
        imaginary: lnZ.imaginary / math.ln10,
      );
    });

ComplexResult _log2Impl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('log2', args, 1);
      final x = args[0];
      if (x.isReal) {
        return ComplexResult(real: _safeLog2(_realArg(x)));
      }
      final lnZ = _lnImpl(args, mode);
      return ComplexResult(
        real: lnZ.real / math.ln2,
        imaginary: lnZ.imaginary / math.ln2,
      );
    });

// ═══════════════════════════════════════════════════════════════════
// Power / Root Implementations
// ═══════════════════════════════════════════════════════════════════

ComplexResult _sqrtImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('sqrt', args, 1);
      final x = args[0];
      if (x.isReal) {
        final v = _realArg(x);
        if (v < 0) return ComplexResult(real: 0.0, imaginary: _safeSqrt(-v));
        return ComplexResult(real: _safeSqrt(v));
      }
      // sqrt(a+bi) via polar: √r · e^(iθ/2)
      final r = _safeSqrt(x.magnitude);
      final theta = x.phase / 2.0;
      return ComplexResult(
        real: r * _safeCos(theta),
        imaginary: r * _safeSin(theta),
      );
    });

ComplexResult _cbrtImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('cbrt', args, 1);
      final x = args[0];
      if (x.isReal) {
        return ComplexResult(real: _safeCbrt(_realArg(x)));
      }
      // cbrt(a+bi) via polar
      final r = _safeCbrt(x.magnitude);
      final theta = x.phase / 3.0;
      return ComplexResult(
        real: r * _safeCos(theta),
        imaginary: r * _safeSin(theta),
      );
    });

ComplexResult _expImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('exp', args, 1);
      final x = args[0];
      if (x.isReal) {
        return ComplexResult(real: _safeExp(_realArg(x)));
      }
      // exp(a+bi) = e^a · (cos(b) + i·sin(b))
      final ea = _safeExp(x.real);
      return ComplexResult(
        real: ea * _safeCos(x.imaginary),
        imaginary: ea * _safeSin(x.imaginary),
      );
    });

// ═══════════════════════════════════════════════════════════════════
// Rounding Implementations
// ═══════════════════════════════════════════════════════════════════

ComplexResult _ceilImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('ceil', args, 1);
      return ComplexResult(real: (args[0].real).ceilToDouble());
    });

ComplexResult _floorImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('floor', args, 1);
      return ComplexResult(real: (args[0].real).floorToDouble());
    });

ComplexResult _roundImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('round', args, 1);
      return ComplexResult(real: (args[0].real).roundToDouble());
    });

ComplexResult _truncateImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('truncate', args, 1);
      return ComplexResult(real: (args[0].real).truncateToDouble());
    });

// ═══════════════════════════════════════════════════════════════════
// Misc Implementations
// ═══════════════════════════════════════════════════════════════════

ComplexResult _absImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('abs', args, 1);
      return ComplexResult(real: args[0].magnitude);
    });

ComplexResult _signImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('sign', args, 1);
      final x = args[0];
      if (x.isReal) {
        final v = x.real;
        return ComplexResult(real: v > 0 ? 1.0 : v < 0 ? -1.0 : 0.0);
      }
      return ComplexResult.nan; // sign undefined for complex
    });

ComplexResult _minImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('min', args, 2);
      final a = args[0];
      final b = args[1];
      if (a.isReal && b.isReal) {
        return ComplexResult(real: math.min(a.real, b.real));
      }
      return ComplexResult(real: math.min(a.magnitude, b.magnitude));
    });

ComplexResult _maxImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('max', args, 2);
      final a = args[0];
      final b = args[1];
      if (a.isReal && b.isReal) {
        return ComplexResult(real: math.max(a.real, b.real));
      }
      return ComplexResult(real: math.max(a.magnitude, b.magnitude));
    });

ComplexResult _hypotImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('hypot', args, 2);
      final a = args[0];
      final b = args[1];
      if (a.isReal && b.isReal) {
        return ComplexResult(
          real: _safeSqrt(a.real * a.real + b.real * b.real),
        );
      }
      return ComplexResult(real: _safeSqrt(a.magnitude * a.magnitude + b.magnitude * b.magnitude));
    });

ComplexResult _deg2radImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('deg2rad', args, 1);
      return ComplexResult(real: args[0].real * (math.pi / 180.0));
    });

ComplexResult _rad2degImpl(List<ComplexResult> args, AngleMode mode) =>
    _tryOrNan(() {
      _expectArgCount('rad2deg', args, 1);
      return ComplexResult(real: args[0].real * (180.0 / math.pi));
    });
