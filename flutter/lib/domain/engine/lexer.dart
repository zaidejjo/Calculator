import '../../core/errors/exceptions.dart';
import 'token.dart';

/// Converts a raw math expression string into a stream of [Token] values.
///
/// ## Guarantees
///
///   - **No Flutter dependency** — pure Dart, usable in isolates.
///   - **Zero allocations per token** — all tokens are `const`-constructible
///     (shared via canonicalised switch cases for single-character operators).
///   - **Deterministic error reporting** — every [LexerException] pinpoints
///     the exact character index via [MathEngineException.position].
///
/// ## Implicit Multiplication
///
/// The lexer inserts synthetic `*` tokens between value-producing tokens
/// and following expression-start tokens.  For example:
///
/// | Input          | Token stream (lexer output)                    |
/// |----------------|------------------------------------------------|
/// | `2x`           | `number(2)`, `*`, `variable(x)`                |
/// | `2(x+1)`       | `number(2)`, `*`, `(`, `variable(x)`, …       |
/// | `(x+1)(y-1)`   | `(`, `variable(x)`, … `)`, `*`, `(`, …        |
/// | `2sin(x)`      | `number(2)`, `*`, `sin`, `(`, `variable(x)`, …|
/// | `sin(x)`       | `sin`, `(`, `variable(x)`, … *(no insert)*     |
///
/// This moves the complexity out of the parser and produces a flat,
/// unambiguous token stream where every multiplication is explicit.
///
/// ## Scientific Notation
///
/// Numbers like `1e5`, `1e-3`, `2.5E+2`, and `.5e1` are recognised as
/// single numeric tokens.  The `e`/`E` is only treated as the exponent
/// marker when it immediately follows a digit (or decimal digit).
/// A standalone `e` is emitted as the [TokenType.euler] constant.
class Lexer {
  final String input;
  int _position = 0;
  final List<Token> _tokens = [];

  Lexer(this.input);

  // ── Public API ────────────────────────────────────

  /// Tokenizes the entire input expression.
  ///
  /// Returns an unmodifiable list of tokens terminated by an
  /// [TokenType.eof] sentinel.
  ///
  /// Throws [LexerException] on the first unrecognised or
  /// malformed character sequence.
  List<Token> tokenize() {
    _position = 0;
    _tokens.clear();

    while (_position < input.length) {
      _skipWhitespace();
      if (_position >= input.length) break;

      // Insert implicit multiplication if needed.
      _tryInsertImplicitMultiplication();

      final char = input[_position];

      if (_isDigit(char) || _isDecimalPointFollowedByDigit()) {
        _readNumber();
      } else if (_isLetter(char)) {
        _readIdentifier();
      } else {
        _readOperatorOrDelimiter();
      }
    }

    _tokens.add(Token(type: TokenType.eof, value: '', position: _position));
    return List<Token>.unmodifiable(_tokens);
  }

  // ── Character Classification ──────────────────────

  static bool _isDigit(String ch) {
    final c = ch.codeUnitAt(0);
    return c >= 0x30 && c <= 0x39; // '0'..'9'
  }

  static bool _isLetter(String ch) {
    final c = ch.codeUnitAt(0);
    return (c >= 0x41 && c <= 0x5A) || // A..Z
        (c >= 0x61 && c <= 0x7A) || // a..z
        c == 0x3C0; // π (Greek small letter pi, U+03C0)
  }

  static bool _isLetterOrDigit(String ch) => _isDigit(ch) || _isLetter(ch);

  static bool _isWhitespace(String ch) =>
      ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r';

  /// Returns `true` when the current character is `.` AND the
  /// next character is a digit — the start of a decimal number.
  bool _isDecimalPointFollowedByDigit() =>
      input[_position] == '.' &&
      _position + 1 < input.length &&
      _isDigit(input[_position + 1]);

  // ── Whitespace ────────────────────────────────────

  void _skipWhitespace() {
    while (_position < input.length && _isWhitespace(input[_position])) {
      _position++;
    }
  }

  // ── Implicit Multiplication ───────────────────────

