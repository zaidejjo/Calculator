/// Represents the result of a solver operation.
///
/// Contains the roots found and metadata about the solving process.
class Solution {
  /// The equation that was solved (e.g. "x^2 - 4 = 0").
  final String equation;

  /// The method used (e.g. "quadratic", "brent", "newton").
  final String method;

  /// The list of roots found.
  final List<Root> roots;

  /// Number of iterations required.
  final int iterations;

  /// Whether the solver converged successfully.
  final bool converged;

  /// Error estimate (if available).
  final double? error;

  const Solution({
    required this.equation,
    required this.method,
    required this.roots,
    required this.iterations,
    required this.converged,
    this.error,
  });

  /// Whether any roots were found.
  bool get hasRoots => roots.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Solution &&
          other.equation == equation &&
          other.method == method &&
          _listEquals(other.roots, roots) &&
          other.iterations == iterations &&
          other.converged == converged &&
          other.error == error);

  @override
  int get hashCode => Object.hash(
        equation,
        method,
        Object.hashAll(roots),
        iterations,
        converged,
        error,
      );

  @override
  String toString() =>
      'Solution($method, ${roots.length} roots, ${converged ? "converged" : "diverged"}, $iterations iters)';

  static bool _listEquals(List<Root> a, List<Root> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// A single root (solution point) found by the solver.
class Root {
  /// The x-coordinate (or real part for complex roots).
  final double real;

  /// The imaginary part (0.0 for real roots).
  final double imaginary;

  /// Whether this root is complex (imaginary != 0).
  final bool isComplex;

  /// Multiplicity of the root (for polynomial equations).
  final int multiplicity;

  const Root({
    required this.real,
    this.imaginary = 0.0,
    this.isComplex = false,
    this.multiplicity = 1,
  });

  /// A real root.
  const Root.real(this.real, {this.multiplicity = 1})
      : imaginary = 0.0,
        isComplex = false;

  /// A complex root.
  const Root.complex(this.real, this.imaginary, {this.multiplicity = 1})
      : isComplex = true;

  /// Formatted string representation.
  String get displayValue {
    if (isComplex) {
      if (imaginary >= 0) {
        return '${_fmt(real)} + ${_fmt(imaginary)}i';
      } else {
        return '${_fmt(real)} - ${_fmt(-imaginary)}i';
      }
    }
    return _fmt(real);
  }

  static String _fmt(double v) {
    if (v == v.roundToDouble() && v.abs() < 1e12) {
      return v.toInt().toString();
    }
    return v.toStringAsFixed(6);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Root &&
          other.real == real &&
          other.imaginary == imaginary &&
          other.isComplex == isComplex &&
          other.multiplicity == multiplicity);

  @override
  int get hashCode => Object.hash(real, imaginary, isComplex, multiplicity);

  @override
  String toString() =>
      'Root(${displayValue}, mult: $multiplicity)';
}
