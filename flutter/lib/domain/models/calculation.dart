/// Represents a single calculation: input expression + result + metadata.
///
/// This value object is used via [HistoryRepository] and persisted as
/// [CalculationEntity] via Drift.
class Calculation {
  /// The raw expression string (e.g. `"2 + 3 * 4"`).
  final String expression;

  /// The formatted result string (e.g. `"14"`).
  final String result;

  /// Timestamp of when this calculation was performed (milliseconds since epoch).
  final int timestamp;

  /// The angle mode used for this calculation.
  final AngleMode angleMode;

  /// The database row id (`null` for calculations that have not been
  /// persisted yet).
  final int? id;

  const Calculation({
    required this.expression,
    required this.result,
    required this.timestamp,
    this.angleMode = AngleMode.radians,
    this.id,
  });

  /// Creates a copy with optionally overridden fields.
  Calculation copyWith({
    String? expression,
    String? result,
    int? timestamp,
    AngleMode? angleMode,
    int? id,
  }) =>
      Calculation(
        expression: expression ?? this.expression,
        result: result ?? this.result,
        timestamp: timestamp ?? this.timestamp,
        angleMode: angleMode ?? this.angleMode,
        id: id ?? this.id,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Calculation &&
          other.id == id &&
          other.expression == expression &&
          other.result == result &&
          other.timestamp == timestamp &&
          other.angleMode == angleMode);

  @override
  int get hashCode => Object.hash(id, expression, result, timestamp, angleMode);

  @override
  String toString() =>
      'Calculation($id, "$expression" = "$result", $angleMode)';
}

/// Angle mode for trigonometric functions.
enum AngleMode {
  degrees,
  radians;

  String get label => switch (this) {
        AngleMode.degrees => 'Deg',
        AngleMode.radians => 'Rad',
      };

  AngleMode get toggle => switch (this) {
        AngleMode.degrees => AngleMode.radians,
        AngleMode.radians => AngleMode.degrees,
      };
}