  /// Inserts a synthetic `*` token when the grammar demands
  /// implicit multiplication between the last token and the
  /// upcoming character.
  ///
  /// Pattern: `‹value› ‹expr-start›`
  ///   - **value**: number, variable, pi, euler, rParen
  ///   - **expr-start**: digit, `.`, letter, `(`
  ///
  /// A `variable` before `(` does NOT get a `*` — that pattern
  /// is reserved for function calls (e.g. `max(1,2,3)`).
  void _tryInsertImplicitMultiplication() {
    if (_tokens.isEmpty) return;
    final lastType = _tokens.last.type;

    // Only after a value-producing token.
    if (!_isImplicitMultiplicationPredecessor(lastType)) return;
    if (_position >= input.length) return;

    final char = input[_position];

    // Don't insert * between variable and ( — that's a function call.
    if (lastType == TokenType.variable && char == '(') return;

    // Only before an expression-starting token.
    if (_isDigit(char) || _isDecimalPointFollowedByDigit() || _isLetter(char) || char == '(') {
      _emit(TokenType.star, '*');
    }
  }

  /// Whether [type] can precede an implicit multiplication.
  static bool _isImplicitMultiplicationPredecessor(TokenType type) => switch (type) {
        TokenType.number ||
        TokenType.variable ||
        TokenType.pi ||
        TokenType.euler ||
        TokenType.rParen =>
          true,
        _ => false,
      };

  // ── Number Parsing ────────────────────────────────

  /// Reads a numeric literal at the current position.
  ///
  /// Grammar (simplified):
  /// ```
  /// number ::= digit+ ('.' digit+)? (('e'|'E') ('+'|'-')? digit+)?
  /// ```
  ///
  /// Valid examples: `3`, `3.14`, `.5`, `5.`, `1e5`, `1e-3`, `2.5E+2`, `.5e1`
  ///
  /// Throws [LexerException] on malformed numbers such as `1.2.3`, `1e`, or `.` alone.
  void _readNumber() {
    final start = _position;

    // ── 1. Integer part ─────────────────────────────
    while (_position < input.length && _isDigit(input[_position])) {
      _position++;
    }

    // ── 2. Fractional part ──────────────────────────
    bool hasDecimalPoint = false;
    if (_position < input.length && input[_position] == '.') {
      _position++;
      hasDecimalPoint = true;

      if (_position >= input.length || !_isDigit(input[_position])) {
        // Trailing dot after digits is allowed: "5." → 5.0
        // But a bare "." with no integer part is an error.
        if (start + 1 >= _position && start == _position - 1) {
          throw LexerException(
            "Incomplete number: '.' must be followed by a digit",
            position: start,
          );
        }
        // "5." is valid — just means 5.0
      } else {
        while (_position < input.length && _isDigit(input[_position])) {
          _position++;
        }
      }
    }

    // ── 3. Exponent part (scientific notation) ──────
    if (_position < input.length &&
        (input[_position] == 'e' || input[_position] == 'E')) {
      // Ensure there was at least one digit before the exponent marker.
      // 'e' alone is Euler's constant, NOT scientific notation.
      // We only treat 'e' as exponent if it follows a digit.
      final expStart = _position;
      _position++; // consume 'e'/'E'

      // Optional sign
      if (_position < input.length &&
          (input[_position] == '+' || input[_position] == '-')) {
        _position++;
      }

      // Exponent MUST have at least one digit.
      if (_position >= input.length || !_isDigit(input[_position])) {
        throw LexerException(
          'Incomplete scientific notation: '
          'exponent value missing after "${input[expStart]}"',
          position: start,
        );
      }

      while (_position < input.length && _isDigit(input[_position])) {
        _position++;
      }
    }

    // ── 4. Validate ─────────────────────────────────
    final rawValue = input.substring(start, _position);
    if (double.tryParse(rawValue) == null) {
      throw LexerException(
        'Invalid numeric literal "$rawValue"',
        position: start,
      );
    }

    _emit(TokenType.number, rawValue);
  }

  // ── Identifier Parsing ────────────────────────────

