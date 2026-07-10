/// Comprehensive category for every token recognised by the [Lexer].
///
/// This enum covers the full mathematical expression grammar:
///   - **Literals**: numbers and variables
///   - **Constants**: π and e (Euler's number)
///   - **Operators**: arithmetic, function invocation grouping
///   - **Functions**: trig, logarithmic, root, and absolute value
///   - **Delimiters**: parentheses, argument separator
///   - **Equality**: for equation entry in the solver
///   - **Sentinel**: end-of-stream marker
enum TokenType {
  // ── Literals ─────────────────────────────────────
  /// A numeric literal (integer or floating-point, including scientific notation).
  number,

  /// A named variable (e.g. `x`, `y`, `theta`, `val`).
  variable,

  // ── Constants ────────────────────────────────────
  /// π — 3.14159…
  pi,

  /// e — Euler's number, 2.71828…
  euler,

  // ── Arithmetic Operators ─────────────────────────
  /// Addition `+`
  plus,

  /// Subtraction / negation `-`
  minus,

  /// Multiplication `*` (explicit, or implicit inserted by the lexer)
  star,

  /// Division `/`
  slash,

  /// Exponentiation `^`
  caret,

  // ── Functions ────────────────────────────────────
  /// Sine
  sin,

  /// Cosine
  cos,

  /// Tangent
  tan,

  /// Natural logarithm
  ln,

  /// Logarithm base-10
  log,

  /// Square root
  sqrt,

  /// Absolute value
  abs,

  /// Exponential `exp`
  exp,

  // ── Delimiters ───────────────────────────────────
  /// Left parenthesis `(`
  lParen,

  /// Right parenthesis `)`
  rParen,

  /// Comma `,` — separates function arguments
  comma,

  // ── Postfix Operators ────────────────────────────
  /// Factorial `!`
  factorial,

  /// Percent `%`
  percent,

  // ── Equation ─────────────────────────────────────
  /// Equals sign `=`
  equal,

  // ── Sentinel ─────────────────────────────────────
  /// End of the input stream — no more tokens.
  eof,
}

/// An immutable token produced by the [Lexer].
///
/// Every token carries:
///   - [type] — the semantic category ([TokenType])
///   - [value] — the original text slice from the expression
///   - [position] — zero-based character index in the source string
///
/// ## Dart 3 Features
/// - `final class` — no subclassing, guaranteeing immutability
/// - Overridden `==` and `hashCode` for use in pattern matching
///
/// ## Example
/// ```dart
/// const Token(type: TokenType.number, value: '3.14', position: 0)
/// ```
final class Token {
  /// The semantic category of this token.
  final TokenType type;

  /// The exact text span from the original expression.
  final String value;

  /// Zero-based character offset where this token starts in the source.
  final int position;

  const Token({
    required this.type,
    required this.value,
    required this.position,
  });

  /// Whether this token is the end-of-stream sentinel.
  bool get isEof => type == TokenType.eof;

  /// Whether this token represents a numeric or constant value
  /// that could participate in implicit multiplication.
  bool get isValueToken => switch (type) {
        TokenType.number ||
        TokenType.variable ||
        TokenType.pi ||
        TokenType.euler ||
        TokenType.rParen =>
          true,
        _ => false,
      };

  /// Whether this token starts an expression that can be
  /// implicitly multiplied (number, variable, paren, constant).
  bool get isExpressionStart => switch (type) {
        TokenType.number ||
        TokenType.variable ||
        TokenType.pi ||
        TokenType.euler ||
        TokenType.lParen ||
        TokenType.sin ||
        TokenType.cos ||
        TokenType.tan ||
        TokenType.ln ||
        TokenType.log ||
        TokenType.sqrt ||
        TokenType.abs ||
        TokenType.exp =>
          true,
        _ => false,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Token &&
          other.type == type &&
          other.value == value &&
          other.position == position);

  @override
  int get hashCode => Object.hash(type, value, position);

  @override
  String toString() =>
      'Token(${type.name}, "${value.isEmpty ? '' : value}" @ $position)';
}
