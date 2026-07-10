/// An Isolate-bound request that encapsulates everything needed to
/// sample a single function over a range.
///
/// ## Isolate-Safety Contract
///
/// This class contains **only** plain-data fields:
///   - `String` — safely transferred across isolates via message passing
///   - `double` / `int` — primitive numeric types
///
/// It MUST NOT contain:
///   - ❌ Flutter widgets (`Widget`, `BuildContext`)
///   - ❌ UI types (`Color`, `Paint`, `Canvas`)
///   - ❌ Function closures or callbacks
///   - ❌ `GlobalKey`, `StreamSubscription`, `TextEditingController`
///
/// Violating this contract causes `SendPort.send()` to throw an
/// `ArgumentError` at runtime ("Illegal argument in isolate message").
class SamplingRequest {
  /// Serialized AST as a JSON string — the only way to safely pass
  /// an expression tree across the Isolate boundary.
  ///
  /// The isolate-side runner deserialises this back into an AST node
  /// using pure-Dart JSON parsing (no `dart:mirrors`).
  final String expressionAstJson;

  /// Lower bound of the x-range to sample (inclusive).
  final double xMin;

  /// Upper bound of the x-range to sample (inclusive).
  final double xMax;

  /// Maximum number of sample points to produce.
  ///
  /// Trade-off: more points = smoother curves but higher memory /
  /// transfer cost.  2000 is the recommended default for 120fps
  /// rendering on mobile.
  final int maxPoints;

  const SamplingRequest({
    required this.expressionAstJson,
    required this.xMin,
    required this.xMax,
    this.maxPoints = 2000,
  });

  /// Returns `true` if this request describes a valid, non-empty range.
  bool get isValid =>
      xMin.isFinite &&
      xMax.isFinite &&
      xMax > xMin &&
      maxPoints >= 10 &&
      maxPoints <= 100000 &&
      expressionAstJson.isNotEmpty;

  /// The width of the sampling range.
  double get rangeWidth => xMax - xMin;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SamplingRequest &&
          other.expressionAstJson == expressionAstJson &&
          other.xMin == xMin &&
          other.xMax == xMax &&
          other.maxPoints == maxPoints);

  @override
  int get hashCode =>
      Object.hash(expressionAstJson, xMin, xMax, maxPoints);

  @override
  String toString() =>
      'SamplingRequest(expr: "${expressionAstJson.length}chars", '
      'x: [$xMin, $xMax], maxPts: $maxPoints)';
}
