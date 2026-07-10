/// Pure-data class that crosses the Isolate boundary.
///
/// Carries the complete result of sampling one mathematical function
/// over a range.  The `CustomPainter` on the UI thread receives this
/// payload and performs **only** O(N) path drawing — no math.
///
/// ## Isolate-Safety Contract
///
/// Every field is a primitive or a list of primitives:
///   - `List<double>` — safely transferred via `SendPort.send()`
///   - `int` — function index
///
/// Must NOT contain:
///   - ❌ `Color`, `Paint`, `Gradient` — apply colour on the UI thread
///   - ❌ `Function` / closures — no evaluator references
///   - ❌ `BuildContext` or any `Widget` reference
///
/// ## Identical-Payload Optimisation
///
/// When the user pans/zooms without changing the expression, the
/// payload object identity may stay the same.  The `GraphPainter`
/// should use `identical(oldPayload, newPayload)` to skip repaint.
class SampledPayload {
  /// X-coordinates of the sampled curve (length == [yCoords].length).
  final List<double> xCoords;

  /// Y-coordinates of the sampled curve — pre-computed, NaN for gaps.
  final List<double> yCoords;

  /// X-coordinates of detected zero-crossing / intercept points.
  final List<double> interceptX;

  /// Y-coordinates (≈0) for each intercept.
  final List<double> interceptY;

  /// Index of the function this payload belongs to (for multi-function
  /// colour mapping on the UI thread).
  final int functionIndex;

  const SampledPayload({
    required this.xCoords,
    required this.yCoords,
    required this.interceptX,
    required this.interceptY,
    required this.functionIndex,
  });

  /// Number of sample points in this payload.
  int get pointCount => xCoords.length;

  /// Number of detected intercepts (roots).
  int get interceptCount => interceptX.length;

  /// Whether this payload contains any valid (non-NaN) sample points.
  bool get hasValidPoints =>
      xCoords.isNotEmpty &&
      yCoords.isNotEmpty &&
      yCoords.any((y) => y.isFinite);

  /// Whether this payload contains intercept markers.
  bool get hasIntercepts => interceptX.isNotEmpty;

  /// Creates a new payload for a different [functionIndex], reusing
  /// the same coordinates.  Useful when the isolate returns results
  /// out of order and they need to be re-indexed.
  SampledPayload withFunctionIndex(int index) => SampledPayload(
        xCoords: xCoords,
        yCoords: yCoords,
        interceptX: interceptX,
        interceptY: interceptY,
        functionIndex: index,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SampledPayload &&
          _listEquals(other.xCoords, xCoords) &&
          _listEquals(other.yCoords, yCoords) &&
          _listEquals(other.interceptX, interceptX) &&
          _listEquals(other.interceptY, interceptY) &&
          other.functionIndex == functionIndex);

  @override
  int get hashCode =>
      Object.hash(
        Object.hashAll(xCoords),
        Object.hashAll(yCoords),
        Object.hashAll(interceptX),
        Object.hashAll(interceptY),
        functionIndex,
      );

  @override
  String toString() =>
      'SampledPayload(fn#$functionIndex, ${xCoords.length}pts, '
      '${interceptX.length}intercepts)';

  /// Compares two double lists for element-wise equality.
  static bool _listEquals(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
