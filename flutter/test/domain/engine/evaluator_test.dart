// Domain-layer pure Dart test — run with `dart test` or `flutter test`.
// Tests the full Lexer → Parser → Evaluator pipeline.

import 'dart:math' as math;
import 'package:test/test.dart';

import '../../../lib/core/errors/exceptions.dart';
import '../../../lib/domain/engine/ast_node.dart';
import '../../../lib/domain/engine/evaluation_context.dart';
import '../../../lib/domain/engine/evaluator.dart';
import '../../../lib/domain/models/calculation.dart';
import '../../../lib/domain/engine/function_registry.dart';
import '../../../lib/domain/engine/lexer.dart';
import '../../../lib/domain/engine/parser.dart';
import '../../../lib/domain/models/complex_result.dart';

/// Helper: tokenise, parse, then evaluate [input] with [context].
ComplexResult evaluate(
  String input, {
  EvaluationContext context = const EvaluationContext(),
  FunctionRegistry registry = const FunctionRegistry(),
}) {
  final tokens = Lexer(input).tokenize();
  final ast = Parser(tokens).parse();
  final evaluator = Evaluator(context: context, registry: registry);
  return evaluator.evaluate(ast);
}

/// Helper that returns a double from evaluating a real-valued expression.
double evalReal(
  String input, {
  EvaluationContext context = const EvaluationContext(),
}) {
  final result = evaluate(input, context: context);
  expect(result.isReal, isTrue, reason: '$input → $result (expected real)');
  expect(result.isNaN, isFalse, reason: '$input → NaN');
  return result.real;
}

/// Helper to check a result with a tolerance.
void expectNear(double actual, double expected, {double eps = 1e-12}) {
  expect(
    (actual - expected).abs(),
    lessThanOrEqualTo(eps),
    reason: 'Expected $expected, got $actual',
  );
}

