/// Base exception for all math engine errors.
///
/// Unlike [Failure] (which crosses BLoC boundaries), exceptions are
/// **synchronous throw-catch** mechanisms used inside the domain layer.
/// They are never exposed to the UI directly.
class MathEngineException implements Exception {
  final String message;
  final String? expression;
  final int? position; // Character position in the expression (if known)

  const MathEngineException(
    this.message, {
    this.expression,
    this.position,
  });

  @override
  String toString() {
    final buf = StringBuffer('MathEngineException: $message');
    if (expression != null) buf.write(' (expr: "$expression")');
    if (position != null) buf.write(' at position $position');
    return buf.toString();
  }
}

/// Thrown when the lexer encounters an unrecognised character.
class LexerException extends MathEngineException {
  const LexerException(
    super.message, {
    super.expression,
    super.position,
  });
}

/// Thrown when the parser encounters a syntax error.
class ParseException extends MathEngineException {
  const ParseException(
    super.message, {
    super.expression,
    super.position,
  });
}

/// Thrown when an evaluator encounters a domain error.
class EvaluationException extends MathEngineException {
  const EvaluationException(
    super.message, {
    super.expression,
    super.position,
  });
}

/// Thrown when the solver fails to converge.
class SolverException extends MathEngineException {
  const SolverException(
    super.message, {
    super.expression,
    super.position,
  });
}