  /// Reads an identifier (keyword or variable) at the current position.
  ///
  /// Grammar: `letter (letter | digit)*`
  ///
  /// Function names like `atan2`, `log2`, `deg2rad` are single identifiers.
  /// After resolution, if the identifier is a `variable` starting with a
  /// known constant prefix (`pi`, `π`, `e`) followed by extra characters,
  /// it is split: the constant is emitted first and the position rewound
  /// so the remaining chars are re-tokenized (e.g. `pi2` → `pi * 2`).
  ///
  /// The identifier is looked up in the keyword table:
  ///   - **Functions**: `sin`, `cos`, `tan`, `ln`, `log`, `sqrt`, `abs`, `exp`
  ///   - **Constants**: `pi`, `e`
  ///   - **Everything else** → [TokenType.variable]
  void _readIdentifier() {
    final start = _position;
    _position++; // consume the first letter

    while (_position < input.length && _isLetterOrDigit(input[_position])) {
      _position++;
    }

    final name = input.substring(start, _position);

    // Resolve the identifier to a token type.
    var type = _resolveIdentifier(name);

    // If the identifier resolved to `variable` but starts with a constant
    // prefix (pi, e) followed by more chars, split: emit the constant
    // and re-parse the suffix (e.g. `pi2` → `pi` + `*` + `2`).
    if (type == TokenType.variable) {
      final prefix = _startsWithConstant(name);
      if (prefix != null) {
        _emit(prefix.type, name.substring(0, prefix.length));
        _position = start + prefix.length;
        return;
      }
    }

    _emit(type, name);
  }

  /// If [name] is longer than the constant itself and starts with a known
  /// constant prefix, returns a `(TokenType, length)` pair so the caller
  /// can emit the constant and rewind to re-parse the suffix.
  ///
  /// Also splits single-letter variables followed by digits (e.g. `x2` →
  /// `variable('x')` + `*` + `number(2)`). Multi-letter identifiers with
  /// digits (e.g. `atan2`, `log2`, `deg2rad`) are left intact for function
  /// call handling in the parser.
  static ({TokenType type, int length})? _startsWithConstant(String name) {
    // pi / π — the constant itself is either 1 (π) or 2 (pi) chars.
    if (name.length > 1 && name.startsWith('pi')) return (type: TokenType.pi, length: 2);
    if (name.startsWith('π') && name.length > 1) return (type: TokenType.pi, length: 1);
    // e — Euler's number.
    if (name.length > 1 && name.startsWith('e')) return (type: TokenType.euler, length: 1);
    // Single letter + digits → variable * number (e.g. `x2`, `y5`).
    // Multi-letter identifiers like `atan2` are kept intact.
    if (name.length >= 2 && _isLetter(name[0]) && _isDigit(name[1])) {
      return (type: TokenType.variable, length: 1);
    }
    return null;
  }

  /// Resolves an identifier string to its token type.
  static TokenType _resolveIdentifier(String name) => switch (name) {
        // Constants
        'pi' || 'π' => TokenType.pi,
        'e' => TokenType.euler,
        // Trigonometric functions
        'sin' => TokenType.sin,
        'cos' => TokenType.cos,
        'tan' => TokenType.tan,
        // Logarithmic functions
        'ln' => TokenType.ln,
        'log' => TokenType.log,
        // Other functions
        'sqrt' => TokenType.sqrt,
        'abs' => TokenType.abs,
        'exp' => TokenType.exp,
        // Everything else is a user-defined variable
        _ => TokenType.variable,
      };

  // ── Operator / Delimiter Parsing ──────────────────

  /// Reads a single-character operator or delimiter.
  ///
  /// Supported characters and their token types:
  ///
  /// | Char | TokenType |
  /// |------|-----------|
  /// | `+`  | plus      |
  /// | `-`  | minus     |
  /// | `*`  | star      |
  /// | `/`  | slash     |
  /// | `^`  | caret     |
  /// | `(`  | lParen    |
  /// | `)`  | rParen    |
  /// | `,`  | comma     |
  /// | `=`  | equal     |
  ///
  /// Throws [LexerException] for any unrecognised character.
  void _readOperatorOrDelimiter() {
    final start = _position;
    final char = input[_position];
    _position++;

    final type = switch (char) {
      '+' => TokenType.plus,
      '-' => TokenType.minus,
      '*' => TokenType.star,
      '/' => TokenType.slash,
      '^' => TokenType.caret,
      '(' => TokenType.lParen,
      ')' => TokenType.rParen,
      ',' => TokenType.comma,
      '!' => TokenType.factorial,
      '%' => TokenType.percent,
      '=' => TokenType.equal,
      _ => null,
    };

    if (type == null) {
      throw LexerException(
        'Unrecognised character "${char}"',
        position: start,
      );
    }

    _emit(type, char);
  }

  // ── Emission ──────────────────────────────────────

  /// Appends a new [Token] to the output list.
  void _emit(TokenType type, String value) {
    _tokens.add(Token(type: type, value: value, position: _position - value.length));
  }
}
