import 'dart:math' as math;

import '../models/complex_result.dart';
import '../models/calculation.dart' show AngleMode;
import 'ast_node.dart';
import 'evaluation_context.dart';
import 'function_registry.dart';

/// A tree-walking expression evaluator.
///
/// The [Evaluator] takes a parsed [AstNode] and walks it recursively
/// to produce a [ComplexResult].  Evaluation order is **depth-first,
/// left-to-right** matching standard arithmetic associativity.
///
/// ## Architecture
///
/// ```text
///   AstNode → Evaluator.evaluate() → ComplexResult
///                ↕
///         EvaluationContext
///         FunctionRegistry
/// ```
///
/// The evaluator never throws — every domain error (division by zero,
/// negative square root, undefined variable) is surfaced as
/// `ComplexResult.nan`.  Use [tryEvaluate] if you need exception
/// access for debugging.
class Evaluator {
  /// The context providing variable bindings and angle mode.
  final EvaluationContext context;

  /// The registry providing built-in function implementations.
  final FunctionRegistry registry;

  const Evaluator({
    this.context = const EvaluationContext(),
    this.registry = const FunctionRegistry(),
  });

  /// Evaluates [node] and returns the result.
  ///
  /// Never throws — every error (including undefined variables) produces
  /// `ComplexResult.nan`.  For exception access during testing, use
  /// [tryEvaluate] instead.
  ComplexResult evaluate(AstNode node) {
    try {
      return _evaluate(node);
    } catch (_) {
      return ComplexResult.nan;
    }
  }

  /// Evaluates [node] and lets all exceptions propagate.
  ///
  /// Useful for testing and debugging.
  ComplexResult tryEvaluate(AstNode node) => _evaluate(node);

  /// Returns a new [Evaluator] with [context] replaced.
  Evaluator withContext(EvaluationContext newContext) =>
      Evaluator(context: newContext, registry: registry);

  /// Returns a new [Evaluator] with [registry] replaced.
  Evaluator withRegistry(FunctionRegistry newRegistry) =>
      Evaluator(context: context, registry: newRegistry);

  // ═══════════════════════════════════════════════════════════════
  // Internal: recursive dispatch
  // ═══════════════════════════════════════════════════════════════

  ComplexResult _evaluate(AstNode node) {
    return switch (node) {
      NumberNode n => _evalNumber(n),
      VariableNode v => _evalVariable(v),
      ConstantNode c => _evalConstant(c),
      UnaryOpNode u => _evalUnary(u),
      BinaryOpNode b => _evalBinary(b),
      FunctionNode f => _evalFunction(f),
    };
  }

  // ── Leaf nodes ────────────────────────────────────────────────

  ComplexResult _evalNumber(NumberNode node) =>
      ComplexResult(real: node.value, angleMode: context.angleMode);

  ComplexResult _evalVariable(VariableNode node) =>
      ComplexResult(
        real: context.resolveVariable(node.name),
        angleMode: context.angleMode,
      );

  ComplexResult _evalConstant(ConstantNode node) {
    final value = switch (node.constant) {
      ConstantType.pi => math.pi,
      ConstantType.e => math.e,
    };
    return ComplexResult(real: value, angleMode: context.angleMode);
  }

  // ── Unary operators ───────────────────────────────────────────

  ComplexResult _evalUnary(UnaryOpNode node) {
    final operand = _evaluate(node.operand);
    if (operand.isNaN) return ComplexResult.nan;

    return switch (node.operator) {
      UnaryOp.add => operand, // Identity
      UnaryOp.negate => ComplexResult(
          real: -operand.real,
          imaginary: -operand.imaginary,
          angleMode: context.angleMode,
        ),
      UnaryOp.factorial => _evalFactorial(operand),
      UnaryOp.percent => _evalPercent(operand),
    };
  }

  ComplexResult _evalFactorial(ComplexResult operand) {
    if (!operand.isReal) return ComplexResult.nan;

    final n = operand.real;
    // Factorial defined for non-negative integers
    if (n < 0 || n != n.roundToDouble()) return ComplexResult.nan;
    if (n > 170) return ComplexResult.nan; // beyond double precision

    final intVal = n.toInt();
    if (intVal == 0 || intVal == 1) return ComplexResult(real: 1.0);

    double result = 1.0;
    for (var i = 2; i <= intVal; i++) {
      result *= i;
    }
    return ComplexResult(real: result, angleMode: context.angleMode);
  }

  ComplexResult _evalPercent(ComplexResult operand) {
    if (!operand.isReal) return ComplexResult.nan;
    return ComplexResult(
      real: operand.real / 100.0,
      angleMode: context.angleMode,
    );
  }

  // ── Binary operators ──────────────────────────────────────────

