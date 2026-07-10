import '../../core/errors/exceptions.dart';
import '../models/calculation.dart';

/// Evaluation context for the [Evaluator].
///
/// Carries all runtime state needed to evaluate an expression:
///   - **variables**: a named mapping (e.g. `x → 3.14`, `y → 2.0`)
///   - **angleMode**: whether trig functions interpret numeric arguments
///     as degrees or radians
///
/// ## Example
/// ```dart
/// final ctx = EvaluationContext(
///   variables: {'x': 1.5, 'y': -2.0},
///   angleMode: AngleMode.radians,
/// );
/// ```
class EvaluationContext {
  /// Variable bindings available during evaluation.
  final Map<String, double> variables;

  /// Angle mode for trigonometric function interpretation.
  final AngleMode angleMode;

  const EvaluationContext({
    this.variables = const {},
    this.angleMode = AngleMode.radians,
  });

  /// Resolves a variable name to its numeric value.
  ///
  /// Throws [EvaluationException] if the variable is not defined
  /// in this context.
  double resolveVariable(String name) {
    final value = variables[name];
    if (value == null) {
      throw EvaluationException(
        'Undefined variable "$name"',
        position: null,
      );
    }
    return value;
  }

  /// Returns a copy of this context with the given fields replaced.
  EvaluationContext copyWith({
    Map<String, double>? variables,
    AngleMode? angleMode,
  }) =>
      EvaluationContext(
        variables: variables ?? this.variables,
        angleMode: angleMode ?? this.angleMode,
      );

  /// Creates a new context from this one, adding or updating [vars].
  EvaluationContext withVariables(Map<String, double> vars) =>
      copyWith(variables: {...variables, ...vars});

  /// Creates an empty context with the given [angleMode].
  static const EvaluationContext empty = EvaluationContext();

  /// Creates a context pre-populated with a single variable [name] = [value].
  factory EvaluationContext.withVariable(String name, double value,
      {AngleMode angleMode = AngleMode.radians}) =>
      EvaluationContext(
        variables: {name: value},
        angleMode: angleMode,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvaluationContext &&
          _mapEquals(other.variables, variables) &&
          other.angleMode == angleMode);

  @override
  int get hashCode => Object.hash(Object.hashAll(variables.entries), angleMode);

  @override
  String toString() =>
      'EvaluationContext(vars: $variables, $angleMode)';

  static bool _mapEquals(Map<String, double> a, Map<String, double> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
