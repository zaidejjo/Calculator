import '../../core/errors/exceptions.dart';
import 'ast_node.dart';
import 'token.dart';

/// A Recursive-Descent Parser that consumes [Token] values from the [Lexer]
/// and produces a unified [AstNode] tree with correct algebraic precedence.
///
/// ## Precedence Table (highest → lowest)
///
/// | Level | Associativity | Operators          |
/// |-------|---------------|--------------------|
/// | 5     | —             | Primary (literals, constants, groups, function calls) |
/// | 4     | Right         | `^` (power)        |
/// | 3     | Right (prefix)| Unary `-` / `+`    |
/// | 2     | Left          | `*` / `/`          |
/// | 1     | Left          | `+` / `-`          |
///
/// ## Unary vs Binary Disambiguation
///
/// The `-` token is ambiguous — it can be unary negation or binary
/// subtraction.  The parser disambiguates by context:
///
/// - **Unary context**: expression start, after an operator, after `(`
/// - **Binary context**: after a value (number, variable, `)`, constant)
///
/// ## Error Handling
///
/// Every syntax violation throws [ParseException] with the exact
/// [ParseException.position] of the offending token, enabling
/// precise error highlighting in the UI.
class Parser {
  final List<Token> _tokens;
  int _pos = 0;

  Parser(this._tokens);

  // ── Convenience accessors ─────────────────────────

  Token get _current => _tokens[_pos];
  Token get _previous => _tokens[_pos - 1];
  bool get _isAtEnd => _current.isEof;

  // ── Entry Point ───────────────────────────────────

  /// Parses the full token stream and returns the root [AstNode].
  ///
  /// Throws [ParseException] on syntax errors.
  AstNode parse() {
    if (_tokens.isEmpty) {
      throw const ParseException('Empty expression', position: 0);
    }

    _pos = 0;
    final result = _parseAddition();

    // After consuming the full expression, we MUST be at EOF.
    if (!_isAtEnd) {
      throw ParseException(
        'Unexpected token "${_current.value}" after expression',
        position: _current.position,
      );
    }

    return result;
  }

  // ── Precedence Levels ─────────────────────────────

  /// Level 1 — Addition / Subtraction (lowest precedence, left-associative).
  ///
  /// Grammar: `multiplication (('+' | '-') multiplication)*`
  AstNode _parseAddition() {
    var left = _parseMultiplication();

    while (_current.type == TokenType.plus ||
        _current.type == TokenType.minus) {
      final op = _current.type == TokenType.plus
          ? BinaryOp.add
          : BinaryOp.subtract;
      _advance();
      final right = _parseMultiplication();
      left = BinaryOpNode(operator: op, left: left, right: right);
    }

    return left;
  }

  /// Level 2 — Multiplication / Division (left-associative).
  ///
  /// Grammar: `unary (('*' | '/') unary)*`
  AstNode _parseMultiplication() {
    var left = _parseUnary();

    while (_current.type == TokenType.star ||
        _current.type == TokenType.slash) {
      final op =
          _current.type == TokenType.star ? BinaryOp.multiply : BinaryOp.divide;
      _advance();
      final right = _parseUnary();
      left = BinaryOpNode(operator: op, left: left, right: right);
    }

    return left;
  }

  /// Level 3 — Unary prefix operators `-` and `+` (right-to-left).
  ///
  /// Handles chained unary operators: `--x` → `negate(negate(x))`.
  ///
  /// Grammar: `('-' | '+') unary | power`
  AstNode _parseUnary() {
    // Skip past unary tokens to detect negation chains.
    if (_current.type == TokenType.minus) {
      _advance();
      final operand = _parseUnary();
      return UnaryOpNode(operator: UnaryOp.negate, operand: operand);
    }

    if (_current.type == TokenType.plus) {
      _advance();
      final operand = _parseUnary();
      return UnaryOpNode(operator: UnaryOp.add, operand: operand);
    }

    return _parsePower();
  }

  /// Level 4 — Exponentiation `^` (right-associative) with
  /// postfix operators (`!` factorial, `%` percent) at higher
  /// precedence.
  ///
  /// Grammar: `postfix ('^' unary)?`
  ///   where `postfix` = `primary ('!' | '%')*`
  ///
  /// The right operand is parsed via `_parseUnary` (not `_parsePower`)
  /// to achieve right-associativity: `a^b^c` → `a^(b^c)`.
  ///
  /// Postfix operators bind tighter than `^`: `2^3!` → `2^(3!)`.
  AstNode _parsePower() {
    var left = _parsePrimary();

    // Handle postfix operators: factorial ! and percent %
    while (_current.type == TokenType.factorial ||
        _current.type == TokenType.percent) {
      final op = _current.type == TokenType.factorial
          ? UnaryOp.factorial
          : UnaryOp.percent;
      _advance();
      left = UnaryOpNode(operator: op, operand: left);
    }

    if (_current.type == TokenType.caret) {
      _advance();
      // Right-associative: recursing through _parseUnary → _parsePower
      // ensures deep nesting on the right side.
      final right = _parseUnary();
      left = BinaryOpNode(operator: BinaryOp.power, left: left, right: right);
    }

    return left;
  }

