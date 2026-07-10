/// Sealed class hierarchy for application-level failures.
///
/// Each [Failure] is an immutable, equatable value object that
/// represents *why* an operation failed.  BLoC states carry
/// a [Failure] in their error variant, and the UI layer maps
/// each failure type to a user-facing error message.
sealed class Failure {
  const Failure();

  /// Human-readable description of what went wrong.
  String get message;
}

/// Thrown when the math expression parser cannot tokenise the input.
final class ParseFailure extends Failure {
  final String input;
  final String detail;
  const ParseFailure(this.input, {this.detail = ''});

  @override
  String get message {
    if (detail.isNotEmpty) return detail;
    return 'Cannot parse expression: "$input"';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParseFailure && other.input == input && other.detail == detail);

  @override
  int get hashCode => Object.hash(input, detail);

  @override
  String toString() => 'ParseFailure("$input", detail: "$detail")';
}

/// Thrown when evaluation produces an error (domain error, overflow, etc.).
final class EvaluationFailure extends Failure {
  final String expression;
  final String detail;
  const EvaluationFailure(this.expression, {this.detail = ''});

  @override
  String get message {
    if (detail.isNotEmpty) return detail;
    return 'Evaluation error for "$expression"';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EvaluationFailure &&
          other.expression == expression &&
          other.detail == detail);

  @override
  int get hashCode => Object.hash(expression, detail);

  @override
  String toString() => 'EvaluationFailure("$expression", detail: "$detail")';
}

/// Thrown when the solver cannot find a root.
final class SolverFailure extends Failure {
  final String method;
  final String detail;
  const SolverFailure(this.method, {this.detail = ''});

  @override
  String get message {
    if (detail.isNotEmpty) return detail;
    return '$method solver failed to converge';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SolverFailure &&
          other.method == method &&
          other.detail == detail);

  @override
  int get hashCode => Object.hash(method, detail);

  @override
  String toString() => 'SolverFailure($method, detail: "$detail")';
}

/// Thrown when graph sampling produces no valid points.
final class GraphSamplingFailure extends Failure {
  final String expression;
  final String detail;
  const GraphSamplingFailure(this.expression, {this.detail = ''});

  @override
  String get message {
    if (detail.isNotEmpty) return detail;
    return 'No valid sample points for "$expression"';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GraphSamplingFailure &&
          other.expression == expression &&
          other.detail == detail);

  @override
  int get hashCode => Object.hash(expression, detail);

  @override
  String toString() =>
      'GraphSamplingFailure("$expression", detail: "$detail")';
}

/// Thrown when database operations fail (corrupt DB, disk full, etc.).
final class DatabaseFailure extends Failure {
  final String operation;
  final String detail;
  const DatabaseFailure(this.operation, {this.detail = ''});

  @override
  String get message {
    if (detail.isNotEmpty) return detail;
    return 'Database error during $operation';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DatabaseFailure &&
          other.operation == operation &&
          other.detail == detail);

  @override
  int get hashCode => Object.hash(operation, detail);

  @override
  String toString() =>
      'DatabaseFailure($operation, detail: "$detail")';
}

/// Generic/unexpected error.
final class UnknownFailure extends Failure {
  final String detail;
  const UnknownFailure([this.detail = 'An unexpected error occurred']);

  @override
  String get message => detail;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnknownFailure && other.detail == detail);

  @override
  int get hashCode => detail.hashCode;

  @override
  String toString() => 'UnknownFailure("$detail")';
}
