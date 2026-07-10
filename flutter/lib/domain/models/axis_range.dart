import 'dart:math' show log;

/// Represents the visible axis range for a 2D graph.
///
/// This is a pure-data value object that crosses BLoC boundaries
/// safely (no Flutter dependency).
class AxisRange {
  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;

  const AxisRange({
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
  });

  /// The default axis range (±10 on both axes).
  static const AxisRange defaultRange = AxisRange(
    xMin: -10.0,
    xMax: 10.0,
    yMin: -10.0,
    yMax: 10.0,
  );

  /// A unit range (±1 on both axes).
  static const AxisRange unitRange = AxisRange(
    xMin: -1.0,
    xMax: 1.0,
    yMin: -1.0,
    yMax: 1.0,
  );

  // ── Computed properties ────────────────────────────
  double get xWidth => xMax - xMin;
  double get yHeight => yMax - yMin;
  double get xCenter => (xMin + xMax) / 2;
  double get yCenter => (yMin + yMax) / 2;
  double get aspectRatio => xWidth / yHeight;

  bool get isValid =>
      xMin.isFinite && xMax.isFinite && xMax > xMin &&
      yMin.isFinite && yMax.isFinite && yMax > yMin;

  /// Returns `true` if the point (x, y) is inside this range.
  bool contains(double x, double y) =>
      x >= xMin && x <= xMax && y >= yMin && y <= yMax;

  /// Returns a new [AxisRange] zoomed by [factor] around the center.
  AxisRange zoom(double factor) {
    final cx = xCenter;
    final cy = yCenter;
    return AxisRange(
      xMin: cx - (xWidth / 2) * factor,
      xMax: cx + (xWidth / 2) * factor,
      yMin: cy - (yHeight / 2) * factor,
      yMax: cy + (yHeight / 2) * factor,
    );
  }

  /// Returns a new [AxisRange] panned by (dx, dy) in axis units.
  AxisRange pan(double dx, double dy) => AxisRange(
        xMin: xMin + dx,
        xMax: xMax + dx,
        yMin: yMin + dy,
        yMax: yMax + dy,
      );

  /// Returns a new [AxisRange] that fits the given [aspectRatio]
  /// by expanding the shorter axis.
  AxisRange fitAspectRatio(double aspectRatio) {
    final current = xWidth / yHeight;
    if (current > aspectRatio) {
      // Y needs to grow
      final newYHeight = xWidth / aspectRatio;
      final cy = yCenter;
      return AxisRange(
        xMin: xMin,
        xMax: xMax,
        yMin: cy - newYHeight / 2,
        yMax: cy + newYHeight / 2,
      );
    } else {
      // X needs to grow
      final newXWidth = yHeight * aspectRatio;
      final cx = xCenter;
      return AxisRange(
        xMin: cx - newXWidth / 2,
        xMax: cx + newXWidth / 2,
        yMin: yMin,
        yMax: yMax,
      );
    }
  }

  /// Normalises a value [x] from the x-range to the [0, 1] interval.
  double normaliseX(double x) => (x - xMin) / xWidth;

  /// Normalises a value [y] from the y-range to the [0, 1] interval.
  double normaliseY(double y) => (y - yMin) / yHeight;

  /// Denormalises from [0, 1] interval to the x-range.
  double denormaliseX(double t) => xMin + t * xWidth;

  /// Denormalises from [0, 1] interval to the y-range.
  double denormaliseY(double t) => yMin + t * yHeight;

  /// Ticks along the x-axis (nice round numbers).
  List<double> get xTicks {
    return _generateTicks(xMin, xMax);
  }

  /// Ticks along the y-axis (nice round numbers).
  List<double> get yTicks {
    return _generateTicks(yMin, yMax);
  }

  /// Generates ~5-8 nice round tick values between [lo] and [hi].
  static List<double> _generateTicks(double lo, double hi) {
    final range = hi - lo;
    if (range <= 0 || !range.isFinite) return [];

    // Estimate rough step
    final roughStep = range / 6;
    final magnitude = _magnitude(roughStep);
    final residual = roughStep / magnitude;
    final niceStep = _niceNumber(residual) * magnitude;

    final first = (lo / niceStep).ceil() * niceStep;
    final ticks = <double>[];
    for (var v = first; v <= hi + niceStep * 0.5; v += niceStep) {
      if (v >= lo - niceStep * 0.5) {
        ticks.add(double.parse(v.toStringAsFixed(6))); // Round to 6 digits
      }
    }
    return ticks;
  }

  static double _magnitude(double x) {
    if (x == 0) return 1;
    return _pow10((log(x.abs()) / log(10)).floor());
  }

  static double _pow10(int exp) {
    double result = 1;
    for (var i = 0; i < exp.abs(); i++) {
      result *= exp >= 0 ? 10 : 0.1;
    }
    return result;
  }

  static double _niceNumber(double x) {
    if (x <= 1) return 1;
    if (x <= 2) return 2;
    if (x <= 5) return 5;
    return 10;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AxisRange &&
          other.xMin == xMin &&
          other.xMax == xMax &&
          other.yMin == yMin &&
          other.yMax == yMax);

  @override
  int get hashCode => Object.hash(xMin, xMax, yMin, yMax);

  @override
  String toString() =>
      'AxisRange(x: [$xMin, $xMax], y: [$yMin, $yMax])';
}
