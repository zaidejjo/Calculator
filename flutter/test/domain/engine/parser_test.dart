import 'dart:convert';

import 'package:test/test.dart';

import '../../../lib/core/errors/exceptions.dart';
import '../../../lib/domain/engine/ast_node.dart';
import '../../../lib/domain/engine/lexer.dart';
import '../../../lib/domain/engine/parser.dart';
import '../../../lib/domain/engine/token.dart';

/// Helper: tokenise then parse [input].
AstNode parse(String input) =>
    Parser(Lexer(input).tokenize()).parse();

/// Helper: wrap [AstNode] in a [BinaryOpNode] if not null.
BinaryOpNode bin(BinaryOp op, AstNode l, AstNode r) =>
    BinaryOpNode(operator: op, left: l, right: r);

UnaryOpNode uni(UnaryOp op, AstNode o) =>
    UnaryOpNode(operator: op, operand: o);

void main() {
  // ════════════════════════════════════════════════════════════════════
  // AST NODE TESTS
  // ════════════════════════════════════════════════════════════════════

  group('AstNode — construction and equality', () {
    test('NumberNode with same value is equal', () {
      expect(const NumberNode(3.14), equals(const NumberNode(3.14)));
    });

    test('NumberNode with different value is not equal', () {
      expect(const NumberNode(3.14), isNot(equals(const NumberNode(2.72))));
    });

    test('VariableNode with same name is equal', () {
      expect(const VariableNode('x'), equals(const VariableNode('x')));
    });

    test('ConstantNode pi shorthand', () {
      expect(const ConstantNode(ConstantType.pi), equals(ConstantNode.pi));
    });

    test('BinaryOpNode tree equality', () {
      final a = bin(BinaryOp.add, const NumberNode(1), const NumberNode(2));
      final b = bin(BinaryOp.add, const NumberNode(1), const NumberNode(2));
      expect(a, equals(b));
    });

    test('BinaryOpNode deep structural inequality', () {
      final a = bin(BinaryOp.add, const NumberNode(1), const VariableNode('x'));
      final b = bin(BinaryOp.add, const NumberNode(1), const VariableNode('y'));
      expect(a, isNot(equals(b)));
    });

    test('UnaryOpNode equality', () {
      final a = uni(UnaryOp.negate, const NumberNode(5));
      final b = uni(UnaryOp.negate, const NumberNode(5));
      expect(a, equals(b));
    });

    test('FunctionNode equality', () {
      final a = FunctionNode('sin', arguments: [const VariableNode('x')]);
      final b = FunctionNode('sin', arguments: [const VariableNode('x')]);
      expect(a, equals(b));
    });

    test('FunctionNode with different args is not equal', () {
      final a = FunctionNode('sin', arguments: [const NumberNode(1)]);
      final b = FunctionNode('sin', arguments: [const NumberNode(2)]);
      expect(a, isNot(equals(b)));
    });
  });

  group('AstNode — JSON serialisation round-trip', () {
    void roundTrip(AstNode node) {
      final json = node.toJson();
      final jsonStr = jsonEncode(json);
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      final restored = AstNode.fromJson(decoded)!;
      expect(restored, equals(node),
          reason: 'Round-trip failed for $node');
      expect(restored.runtimeType, equals(node.runtimeType));
    }

    test('NumberNode round-trip', () {
      roundTrip(const NumberNode(42.0));
      roundTrip(const NumberNode(3.14159));
    });

    test('VariableNode round-trip', () {
      roundTrip(const VariableNode('x'));
      roundTrip(const VariableNode('theta'));
    });

    test('ConstantNode round-trip', () {
      roundTrip(ConstantNode.pi);
      roundTrip(ConstantNode.e);
    });

    test('UnaryOpNode round-trip', () {
      roundTrip(uni(UnaryOp.negate, const NumberNode(5)));
      roundTrip(uni(UnaryOp.negate, uni(UnaryOp.negate, const VariableNode('x'))));
    });

    test('BinaryOpNode round-trip', () {
      roundTrip(bin(BinaryOp.add, const NumberNode(1), const NumberNode(2)));
      roundTrip(
        bin(BinaryOp.power, const VariableNode('x'), const NumberNode(2)),
      );
    });

    test('Complex tree round-trip', () {
      final tree = bin(
        BinaryOp.add,
        bin(BinaryOp.multiply, const NumberNode(2), const VariableNode('x')),
        bin(BinaryOp.power, const VariableNode('y'), const NumberNode(2)),
      );
      roundTrip(tree);
    });

    test('FunctionNode round-trip', () {
      roundTrip(
        FunctionNode('sin', arguments: [const VariableNode('x')]),
      );
      roundTrip(
        FunctionNode('max', arguments: [
          const NumberNode(1),
          const NumberNode(2),
          const NumberNode(3),
        ]),
      );
    });

    test('null input returns null from fromJson', () {
      expect(AstNode.fromJson(null), isNull);
    });
  });

  group('AstNode — toString output', () {
    test('NumberNode prints value', () {
      expect(const NumberNode(42).toString(), '42');
      expect(const NumberNode(3.14).toString(), contains('3.14'));
    });

    test('BinaryOpNode produces parenthesised infix', () {
      final expr = bin(BinaryOp.add, const NumberNode(1), const NumberNode(2));
      expect(expr.toString(), '(1 + 2)');
    });

    test('UnaryOpNode produces prefix notation', () {
      final expr = uni(UnaryOp.negate, const NumberNode(5));
      expect(expr.toString(), '(-5)');
    });

    test('FunctionNode produces name(args)', () {
      final expr = FunctionNode('sin', arguments: [const VariableNode('x')]);
      expect(expr.toString(), 'sin(x)');
    });

    test('Chained expression toString', () {
      final expr = parse('2*x^3 + sin(pi)');
      expect(expr.toString(), '((2 * (x ^ 3)) + sin(pi))');
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Basic Arithmetic
  // ════════════════════════════════════════════════════════════════════

  group('Parser — basic arithmetic', () {
    test('single number', () {
      final ast = parse('42');
      expect(ast, equals(const NumberNode(42)));
    });

    test('simple addition', () {
      final ast = parse('1+2');
      expect(ast, equals(
        bin(BinaryOp.add, const NumberNode(1), const NumberNode(2)),
      ));
    });

    test('simple subtraction', () {
      final ast = parse('5-3');
      expect(ast, equals(
        bin(BinaryOp.subtract, const NumberNode(5), const NumberNode(3)),
      ));
    });

    test('multiplication', () {
      final ast = parse('3*4');
      expect(ast, equals(
        bin(BinaryOp.multiply, const NumberNode(3), const NumberNode(4)),
      ));
    });

    test('division', () {
      final ast = parse('10/2');
      expect(ast, equals(
        bin(BinaryOp.divide, const NumberNode(10), const NumberNode(2)),
      ));
    });

    test('power', () {
      final ast = parse('2^3');
      expect(ast, equals(
        bin(BinaryOp.power, const NumberNode(2), const NumberNode(3)),
      ));
    });

    test('chained addition is left-associative', () {
      final ast = parse('1+2+3');
      // (1+2)+3
      expect(ast, equals(
        bin(BinaryOp.add,
          bin(BinaryOp.add, const NumberNode(1), const NumberNode(2)),
          const NumberNode(3)),
      ));
    });

    test('chained multiplication is left-associative', () {
      final ast = parse('2*3*4');
      // (2*3)*4
      expect(ast, equals(
        bin(BinaryOp.multiply,
          bin(BinaryOp.multiply, const NumberNode(2), const NumberNode(3)),
          const NumberNode(4)),
      ));
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Operator Precedence
  // ════════════════════════════════════════════════════════════════════

  group('Parser — operator precedence', () {
    test('multiplication before addition', () {
      // 2 + 3 * 4  → 2 + (3 * 4)
      final ast = parse('2+3*4');
      expect(ast, equals(
        bin(BinaryOp.add,
          const NumberNode(2),
          bin(BinaryOp.multiply, const NumberNode(3), const NumberNode(4))),
      ));
    });

    test('power before multiplication', () {
      // 2 * x^3  → 2 * (x^3)
      final ast = parse('2*x^3');
      expect(ast, equals(
        bin(BinaryOp.multiply,
          const NumberNode(2),
          bin(BinaryOp.power, const VariableNode('x'), const NumberNode(3))),
      ));
    });

    test('unary before multiplication but after power: -2*3', () {
      // -2*3  → (-2)*3
      final ast = parse('-2*3');
      expect(ast, equals(
        bin(BinaryOp.multiply,
          uni(UnaryOp.negate, const NumberNode(2)),
          const NumberNode(3)),
      ));
    });

    test('unary after power: -x^2 → -(x^2)', () {
      // In math: -x^2 = -(x^2), not (-x)^2
      final ast = parse('-x^2');
      expect(ast, equals(
        uni(UnaryOp.negate,
          bin(BinaryOp.power, const VariableNode('x'), const NumberNode(2))),
      ));
    });

    test('power is right-associative: a^b^c → a^(b^c)', () {
      final ast = parse('2^3^4');
      expect(ast, equals(
        bin(BinaryOp.power,
          const NumberNode(2),
          bin(BinaryOp.power, const NumberNode(3), const NumberNode(4))),
      ));
    });

    test('full precedence: 1 + 2 * 3^2', () {
      final ast = parse('1 + 2 * 3^2');
      // 1 + (2 * (3^2))
      expect(ast, equals(
        bin(BinaryOp.add,
          const NumberNode(1),
          bin(BinaryOp.multiply,
            const NumberNode(2),
            bin(BinaryOp.power, const NumberNode(3), const NumberNode(2)))),
      ));
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Unary vs Binary
  // ════════════════════════════════════════════════════════════════════

  group('Parser — unary vs binary disambiguation', () {
    test('unary minus at start: -5', () {
      final ast = parse('-5');
      expect(ast, equals(uni(UnaryOp.negate, const NumberNode(5))));
    });

    test('unary plus at start: +5', () {
      final ast = parse('+5');
      expect(ast, equals(uni(UnaryOp.add, const NumberNode(5))));
    });

    test('chained unary: --5', () {
      final ast = parse('--5');
      expect(ast, equals(
        uni(UnaryOp.negate, uni(UnaryOp.negate, const NumberNode(5))),
      ));
    });

    test('binary minus after value: 3-2', () {
      final ast = parse('3-2');
      expect(ast, equals(
        bin(BinaryOp.subtract, const NumberNode(3), const NumberNode(2)),
      ));
    });

    test('binary minus after paren: (1+2)-3', () {
      final ast = parse('(1+2)-3');
      final inner = bin(BinaryOp.add, const NumberNode(1), const NumberNode(2));
      expect(ast, equals(
        bin(BinaryOp.subtract, inner, const NumberNode(3)),
      ));
    });

    test('negation of parenthesised expression: -(1+2)', () {
      final ast = parse('-(1+2)');
      final inner = bin(BinaryOp.add, const NumberNode(1), const NumberNode(2));
      expect(ast, equals(uni(UnaryOp.negate, inner)));
    });

    test('2+-3 is 2 + (-3)', () {
      final ast = parse('2+-3');
      expect(ast, equals(
        bin(BinaryOp.add,
          const NumberNode(2),
          uni(UnaryOp.negate, const NumberNode(3))),
      ));
    });

    test('2^-3 is 2^(-3)', () {
      final ast = parse('2^-3');
      expect(ast, equals(
        bin(BinaryOp.power,
          const NumberNode(2),
          uni(UnaryOp.negate, const NumberNode(3))),
      ));
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Parentheses & Grouping
  // ════════════════════════════════════════════════════════════════════

  group('Parser — parentheses', () {
    test('parentheses override precedence: (1+2)*3', () {
      final ast = parse('(1+2)*3');
      final inner = bin(BinaryOp.add, const NumberNode(1), const NumberNode(2));
      expect(ast, equals(
        bin(BinaryOp.multiply, inner, const NumberNode(3)),
      ));
    });

    test('nested parentheses: ((1+2))', () {
      final ast = parse('((1+2))');
      expect(ast, equals(
        bin(BinaryOp.add, const NumberNode(1), const NumberNode(2)),
      ));
    });

    test('(x+1)(x-1) becomes (x+1)*(x-1)', () {
      final ast = parse('(x+1)(x-1)');
      final left = bin(BinaryOp.add, const VariableNode('x'), const NumberNode(1));
      final right = bin(BinaryOp.subtract, const VariableNode('x'), const NumberNode(1));
      expect(ast, equals(
        bin(BinaryOp.multiply, left, right),
      ));
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Variables & Constants
  // ════════════════════════════════════════════════════════════════════

  group('Parser — variables and constants', () {
    test('single variable', () {
      expect(parse('x'), equals(const VariableNode('x')));
    });

    test('pi constant', () {
      expect(parse('pi'), equals(ConstantNode.pi));
    });

    test('unicode pi constant', () {
      expect(parse('π'), equals(ConstantNode.pi));
    });

    test('e constant (Euler)', () {
      expect(parse('e'), equals(ConstantNode.e));
    });

    test('2π becomes 2*π', () {
      final ast = parse('2π');
      expect(ast, equals(
        bin(BinaryOp.multiply, const NumberNode(2), ConstantNode.pi),
      ));
    });

    test('variable in expression', () {
      final ast = parse('2*x+1');
      expect(ast, equals(
        bin(BinaryOp.add,
          bin(BinaryOp.multiply, const NumberNode(2), const VariableNode('x')),
          const NumberNode(1)),
      ));
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Function Calls
  // ════════════════════════════════════════════════════════════════════

  group('Parser — function calls', () {
    test('sin(x)', () {
      final ast = parse('sin(x)');
      expect(ast, equals(
        FunctionNode('sin', arguments: [const VariableNode('x')]),
      ));
    });

    test('cos(pi)', () {
      final ast = parse('cos(pi)');
      expect(ast, equals(
        FunctionNode('cos', arguments: [ConstantNode.pi]),
      ));
    });

    test('nested function: sin(cos(x))', () {
      final ast = parse('sin(cos(x))');
      final inner = FunctionNode('cos', arguments: [const VariableNode('x')]);
      expect(ast, equals(
        FunctionNode('sin', arguments: [inner]),
      ));
    });

    test('multiple args: max(1,2,3)', () {
      final ast = parse('max(1,2,3)');
      expect(ast, equals(
        FunctionNode('max', arguments: [
          const NumberNode(1),
          const NumberNode(2),
          const NumberNode(3),
        ]),
      ));
    });

    test('function with expression arg: sqrt(2*x+1)', () {
      final ast = parse('sqrt(2*x+1)');
      final arg = bin(BinaryOp.add,
        bin(BinaryOp.multiply, const NumberNode(2), const VariableNode('x')),
        const NumberNode(1));
      expect(ast, equals(
        FunctionNode('sqrt', arguments: [arg]),
      ));
    });

    test('2sin(x) becomes 2*sin(x)', () {
      final ast = parse('2sin(x)');
      final sin = FunctionNode('sin', arguments: [const VariableNode('x')]);
      expect(ast, equals(
        bin(BinaryOp.multiply, const NumberNode(2), sin),
      ));
    });

    test('abs(-5)', () {
      final ast = parse('abs(-5)');
      expect(ast, equals(
        FunctionNode('abs', arguments: [
          uni(UnaryOp.negate, const NumberNode(5)),
        ]),
      ));
    });

    test('exp(x) + log(x)', () {
      final ast = parse('exp(x) + log(x)');
      expect(ast, equals(
        bin(BinaryOp.add,
          FunctionNode('exp', arguments: [const VariableNode('x')]),
          FunctionNode('log', arguments: [const VariableNode('x')])),
      ));
    });

    test('ln(e)', () {
      final ast = parse('ln(e)');
      expect(ast, equals(
        FunctionNode('ln', arguments: [ConstantNode.e]),
      ));
    });

    test('tan(0)', () {
      final ast = parse('tan(0)');
      expect(ast, equals(
        FunctionNode('tan', arguments: [const NumberNode(0)]),
      ));
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Integration with Lexer (implicit multiplication)
  // ════════════════════════════════════════════════════════════════════

  group('Parser — implicit multiplication (Lexer integration)', () {
    test('2x parses as 2*x', () {
      final ast = parse('2x');
      expect(ast, equals(
        bin(BinaryOp.multiply, const NumberNode(2), const VariableNode('x')),
      ));
    });

    test('2(x+1) parses as 2*(x+1)', () {
      final ast = parse('2(x+1)');
      final inner = bin(BinaryOp.add, const VariableNode('x'), const NumberNode(1));
      expect(ast, equals(
        bin(BinaryOp.multiply, const NumberNode(2), inner),
      ));
    });

    test('x y parses as x*y', () {
      final ast = parse('x y');
      expect(ast, equals(
        bin(BinaryOp.multiply, const VariableNode('x'), const VariableNode('y')),
      ));
    });

    test('x2y parses as x*2*y', () {
      final ast = parse('x2y');
      expect(ast, equals(
        bin(BinaryOp.multiply,
          bin(BinaryOp.multiply, const VariableNode('x'), const NumberNode(2)),
          const VariableNode('y')),
      ));
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Error Handling
  // ════════════════════════════════════════════════════════════════════

  group('Parser — error handling', () {
    test('empty tokens list throws', () {
      expect(
        () => Parser([]).parse(),
        throwsA(isA<ParseException>()),
      );
    });

    test('trailing operator throws', () {
      expect(
        () => parse('2+'),
        throwsA(isA<ParseException>()),
      );
    });

    test('mismatched opening paren throws', () {
      expect(
        () => parse('(2+3'),
        throwsA(isA<ParseException>()),
      );
    });

    test('mismatched closing paren throws', () {
      expect(
        () => parse('2+3)'),
        throwsA(isA<ParseException>()),
      );
    });

    test('empty parens throw', () {
      expect(
        () => parse('()'),
        throwsA(isA<ParseException>()),
      );
    });

    test('function missing open paren throws', () {
      expect(
        () => parse('sin x'),
        throwsA(isA<ParseException>()),
      );
    });

    test('function missing close paren throws', () {
      expect(
        () => parse('sin(x'),
        throwsA(isA<ParseException>()),
      );
    });

    test('trailing comma in function throws', () {
      expect(
        () => parse('max(1,)'),
        throwsA(isA<ParseException>()),
      );
    });

    test('consecutive operators throw', () {
      expect(
        () => parse('2 + * 3'),
        throwsA(isA<ParseException>()),
      );
    });

    test('ParseException has correct position', () {
      try {
        parse('(2+3');
        fail('Expected ParseException');
      } on ParseException catch (e) {
        expect(e.position, 4); // missing ')' at position 4
      }
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Complex Expressions
  // ════════════════════════════════════════════════════════════════════

  group('Parser — complex expressions', () {
    test('quadratic formula: (-b + sqrt(b^2 - 4*a*c)) / (2*a)', () {
      final ast = parse('(-b + sqrt(b^2 - 4*a*c)) / (2*a)');
      // Just verify it parses without error and has the right structure
      expect(ast, isA<BinaryOpNode>());
      expect((ast as BinaryOpNode).operator, BinaryOp.divide);
    });

    test('trig identity: sin(x)^2 + cos(x)^2', () {
      final ast = parse('sin(x)^2 + cos(x)^2');
      // sin(x)^2 + cos(x)^2
      expect(ast, isA<BinaryOpNode>());
      expect((ast as BinaryOpNode).operator, BinaryOp.add);
    });

    test('scientific notation: 1e5 + 2.5E-3', () {
      final ast = parse('1e5 + 2.5E-3');
      expect(ast, isA<BinaryOpNode>());
      final bin = ast as BinaryOpNode;
      expect(bin.left, isA<NumberNode>());
      expect((bin.left as NumberNode).value, 100000.0);
      expect(bin.right, isA<NumberNode>());
      expect((bin.right as NumberNode).value, 0.0025);
    });

    test('nested negation: -(-5)', () {
      final ast = parse('-(-5)');
      expect(ast, equals(
        uni(UnaryOp.negate,
          uni(UnaryOp.negate, const NumberNode(5))),
      ));
    });

    test('complex expression: (x+1)^2 - 4', () {
      final ast = parse('(x+1)^2 - 4');
      final left = bin(BinaryOp.power,
        bin(BinaryOp.add, const VariableNode('x'), const NumberNode(1)),
        const NumberNode(2));
      expect(ast, equals(
        bin(BinaryOp.subtract, left, const NumberNode(4)),
      ));
    });
  });

  // ════════════════════════════════════════════════════════════════════
  // PARSER TESTS — Edge Cases
  // ════════════════════════════════════════════════════════════════════

  group('Parser — edge cases', () {
    test('decimal number: 3.14', () {
      final ast = parse('3.14');
      expect(ast, equals(const NumberNode(3.14)));
    });

    test('negative decimal: -.5', () {
      final ast = parse('-.5');
      expect(ast, equals(uni(UnaryOp.negate, const NumberNode(0.5))));
    });

    test('zero', () {
      expect(parse('0'), equals(const NumberNode(0)));
    });

    test('unary plus is identity: +x', () {
      final ast = parse('+x');
      // +x is parsed as UnaryOpNode(add, VariableNode('x'))
      expect(ast, equals(const UnaryOpNode(
        operator: UnaryOp.add,
        operand: VariableNode('x'),
      )));
    });

    test('whitespace is ignored:   3   +   4   ', () {
      final ast = parse('   3   +   4   ');
      expect(ast, equals(
        bin(BinaryOp.add, const NumberNode(3), const NumberNode(4)),
      ));
    });
  });
}
