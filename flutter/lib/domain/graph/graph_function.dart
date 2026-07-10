import 'package:flutter/painting.dart';

/// Value object representing a single function plotted on the graph.
///
/// Owned by [GraphState] and displayed by [GraphCanvas].
/// The expression is stored as a serialised AST JSON string so it can
/// be sent to an Isolate without round-tripping through the parser.
class GraphFunction {
  /// The raw expression string as typed by the user (e.g. "sin(x)").
  final String expression;

  /// Serialised AST in JSON format — produced once during parse,
  /// consumed by isolate workers for sampling.
  final String cachedAstJson;

  /// The colour used to draw this function's curve.
  final Color color;

  /// Whether this function is currently visible on the graph.
  final bool visible;

  /// The pixel thickness of the curve (1.0–4.0).
  final double strokeWidth;

  /// A user-assignable label (defaults to the expression string).
  final String label;

  const GraphFunction({
    required this.expression,
    required this.cachedAstJson,
    required this.color,
    this.visible = true,
    this.strokeWidth = 2.0,
    String? label,
  }) : label = label ?? expression;

  /// Creates a copy with optionally overridden fields.
  GraphFunction copyWith({
    String? expression,
    String? cachedAstJson,
    Color? color,
    bool? visible,
    double? strokeWidth,
    String? label,
  }) =>
      GraphFunction(
        expression: expression ?? this.expression,
        cachedAstJson: cachedAstJson ?? this.cachedAstJson,
        color: color ?? this.color,
        visible: visible ?? this.visible,
        strokeWidth: strokeWidth ?? this.strokeWidth,
        label: label ?? this.label,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GraphFunction &&
          other.expression == expression &&
          other.cachedAstJson == cachedAstJson &&
          other.color == color &&
          other.visible == visible &&
          other.strokeWidth == strokeWidth &&
          other.label == label);

  @override
  int get hashCode => Object.hash(
        expression,
        cachedAstJson,
        color,
        visible,
        strokeWidth,
        label,
      );

  @override
  String toString() =>
      'GraphFunction(expr: "$expression", visible: $visible, color: $color)';
}