void main() {
  // ═════════════════════════════════════════════════════════════
  // Basic Evaluation
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — leaf nodes', () {
    test('number literal', () {
      expect(evalReal('42'), equals(42.0));
    });

    test('negative number literal', () {
      expect(evalReal('-5'), equals(-5.0));
    });

    test('decimal number', () {
      expect(evalReal('3.14159'), closeTo(3.14159, 1e-15));
    });

    test('scientific notation', () {
      expect(evalReal('1e5'), equals(100000.0));
      expect(evalReal('2.5e-3'), closeTo(0.0025, 1e-15));
    });
  });

  group('Evaluator — constants', () {
    test('π constant', () {
      expect(evalReal('pi'), equals(math.pi));
    });

    test('π unicode', () {
      expect(evalReal('π'), equals(math.pi));
    });

    test('e constant', () {
      expect(evalReal('e'), equals(math.e));
    });
  });

  group('Evaluator — variables', () {
    test('resolves variable from context', () {
      final ctx = EvaluationContext(variables: {'x': 3.5});
      expect(evalReal('x', context: ctx), equals(3.5));
    });

    test('multiple variables', () {
      final ctx = EvaluationContext(variables: {'x': 2.0, 'y': 3.0});
      expect(evalReal('x + y', context: ctx), equals(5.0));
    });

    test('undefined variable returns NaN', () {
      final result = evaluate('unknownVar');
      expect(result.isNaN, isTrue);
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Arithmetic Operations
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — binary arithmetic', () {
    test('addition', () {
      expect(evalReal('2 + 3'), equals(5.0));
    });

    test('subtraction', () {
      expect(evalReal('7 - 4'), equals(3.0));
    });

    test('multiplication', () {
      expect(evalReal('3 * 5'), equals(15.0));
    });

    test('division', () {
      expect(evalReal('10 / 4'), equals(2.5));
    });

    test('integer division yields float', () {
      expect(evalReal('7 / 2'), equals(3.5));
    });

    test('division by zero returns NaN', () {
      final result = evaluate('1 / 0');
      expect(result.isNaN, isTrue);
    });

    test('power (2^3)', () {
      expect(evalReal('2 ^ 3'), equals(8.0));
    });

    test('power (9^0.5) = sqrt', () {
      expect(evalReal('9 ^ 0.5'), equals(3.0));
    });

    test('power with negative base and integer exponent', () {
      expect(evalReal('(-2) ^ 3'), equals(-8.0));
    });

    test('power with negative base and fractional exponent → complex', () {
      final result = evaluate('(-8) ^ (1/3)');
      // This returns a complex result (principal cube root)
      expect(result.isComplex || !result.isNaN, isTrue);
    });

    test('zero to positive power', () {
      expect(evalReal('0 ^ 5'), equals(0.0));
    });
  });

  group('Evaluator — operator precedence', () {
    test('multiplication before addition', () {
      expect(evalReal('2 + 3 * 4'), equals(14.0));
    });

    test('power before multiplication', () {
      expect(evalReal('2 * 3 ^ 2'), equals(18.0));
    });

    test('negation before power', () {
      expect(evalReal('-2 ^ 2'), equals(-4.0));
    });

    test('parentheses override precedence', () {
      expect(evalReal('(2 + 3) * 4'), equals(20.0));
    });

    test('chained addition', () {
      expect(evalReal('1 + 2 + 3 + 4'), equals(10.0));
    });

    test('chained multiplication', () {
      expect(evalReal('2 * 3 * 4'), equals(24.0));
    });
  });

  group('Evaluator — unary operators', () {
    test('unary minus', () {
      expect(evalReal('-10'), equals(-10.0));
    });

    test('double negation', () {
      expect(evalReal('--5'), equals(5.0));
    });

    test('unary plus (identity)', () {
      expect(evalReal('+7'), equals(7.0));
    });

    test('negation with addition', () {
      expect(evalReal('5 + -3'), equals(2.0));
    });

    test('factorial 5! = 120', () {
      expect(evalReal('5!'), equals(120.0));
    });

    test('factorial 0! = 1', () {
      expect(evalReal('0!'), equals(1.0));
    });

    test('factorial 1! = 1', () {
      expect(evalReal('1!'), equals(1.0));
    });

    test('factorial of negative number returns NaN', () {
      final result = evaluate('(-1)!');
      expect(result.isNaN, isTrue);
    });

    test('percent 50% = 0.5', () {
      expect(evalReal('50%'), equals(0.5));
    });

    test('percent 200% = 2', () {
      expect(evalReal('200%'), equals(2.0));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Complex Number Evaluation
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — complex arithmetic', () {
    // Note: Complex literals rely on the parser supporting "i" syntax
    // or being constructed directly. We test via the evaluator directly.

    test('sqrt(-1) = i', () {
      final result = evaluate('sqrt(-1)');
      expect(result.isComplex, isTrue);
      expect(result.real, closeTo(0.0, 1e-12));
      expect(result.imaginary, closeTo(1.0, 1e-12));
    });

    test('sqrt(-4) = 2i', () {
      final result = evaluate('sqrt(-4)');
      expect(result.real, closeTo(0.0, 1e-12));
      expect(result.imaginary, closeTo(2.0, 1e-12));
    });

    test('ln(-1) = πi', () {
      final result = evaluate('ln(-1)');
      expect(result.real, closeTo(0.0, 1e-10));
      expect(result.imaginary, closeTo(math.pi, 1e-10));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Trigonometric Functions (Radians)
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — trig functions (radians)', () {
    test('sin(0) = 0', () {
      expect(evalReal('sin(0)'), closeTo(0.0, 1e-15));
    });

    test('sin(pi/2) = 1', () {
      expect(evalReal('sin(pi/2)'), closeTo(1.0, 1e-12));
    });

    test('cos(0) = 1', () {
      expect(evalReal('cos(0)'), closeTo(1.0, 1e-15));
    });

    test('cos(pi) = -1', () {
      expect(evalReal('cos(pi)'), closeTo(-1.0, 1e-12));
    });

    test('tan(pi/4) ≈ 1', () {
      expect(evalReal('tan(pi/4)'), closeTo(1.0, 1e-10));
    });

    test('asin(0) = 0', () {
      expect(evalReal('asin(0)'), closeTo(0.0, 1e-12));
    });

    test('asin(1) = pi/2', () {
      expect(evalReal('asin(1)'), closeTo(math.pi / 2, 1e-10));
    });

    test('acos(1) = 0', () {
      expect(evalReal('acos(1)'), closeTo(0.0, 1e-12));
    });

    test('acos(0) = pi/2', () {
      expect(evalReal('acos(0)'), closeTo(math.pi / 2, 1e-10));
    });

    test('atan(0) = 0', () {
      expect(evalReal('atan(0)'), closeTo(0.0, 1e-12));
    });

    test('atan2(1, 1) = pi/4', () {
      expect(evalReal('atan2(1, 1)'), closeTo(math.pi / 4, 1e-12));
    });

    test('atan2(0, -1) = pi', () {
      expect(evalReal('atan2(0, -1)'), closeTo(math.pi, 1e-12));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Trigonometric Functions (Degrees)
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — trig functions (degrees)', () {
    final degCtx = const EvaluationContext(angleMode: AngleMode.degrees);

    test('sin(0°) = 0', () {
      expect(evalReal('sin(0)', context: degCtx), closeTo(0.0, 1e-15));
    });

    test('sin(90°) = 1', () {
      expect(evalReal('sin(90)', context: degCtx), closeTo(1.0, 1e-12));
    });

    test('cos(0°) = 1', () {
      expect(evalReal('cos(0)', context: degCtx), closeTo(1.0, 1e-15));
    });

    test('cos(180°) = -1', () {
      expect(evalReal('cos(180)', context: degCtx), closeTo(-1.0, 1e-12));
    });

    test('tan(45°) ≈ 1', () {
      expect(evalReal('tan(45)', context: degCtx), closeTo(1.0, 1e-10));
    });

    test('asin(1) = 90°', () {
      expect(evalReal('asin(1)', context: degCtx), closeTo(90.0, 1e-10));
    });

    test('acos(0) = 90°', () {
      expect(evalReal('acos(0)', context: degCtx), closeTo(90.0, 1e-10));
    });

    test('atan(1) = 45°', () {
      expect(evalReal('atan(1)', context: degCtx), closeTo(45.0, 1e-10));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Hyperbolic Functions
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — hyperbolic functions', () {
    test('sinh(0) = 0', () {
      expect(evalReal('sinh(0)'), closeTo(0.0, 1e-15));
    });

    test('cosh(0) = 1', () {
      expect(evalReal('cosh(0)'), closeTo(1.0, 1e-15));
    });

    test('tanh(0) = 0', () {
      expect(evalReal('tanh(0)'), closeTo(0.0, 1e-15));
    });

    test('asinh(0) = 0', () {
      expect(evalReal('asinh(0)'), closeTo(0.0, 1e-12));
    });

    test('acosh(1) = 0', () {
      expect(evalReal('acosh(1)'), closeTo(0.0, 1e-12));
    });

    test('atanh(0) = 0', () {
      expect(evalReal('atanh(0)'), closeTo(0.0, 1e-12));
    });

    test('hyperbolic identities: cosh^2 - sinh^2 = 1', () {
      final cosh = evalReal('cosh(1)');
      final sinh = evalReal('sinh(1)');
      expect(cosh * cosh - sinh * sinh, closeTo(1.0, 1e-12));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Logarithmic Functions
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — log functions', () {
    test('ln(1) = 0', () {
      expect(evalReal('ln(1)'), closeTo(0.0, 1e-15));
    });

    test('ln(e) = 1', () {
      expect(evalReal('ln(e)'), closeTo(1.0, 1e-12));
    });

    test('log(100) = 2 (base 10)', () {
      expect(evalReal('log(100)'), closeTo(2.0, 1e-12));
    });

    test('log(1000) = 3', () {
      expect(evalReal('log(1000)'), closeTo(3.0, 1e-12));
    });

    test('log2(8) = 3', () {
      expect(evalReal('log2(8)'), closeTo(3.0, 1e-12));
    });

    test('log2(1024) = 10', () {
      expect(evalReal('log2(1024)'), closeTo(10.0, 1e-10));
    });

    test('ln(0) returns NaN', () {
      final result = evaluate('ln(0)');
      expect(result.isNaN, isTrue);
    });

    test('ln(-1) returns complex', () {
      final result = evaluate('ln(-1)');
      expect(result.isComplex || !result.isNaN, isTrue);
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Power / Root Functions
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — power / root functions', () {
    test('sqrt(4) = 2', () {
      expect(evalReal('sqrt(4)'), equals(2.0));
    });

    test('sqrt(2)^2 ≈ 2', () {
      expect(evalReal('sqrt(2)^2'), closeTo(2.0, 1e-12));
    });

    test('cbrt(8) = 2', () {
      expect(evalReal('cbrt(8)'), equals(2.0));
    });

    test('cbrt(27) = 3', () {
      expect(evalReal('cbrt(27)'), equals(3.0));
    });

    test('cbrt(-8) = -2', () {
      expect(evalReal('cbrt(-8)'), equals(-2.0));
    });

    test('exp(0) = 1', () {
      expect(evalReal('exp(0)'), closeTo(1.0, 1e-15));
    });

    test('exp(1) = e', () {
      expect(evalReal('exp(1)'), closeTo(math.e, 1e-12));
    });

    test('sqrt of negative returns imaginary (complex)', () {
      final result = evaluate('sqrt(-9)');
      expect(result.isComplex, isTrue);
      expect(result.imaginary, closeTo(3.0, 1e-12));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Rounding Functions
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — rounding functions', () {
    test('ceil(3.14) = 4', () {
      expect(evalReal('ceil(3.14)'), equals(4.0));
    });

    test('ceil(-3.14) = -3', () {
      expect(evalReal('ceil(-3.14)'), equals(-3.0));
    });

    test('floor(3.14) = 3', () {
      expect(evalReal('floor(3.14)'), equals(3.0));
    });

    test('floor(-3.14) = -4', () {
      expect(evalReal('floor(-3.14)'), equals(-4.0));
    });

    test('round(3.14) = 3', () {
      expect(evalReal('round(3.14)'), equals(3.0));
    });

    test('round(3.5) = 4', () {
      expect(evalReal('round(3.5)'), equals(4.0));
    });

    test('truncate(3.14) = 3', () {
      expect(evalReal('truncate(3.14)'), equals(3.0));
    });

    test('truncate(-3.14) = -3', () {
      expect(evalReal('truncate(-3.14)'), equals(-3.0));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Misc Functions
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — misc functions', () {
    test('abs(5) = 5', () {
      expect(evalReal('abs(5)'), equals(5.0));
    });

    test('abs(-5) = 5', () {
      expect(evalReal('abs(-5)'), equals(5.0));
    });

    test('sign(5) = 1', () {
      expect(evalReal('sign(5)'), equals(1.0));
    });

    test('sign(-5) = -1', () {
      expect(evalReal('sign(-5)'), equals(-1.0));
    });

    test('sign(0) = 0', () {
      expect(evalReal('sign(0)'), equals(0.0));
    });

    test('min(3, 7) = 3', () {
      expect(evalReal('min(3, 7)'), equals(3.0));
    });

    test('max(3, 7) = 7', () {
      expect(evalReal('max(3, 7)'), equals(7.0));
    });

    test('hypot(3, 4) = 5', () {
      expect(evalReal('hypot(3, 4)'), equals(5.0));
    });

    test('deg2rad(180) = π', () {
      expect(evalReal('deg2rad(180)'), closeTo(math.pi, 1e-12));
    });

    test('rad2deg(π) = 180', () {
      expect(evalReal('rad2deg(pi)'), closeTo(180.0, 1e-10));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Error Cases
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — error cases', () {
    test('sqrt(-1) returns complex (not NaN)', () {
      final result = evaluate('sqrt(-1)');
      expect(result.isNaN, isFalse);
    });

    test('ln(0) returns NaN', () {
      final result = evaluate('ln(0)');
      expect(result.isNaN, isTrue);
    });

    test('asinh domain error for bad value', () {
      // asinh is defined for all real numbers, so this should work
      final result = evaluate('asinh(1000)');
      // Not NaN — asinh(1000) ≈ 7.6
      expect(result.isNaN, isFalse);
    });

    test('acosh(0.5) returns NaN (domain < 1)', () {
      final result = evaluate('acosh(0.5)');
      expect(result.isNaN, isTrue);
    });

    test('atanh(2) returns NaN (domain |x| >= 1)', () {
      final result = evaluate('atanh(2)');
      expect(result.isNaN, isTrue);
    });

    test('undefined function returns NaN', () {
      final result = evaluate('foobar(5)');
      expect(result.isNaN, isTrue);
    });

    test('wrong argument count returns NaN (via try/catch)', () {
      final result = evaluate('sin(1, 2)');
      // sin with 2 args should be caught
      // The function_registry throws ArgumentError, evaluator catches → NaN
      expect(result.isNaN, isTrue);
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Complex Expressions
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — complex expressions', () {
    test('quadratic formula: x^2 - 5x + 6 = 0 at x=2 → 0', () {
      final ctx = EvaluationContext(variables: {'x': 2.0});
      expect(evalReal('x^2 - 5*x + 6', context: ctx), closeTo(0.0, 1e-12));
    });

    test('quadratic formula: x^2 - 5x + 6 = 0 at x=3 → 0', () {
      final ctx = EvaluationContext(variables: {'x': 3.0});
      expect(evalReal('x^2 - 5*x + 6', context: ctx), closeTo(0.0, 1e-12));
    });

    test('area of circle: pi * r^2 with r=5', () {
      final ctx = EvaluationContext(variables: {'r': 5.0});
      expect(
        evalReal('pi * r^2', context: ctx),
        closeTo(math.pi * 25, 1e-10),
      );
    });

    test('nested function calls: sin(cos(0))', () {
      expect(evalReal('sin(cos(0))'), closeTo(math.sin(1.0), 1e-12));
    });

    test('compound: 2 * sin(pi/6) + 1', () {
      expect(evalReal('2 * sin(pi/6) + 1'), closeTo(2.0, 1e-12));
    });

    test('power chain: 2 ^ 2 ^ 3', () {
      // Right-associative: 2^(2^3) = 2^8 = 256
      expect(evalReal('2 ^ 2 ^ 3'), equals(256.0));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // tryEvaluate — exception propagation
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — tryEvaluate throws', () {
    test('undefined variable throws EvaluationException', () {
      final evaluator = const Evaluator();
      final node = VariableNode('undefined');
      expect(
        () => evaluator.tryEvaluate(node),
        throwsA(isA<EvaluationException>()),
      );
    });

    test('number node returns normally', () {
      final evaluator = const Evaluator();
      final result = evaluator.tryEvaluate(const NumberNode(42.0));
      expect(result.real, equals(42.0));
    });
  });

  // ═════════════════════════════════════════════════════════════
  // Evaluator.withContext / withRegistry
  // ═════════════════════════════════════════════════════════════

  group('Evaluator — context/registry switching', () {
    test('withContext returns new evaluator with updated context', () {
      final eval1 = const Evaluator();
      final ctx = EvaluationContext(variables: {'x': 10.0});
      final eval2 = eval1.withContext(ctx);
      expect(eval2.context, equals(ctx));
      expect(eval2.registry, equals(eval1.registry));
    });

    test('withRegistry returns new evaluator with updated registry', () {
      final eval1 = const Evaluator();
      final reg = FunctionRegistry.fromMap({});
      final eval2 = eval1.withRegistry(reg);
      expect(eval2.registry, equals(reg));
      expect(eval2.context, equals(eval1.context));
    });
  });
}