  /// Level 5 — Primary expressions (highest precedence).
  ///
  /// Grammar:
  /// ```
  /// primary ::= NUMBER
  ///           | VARIABLE
  ///           | CONSTANT (pi | euler)
  ///           | '(' addition ')'
  ///           | FUNCTION '(' arguments ')'
  /// ```
  AstNode _parsePrimary() {
    // ── Number literal ────────────────────────────────
    if (_current.type == TokenType.number) {
      final value = double.parse(_current.value);
      final node = NumberNode(value);
      _advance();
      return node;
    }

    // ── Variable or function call ────────────────────
    if (_current.type == TokenType.variable) {
      // If a variable is followed by '(' it is a function call
      // (e.g. max(1,2,3), f(x)). The lexer does NOT insert an
      // implicit '*' between variable and '('.
      if (_pos + 1 < _tokens.length &&
          _tokens[_pos + 1].type == TokenType.lParen) {
        return _parseFunctionCall();
      }

      final name = _current.value;
      final node = VariableNode(name);
      _advance();
      return node;
    }

    // ── Constants (π, e) ─────────────────────────────
    if (_current.type == TokenType.pi) {
      _advance();
      return const ConstantNode(ConstantType.pi);
    }

    if (_current.type == TokenType.euler) {
      _advance();
      return const ConstantNode(ConstantType.e);
    }

    // ── Function call ────────────────────────────────
    if (_current.type == TokenType.sin ||
        _current.type == TokenType.cos ||
        _current.type == TokenType.tan ||
        _current.type == TokenType.ln ||
        _current.type == TokenType.log ||
        _current.type == TokenType.sqrt ||
        _current.type == TokenType.abs ||
        _current.type == TokenType.exp) {
      return _parseFunctionCall();
    }

    // ── Parenthesised expression ──────────────────────
    if (_current.type == TokenType.lParen) {
      _advance(); // consume '('
      final inner = _parseAddition();
      _consume(
        TokenType.rParen,
        "Expected ')' to close parenthesised expression",
      );
      return inner;
    }

    // ── Nothing matched — syntax error ───────────────
    if (_isAtEnd) {
      throw const ParseException(
        'Unexpected end of expression — expected a number, variable, '
        'constant, or parenthesised expression',
        position: 0,
      );
    }

    throw ParseException(
      'Unexpected token "${_current.value}" — expected a number, variable, '
      'constant, or parenthesised expression',
      position: _current.position,
    );
  }

  // ── Function Call Parsing ─────────────────────────

  /// Parses a function call: `‹name› ( ‹arg› (',' ‹arg›)* )`.
  AstNode _parseFunctionCall() {
    final name = _current.value;
    _advance(); // consume function name token

    _consume(
      TokenType.lParen,
      "Expected '(' after function '$name'",
    );

    final args = _parseFunctionArguments();

    _consume(
      TokenType.rParen,
      "Expected ')' to close function '$name' arguments",
    );

    return FunctionNode(name, arguments: args);
  }

  /// Parses zero or more function arguments separated by commas.
  ///
  /// Grammar: `addition (',' addition)*`
  List<AstNode> _parseFunctionArguments() {
    // Handle zero-argument case: `f()`
    if (_current.type == TokenType.rParen) return const [];

    final args = <AstNode>[_parseAddition()];

    while (_current.type == TokenType.comma) {
      _advance(); // consume ','

      // Disallow trailing comma: `f(x,)`
      if (_current.type == TokenType.rParen) {
        throw ParseException(
          'Trailing comma in function arguments is not allowed',
          position: _current.position,
        );
      }

      args.add(_parseAddition());
    }

    return args;
  }

  // ── Token Helpers ─────────────────────────────────

  void _advance() => _pos++;

  /// Consumes the current token only if it matches [type].
  /// Throws [ParseException] with [message] otherwise.
  Token _consume(TokenType type, String message) {
    if (_current.type == type) {
      final token = _current;
      _advance();
      return token;
    }
    throw ParseException(message, position: _current.position);
  }
}
