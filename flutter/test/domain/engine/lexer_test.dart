// Domain-layer pure Dart test — run with `dart test` or `flutter test`.
// Since the lexer has zero Flutter dependency, `package:test` suffices.

import 'package:test/test.dart';

// We import via relative paths since the test runner resolves from the
// project root through the test's location.
import '../../../lib/domain/engine/token.dart';
import '../../../lib/domain/engine/lexer.dart';
import '../../../lib/core/errors/exceptions.dart';

void main() {
  group('Lexer — basic expressions', () {
    late Lexer lexer;

    setUp(() {
      lexer = Lexer('');
    });

    test('empty input produces only EOF', () {
      final tokens = Lexer('').tokenize();
      expect(tokens.length, 1);
      expect(tokens.first.type, TokenType.eof);
    });

    test('whitespace-only input produces only EOF', () {
      final tokens = Lexer('   \t\n\r  ').tokenize();
      expect(tokens.length, 1);
      expect(tokens.first.type, TokenType.eof);
    });

    test('single number', () {
      final tokens = Lexer('42').tokenize();
      expect(tokens, hasLength(2));
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '42');
      expect(tokens[0].position, 0);
    });

    test('simple addition', () {
      final tokens = Lexer('1+2').tokenize();
      expect(tokens, hasLength(4));
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '1');
      expect(tokens[1].type, TokenType.plus);
      expect(tokens[2].type, TokenType.number);
      expect(tokens[2].value, '2');
      expect(tokens[3].type, TokenType.eof);
    });

    test('spaces between tokens are ignored', () {
      final tokens = Lexer('3 + 4').tokenize();
      expect(tokens, hasLength(4));
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '3');
      expect(tokens[1].type, TokenType.plus);
      expect(tokens[2].type, TokenType.number);
      expect(tokens[2].value, '4');
    });

    test('all arithmetic operators', () {
      final tokens = Lexer('+ - * / ^').tokenize();
      final ops = tokens.where((t) => t.type != TokenType.eof).toList();
      expect(ops.map((t) => t.type), [
        TokenType.plus,
        TokenType.minus,
        TokenType.star,
        TokenType.slash,
        TokenType.caret,
      ]);
    });

    test('parentheses', () {
      final tokens = Lexer('()').tokenize();
      expect(tokens[0].type, TokenType.lParen);
      expect(tokens[1].type, TokenType.rParen);
    });

    test('comma separator', () {
      final tokens = Lexer(',').tokenize();
      expect(tokens[0].type, TokenType.comma);
    });

    test('equals sign', () {
      final tokens = Lexer('=').tokenize();
      expect(tokens[0].type, TokenType.equal);
    });
  });

  group('Lexer — variables and constants', () {
    test('single variable x', () {
      final tokens = Lexer('x').tokenize();
      expect(tokens[0].type, TokenType.variable);
      expect(tokens[0].value, 'x');
    });

    test('multiple variables', () {
      final tokens = Lexer('x y t').tokenize();
      final vars =
          tokens.where((t) => t.type == TokenType.variable).toList();
      expect(vars, hasLength(3));
      expect(vars.map((t) => t.value), ['x', 'y', 't']);
    });

    test('multi-letter variable names', () {
      final tokens = Lexer('val theta count').tokenize();
      final vars =
          tokens.where((t) => t.type == TokenType.variable).toList();
      expect(vars, hasLength(3));
      expect(vars[0].value, 'val');
      expect(vars[1].value, 'theta');
      expect(vars[2].value, 'count');
    });

    test('pi constant', () {
      final tokens = Lexer('pi').tokenize();
      expect(tokens[0].type, TokenType.pi);
      expect(tokens[0].value, 'pi');
    });

    test('unicode pi constant', () {
      final tokens = Lexer('π').tokenize();
      expect(tokens[0].type, TokenType.pi);
      expect(tokens[0].value, 'π');
    });

    test('e constant (Euler)', () {
      final tokens = Lexer('e').tokenize();
      expect(tokens[0].type, TokenType.euler);
      expect(tokens[0].value, 'e');
    });

    test('mixed identifiers: e vs e5', () {
      // 'e' alone → Euler constant
      // 'e5' → variable (identifier with digits stays together;
      //   but it starts with 'e' → split into euler + number 5)
      final tokens = Lexer('e + e5').tokenize();
      expect(tokens[0].type, TokenType.euler);
      expect(tokens[0].value, 'e');
      expect(tokens[2].type, TokenType.euler);
      expect(tokens[2].value, 'e');
      expect(tokens[3].type, TokenType.star); // implicit *
      expect(tokens[4].type, TokenType.number);
      expect(tokens[4].value, '5');
    });
  });

  group('Lexer — functions', () {
    test('sin function', () {
      final tokens = Lexer('sin(x)').tokenize();
      expect(tokens[0].type, TokenType.sin);
      expect(tokens[0].value, 'sin');
      expect(tokens[1].type, TokenType.lParen);
      expect(tokens[2].type, TokenType.variable);
      expect(tokens[2].value, 'x');
      expect(tokens[3].type, TokenType.rParen);
    });

    test('all function names', () {
      final tokens = Lexer('sin cos tan ln log sqrt abs exp').tokenize();
      final fns = tokens.where((t) => t.type != TokenType.eof).toList();
      expect(fns.map((t) => t.type), [
        TokenType.sin,
        TokenType.cos,
        TokenType.tan,
        TokenType.ln,
        TokenType.log,
        TokenType.sqrt,
        TokenType.abs,
        TokenType.exp,
      ]);
    });

    test('nested functions', () {
      final tokens = Lexer('sin(cos(x))').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.sin,
        TokenType.lParen,
        TokenType.cos,
        TokenType.lParen,
        TokenType.variable,
        TokenType.rParen,
        TokenType.rParen,
        TokenType.eof,
      ]);
    });
  });

  group('Lexer — implicit multiplication', () {
    test('number followed by variable → insert star', () {
      final tokens = Lexer('2x').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.number,
        TokenType.star,
        TokenType.variable,
        TokenType.eof,
      ]);
    });

    test('number followed by parenthesis → insert star', () {
      final tokens = Lexer('2(x+1)').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.number,
        TokenType.star,
        TokenType.lParen,
        TokenType.variable,
        TokenType.plus,
        TokenType.number,
        TokenType.rParen,
        TokenType.eof,
      ]);
    });

    test('paren followed by paren → insert star', () {
      final tokens = Lexer('(a+b)(c+d)').tokenize();
      final types = tokens.map((t) => t.type).toList();
      final starIdx = types.indexOf(TokenType.star);
      expect(starIdx, greaterThan(0));
      expect(types[starIdx - 1], TokenType.rParen);
      expect(types[starIdx + 1], TokenType.lParen);
    });

    test('number followed by function → insert star', () {
      final tokens = Lexer('2sin(x)').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.number,
        TokenType.star,
        TokenType.sin,
        TokenType.lParen,
        TokenType.variable,
        TokenType.rParen,
        TokenType.eof,
      ]);
    });

    test('variable followed by number → insert star', () {
      final tokens = Lexer('x2').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.variable,
        TokenType.star,
        TokenType.number,
        TokenType.eof,
      ]);
    });

    test('pi followed by number → insert star', () {
      final tokens = Lexer('π2').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.pi,
        TokenType.star,
        TokenType.number,
        TokenType.eof,
      ]);
    });

    test('function call does NOT insert star before (', () {
      final tokens = Lexer('sin(x)').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.sin,
        TokenType.lParen,
        TokenType.variable,
        TokenType.rParen,
        TokenType.eof,
      ]);
    });
  });

  group('Lexer — floating point and scientific notation', () {
    test('decimal number', () {
      final tokens = Lexer('3.14').tokenize();
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '3.14');
    });

    test('decimal starting with dot', () {
      final tokens = Lexer('.5').tokenize();
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '.5');
    });

    test('trailing dot is valid', () {
      final tokens = Lexer('5.').tokenize();
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '5.');
    });

    test('positive exponent (lowercase e)', () {
      final tokens = Lexer('1e5').tokenize();
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '1e5');
    });

    test('negative exponent (uppercase E)', () {
      final tokens = Lexer('2.5E-3').tokenize();
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '2.5E-3');
    });

    test('positive exponent with explicit plus', () {
      final tokens = Lexer('1e+2').tokenize();
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '1e+2');
    });

    test('decimal with exponent', () {
      final tokens = Lexer('.5e1').tokenize();
      expect(tokens[0].type, TokenType.number);
      expect(tokens[0].value, '.5e1');
    });
  });

  group('Lexer — error handling', () {
    test('unrecognised character throws LexerException', () {
      expect(
        () => Lexer('2 @ 3').tokenize(),
        throwsA(isA<LexerException>()),
      );
    });

    test('LexerException has correct position', () {
      try {
        Lexer('2 + @ + 3').tokenize();
        fail('Expected LexerException');
      } on LexerException catch (e) {
        // The '@' is at position 4 (0-indexed: '2', ' ', '+', ' ', '@')
        expect(e.position, 4);
      }
    });

    test('bare dot throws LexerException', () {
      expect(
        () => Lexer('.').tokenize(),
        throwsA(isA<LexerException>()),
      );
    });

    test('incomplete scientific notation throws', () {
      expect(
        () => Lexer('1e').tokenize(),
        throwsA(isA<LexerException>()),
      );
      expect(
        () => Lexer('1E+').tokenize(),
        throwsA(isA<LexerException>()),
      );
    });

    test('multiple decimal points: 1.2.3 becomes implicit multiply', () {
      // 1.2 followed by .3: the lexer inserts implicit * between them.
      final tokens = Lexer('1.2.3').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.number,
        TokenType.star,
        TokenType.number,
        TokenType.eof,
      ]);
    });
  });

  group('Lexer — complex expressions', () {
    test('quadratic formula expression', () {
      final tokens =
          Lexer('(-b + sqrt(b^2 - 4*a*c)) / (2*a)').tokenize();
      final types = tokens.map((t) => t.type).toList();
      // Verify structure
      expect(types.contains(TokenType.sqrt), true);
      expect(types.contains(TokenType.caret), true);
      expect(types.contains(TokenType.star), true);
    });

    test('trigonometric expression', () {
      final tokens = Lexer('sin(pi/2)').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.sin,
        TokenType.lParen,
        TokenType.pi,
        TokenType.slash,
        TokenType.number,
        TokenType.rParen,
        TokenType.eof,
      ]);
    });

    test('complex number expression', () {
      // 3i becomes 3 * i due to implicit multiplication
      final tokens = Lexer('2 + 3i').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.number,
        TokenType.plus,
        TokenType.number,
        TokenType.star, // implicit * between 3 and i
        TokenType.variable, // 'i' is treated as a variable
        TokenType.eof,
      ]);
      expect(tokens[4].value, 'i');
    });

    test('exponential expression', () {
      final tokens = Lexer('exp(x) + log(x)').tokenize();
      final types = tokens.map((t) => t.type).toList();
      expect(types, [
        TokenType.exp,
        TokenType.lParen,
        TokenType.variable,
        TokenType.rParen,
        TokenType.plus,
        TokenType.log,
        TokenType.lParen,
        TokenType.variable,
        TokenType.rParen,
        TokenType.eof,
      ]);
    });

    test('full expression with implicit multiplication', () {
      final tokens = Lexer('2x^3 + 3sin(pi)').tokenize();
      final types = tokens.map((t) => t.type).toList();
      // 2 * x ^ 3 + 3 * sin ( pi )
      expect(types, [
        TokenType.number,  // 2
        TokenType.star,    // *
        TokenType.variable, // x
        TokenType.caret,   // ^
        TokenType.number,  // 3
        TokenType.plus,    // +
        TokenType.number,  // 3
        TokenType.star,    // *
        TokenType.sin,     // sin
        TokenType.lParen,  // (
        TokenType.pi,      // pi
        TokenType.rParen,  // )
        TokenType.eof,
      ]);
    });
  });

  group('Token — value object semantics', () {
    test('tokens with same values are equal', () {
      const a = Token(type: TokenType.number, value: '42', position: 0);
      const b = Token(type: TokenType.number, value: '42', position: 0);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('tokens with different values are not equal', () {
      const a = Token(type: TokenType.number, value: '42', position: 0);
      const b = Token(type: TokenType.number, value: '43', position: 0);
      expect(a, isNot(equals(b)));
    });

    test('tokens with different positions are not equal', () {
      const a = Token(type: TokenType.number, value: '42', position: 0);
      const b = Token(type: TokenType.number, value: '42', position: 5);
      expect(a, isNot(equals(b)));
    });

    test('isValueToken returns true for value tokens', () {
      const number = Token(type: TokenType.number, value: '1', position: 0);
      const variable = Token(type: TokenType.variable, value: 'x', position: 0);
      const pi = Token(type: TokenType.pi, value: 'pi', position: 0);
      const euler = Token(type: TokenType.euler, value: 'e', position: 0);
      const rParen = Token(type: TokenType.rParen, value: ')', position: 0);
      expect(number.isValueToken, isTrue);
      expect(variable.isValueToken, isTrue);
      expect(pi.isValueToken, isTrue);
      expect(euler.isValueToken, isTrue);
      expect(rParen.isValueToken, isTrue);
    });

    test('isValueToken returns false for non-value tokens', () {
      const plus = Token(type: TokenType.plus, value: '+', position: 0);
      const sin = Token(type: TokenType.sin, value: 'sin', position: 0);
      const lParen = Token(type: TokenType.lParen, value: '(', position: 0);
      expect(plus.isValueToken, isFalse);
      expect(sin.isValueToken, isFalse);
      expect(lParen.isValueToken, isFalse);
    });

    test('toString produces readable output', () {
      const token = Token(type: TokenType.number, value: '42', position: 0);
      expect(token.toString(), contains('number'));
      expect(token.toString(), contains('42'));
      expect(token.toString(), contains('@ 0'));
    });
  });

  group('TokenType — exhaustive coverage', () {
    // Ensure every enum value is constructible and has the expected name.
    test('all enum values are defined', () {
      expect(TokenType.values, hasLength(24));
      expect(TokenType.number.name, 'number');
      expect(TokenType.variable.name, 'variable');
      expect(TokenType.pi.name, 'pi');
      expect(TokenType.euler.name, 'euler');
      expect(TokenType.plus.name, 'plus');
      expect(TokenType.minus.name, 'minus');
      expect(TokenType.star.name, 'star');
      expect(TokenType.slash.name, 'slash');
      expect(TokenType.caret.name, 'caret');
      expect(TokenType.sin.name, 'sin');
      expect(TokenType.cos.name, 'cos');
      expect(TokenType.tan.name, 'tan');
      expect(TokenType.ln.name, 'ln');
      expect(TokenType.log.name, 'log');
      expect(TokenType.sqrt.name, 'sqrt');
      expect(TokenType.abs.name, 'abs');
      expect(TokenType.exp.name, 'exp');
      expect(TokenType.lParen.name, 'lParen');
      expect(TokenType.rParen.name, 'rParen');
      expect(TokenType.comma.name, 'comma');
      expect(TokenType.equal.name, 'equal');
      expect(TokenType.eof.name, 'eof');
    });
  });
}