  ComplexResult _evalBinary(BinaryOpNode node) {
    final left = _evaluate(node.left);
    final right = _evaluate(node.right);

    if (left.isNaN || right.isNaN) return ComplexResult.nan;

    return switch (node.operator) {
      BinaryOp.add => _binaryAdd(left, right),
      BinaryOp.subtract => _binarySubtract(left, right),
      BinaryOp.multiply => _binaryMultiply(left, right),
      BinaryOp.divide => _binaryDivide(left, right),
      BinaryOp.power => _binaryPower(left, right),
    };
  }

  ComplexResult _binaryAdd(ComplexResult a, ComplexResult b) =>
      ComplexResult(
        real: a.real + b.real,
        imaginary: a.imaginary + b.imaginary,
        angleMode: context.angleMode,
      );

  ComplexResult _binarySubtract(ComplexResult a, ComplexResult b) =>
      ComplexResult(
        real: a.real - b.real,
        imaginary: a.imaginary - b.imaginary,
        angleMode: context.angleMode,
      );

  ComplexResult _binaryMultiply(ComplexResult a, ComplexResult b) {
    if (a.isReal && b.isReal) {
      return ComplexResult(
        real: a.real * b.real,
        angleMode: context.angleMode,
      );
    }
    // (a+bi)(c+di) = (ac - bd) + (ad + bc)i
    return ComplexResult(
      real: a.real * b.real - a.imaginary * b.imaginary,
      imaginary: a.real * b.imaginary + a.imaginary * b.real,
      angleMode: context.angleMode,
    );
  }

  ComplexResult _binaryDivide(ComplexResult a, ComplexResult b) {
    if (b.isReal && b.real == 0.0) return ComplexResult.nan;
    if (b.isReal) {
      return ComplexResult(
        real: a.real / b.real,
        imaginary: a.imaginary / b.real,
        angleMode: context.angleMode,
      );
    }
    // (a+bi)/(c+di) = (ac+bd)/(c²+d²) + (bc-ad)/(c²+d²)i
    final denom = b.real * b.real + b.imaginary * b.imaginary;
    if (denom == 0.0) return ComplexResult.nan;
    return ComplexResult(
      real: (a.real * b.real + a.imaginary * b.imaginary) / denom,
      imaginary: (a.imaginary * b.real - a.real * b.imaginary) / denom,
      angleMode: context.angleMode,
    );
  }

  ComplexResult _binaryPower(ComplexResult a, ComplexResult b) {
    if (a.isReal && b.isReal) {
      final base = a.real;
      final exp = b.real;
      if (base < 0 && exp != exp.roundToDouble()) {
        // Negative base raised to non-integer exponent → complex
        return _powComplex(a, b);
      }
      final result = math.pow(base, exp).toDouble();
      if (result.isNaN || result.isInfinite) return ComplexResult.nan;
      return ComplexResult(real: result, angleMode: context.angleMode);
    }
    if (a.isReal && a.real == 0.0 && b.real > 0) {
      // 0^positive = 0
      return ComplexResult(real: 0.0, angleMode: context.angleMode);
    }
    return _powComplex(a, b);
  }

  /// Complex exponentiation via polar form: z^w = e^(w · ln(z))
  ComplexResult _powComplex(ComplexResult a, ComplexResult b) {
    // ln(z) = ln(|z|) + i·arg(z)
    final mag = a.magnitude;
    if (mag == 0.0) {
      // 0^positive = 0 handled above; 0^0 or 0^negative = NaN
      return ComplexResult.nan;
    }
    final lnR = math.log(mag);
    final theta = a.phase;

    // w · ln(z) = (b.real + i·b.imag) · (lnR + i·theta)
    final realPart = b.real * lnR - b.imaginary * theta;
    final imagPart = b.real * theta + b.imaginary * lnR;

    // e^(realPart + i·imagPart) = e^realPart · (cos(imagPart) + i·sin(imagPart))
    final scale = math.exp(realPart);
    if (scale.isInfinite || scale.isNaN) return ComplexResult.nan;

    return ComplexResult(
      real: scale * math.cos(imagPart),
      imaginary: scale * math.sin(imagPart),
      angleMode: context.angleMode,
    );
  }

  // ── Function calls ────────────────────────────────────────────

  ComplexResult _evalFunction(FunctionNode node) {
    // Evaluate all argument nodes first
    final args = <ComplexResult>[];
    for (final argNode in node.arguments) {
      final arg = _evaluate(argNode);
      if (arg.isNaN) return ComplexResult.nan;
      args.add(arg);
    }

    try {
      return registry.call(node.name, args, context.angleMode);
    } on ArgumentError {
      return ComplexResult.nan;
    } catch (_) {
      return ComplexResult.nan;
    }
  }
}
