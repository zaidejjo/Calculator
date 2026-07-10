import 'dart:convert';

// ─────────────────────────────────────────────────────────────────────────────
// Operator Enums
// ─────────────────────────────────────────────────────────────────────────────

/// Binary arithmetic operators with standard algebraic semantics.
enum BinaryOp {
  add,
  subtract,
  multiply,
  divide,
  power;

  /// Human-readable symbol for this operator.
  String get symbol => switch (this) {
        BinaryOp.add => '+',
        BinaryOp.subtract => '-',
        BinaryOp.multiply => '*',
        BinaryOp.divide => '/',
        BinaryOp.power => '^',
      };
}

/// Unary (prefix) operators.
enum UnaryOp {
  /// Arithmetic negation: `-x`
  negate,

  /// Identity / explicit positive: `+x`
  add,

  /// Postfix factorial — parsed as prefix node but represents `n!`
  factorial,

  /// Percentage — parsed as prefix node but represents `n%`
  percent;

  /// Human-readable symbol for this operator.
  String get symbol => switch (this) {
        UnaryOp.negate => '-',
        UnaryOp.add => '+',
        UnaryOp.factorial => '!',
        UnaryOp.percent => '%',
      };
}

// ─────────────────────────────────────────────────────────────────────────────
// AST Node Hierarchy
// ─────────────────────────────────────────────────────────────────────────────

/// Root of the sealed AST node hierarchy.
///
/// Every node is:
///   - **Immutable** — all fields are `final`
///   - **Serialisable** — `toJson()` / `fromJson()` for Isolate boundaries
///   - **Equatable** — value equality for testing
///
/// This is the core data structure that flows from the [Parser],
/// through BLoC serialisation, and into the [Evaluator].
sealed class AstNode {
  const AstNode();

  /// Serialises this node to a plain JSON-compatible map.
  ///
  /// The map contains no function references, no closures, and no
  /// Flutter types — it is **Isolate-safe** and can be passed to
  /// `SendPort.send()` or serialised with `jsonEncode`.
  Map<String, dynamic> toJson();

  /// Deserialises an [AstNode] from the JSON map produced by [toJson].
  ///
  /// Returns `null` if [json] is `null` or if the `type` field is
  /// missing or unrecognised.
  static AstNode? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return switch (json['type'] as String?) {
      'number' => NumberNode.fromJson(json),
      'variable' => VariableNode.fromJson(json),
      'constant' => ConstantNode.fromJson(json),
      'unary' => UnaryOpNode.fromJson(json),
      'binary' => BinaryOpNode.fromJson(json),
      'function' => FunctionNode.fromJson(json),
      _ => null,
    };
  }

  /// Deep equality check used by `==` overrides.
  bool equals(AstNode other);

  /// Parenthesised infix notation for debugging.
  @override
  String toString();
}

// ─────────────────────────────────────────────────────────────────────────────
// NumberNode
// ─────────────────────────────────────────────────────────────────────────────

/// A numeric literal node — represents a constant floating-point value.
///
/// JSON shape: `{"type": "number", "value": 3.14}`
final class NumberNode extends AstNode {
  /// The parsed numeric value.
  final double value;

  const NumberNode(this.value);

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': 'number',
        'value': value,
      };

  static NumberNode fromJson(Map<String, dynamic> json) =>
      NumberNode((json['value'] as num).toDouble());

  @override
  bool equals(AstNode other) =>
      other is NumberNode && other.value == value;

  @override
  bool operator ==(Object other) => other is AstNode && equals(other);

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() {
    if (value == value.roundToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    return value.toString();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// VariableNode
// ─────────────────────────────────────────────────────────────────────────────

/// A named variable node (e.g. `x`, `y`, `theta`).
///
/// JSON shape: `{"type": "variable", "name": "x"}`
final class VariableNode extends AstNode {
  /// The variable name as written in the expression.
  final String name;

  const VariableNode(this.name);

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': 'variable',
        'name': name,
      };

  static VariableNode fromJson(Map<String, dynamic> json) =>
      VariableNode(json['name'] as String);

  @override
  bool equals(AstNode other) =>
      other is VariableNode && other.name == name;

  @override
  bool operator ==(Object other) => other is AstNode && equals(other);

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => name;
}

// ─────────────────────────────────────────────────────────────────────────────
// ConstantNode
// ─────────────────────────────────────────────────────────────────────────────

/// A well-known mathematical constant: π or e.
///
/// JSON shape: `{"type": "constant", "constant": "pi"}`
final class ConstantNode extends AstNode {
  /// Which constant this node represents.
  final ConstantType constant;

  const ConstantNode(this.constant);

  /// Shorthand for π.
  static const ConstantNode pi = ConstantNode(ConstantType.pi);

  /// Shorthand for e.
  static const ConstantNode e = ConstantNode(ConstantType.e);

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': 'constant',
        'constant': constant.name,
      };

  static ConstantNode fromJson(Map<String, dynamic> json) =>
      ConstantNode(ConstantType.values.byName(json['constant'] as String));

  @override
  bool equals(AstNode other) =>
      other is ConstantNode && other.constant == constant;

  @override
  bool operator ==(Object other) => other is AstNode && equals(other);

  @override
  int get hashCode => constant.hashCode;

  @override
  String toString() => constant.name;
}

/// The set of recognised mathematical constants.
enum ConstantType {
  /// π — 3.14159… (circle constant)
  pi,

  /// e — 2.71828… (Euler's number)
  e;
}

// ─────────────────────────────────────────────────────────────────────────────
// UnaryOpNode
// ─────────────────────────────────────────────────────────────────────────────

/// A unary (prefix) operator applied to a single operand.
///
/// JSON shape:
/// ```json
/// {"type": "unary", "op": "negate", "operand": <AstNode>}
/// ```
final class UnaryOpNode extends AstNode {
  /// The operator.
  final UnaryOp operator;

  /// The operand sub-tree.
  final AstNode operand;

  const UnaryOpNode({required this.operator, required this.operand});

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': 'unary',
        'op': operator.name,
        'operand': operand.toJson(),
      };

  static UnaryOpNode fromJson(Map<String, dynamic> json) =>
      UnaryOpNode(
        operator: UnaryOp.values.byName(json['op'] as String),
        operand: AstNode.fromJson(json['operand'] as Map<String, dynamic>)!,
      );

  @override
  bool equals(AstNode other) =>
      other is UnaryOpNode &&
      other.operator == operator &&
      other.operand.equals(operand);

  @override
  bool operator ==(Object other) => other is AstNode && equals(other);

  @override
  int get hashCode => Object.hash(operator, operand);

  @override
  String toString() => '(${operator.symbol}${operand.toString()})';
}

// ─────────────────────────────────────────────────────────────────────────────
// BinaryOpNode
// ─────────────────────────────────────────────────────────────────────────────

/// A binary (infix) operator applied to a left and right operand.
///
/// JSON shape:
/// ```json
/// {"type": "binary", "op": "add", "left": <AstNode>, "right": <AstNode>}
/// ```
final class BinaryOpNode extends AstNode {
  /// The operator.
  final BinaryOp operator;

  /// Left-hand side operand.
  final AstNode left;

  /// Right-hand side operand.
  final AstNode right;

  const BinaryOpNode({
    required this.operator,
    required this.left,
    required this.right,
  });

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': 'binary',
        'op': operator.name,
        'left': left.toJson(),
        'right': right.toJson(),
      };

  static BinaryOpNode fromJson(Map<String, dynamic> json) =>
      BinaryOpNode(
        operator: BinaryOp.values.byName(json['op'] as String),
        left: AstNode.fromJson(json['left'] as Map<String, dynamic>)!,
        right: AstNode.fromJson(json['right'] as Map<String, dynamic>)!,
      );

  @override
  bool equals(AstNode other) =>
      other is BinaryOpNode &&
      other.operator == operator &&
      other.left.equals(left) &&
      other.right.equals(right);

  @override
  bool operator ==(Object other) => other is AstNode && equals(other);

  @override
  int get hashCode => Object.hash(operator, left, right);

  @override
  String toString() => '(${left.toString()} ${operator.symbol} ${right.toString()})';
}

// ─────────────────────────────────────────────────────────────────────────────
// FunctionNode
// ─────────────────────────────────────────────────────────────────────────────

/// A named function call with zero or more arguments.
///
/// JSON shape:
/// ```json
/// {"type": "function", "name": "sin", "arguments": [<AstNode>, ...]}
/// ```
final class FunctionNode extends AstNode {
  /// Function name as written in the expression (e.g. `"sin"`, `"max"`).
  final String name;

  /// The argument expressions.
  final List<AstNode> arguments;

  const FunctionNode(this.name, {required this.arguments});

  /// Number of arguments.
  int get arity => arguments.length;

  /// Whether this function takes no arguments.
  bool get hasArgs => arguments.isNotEmpty;

  @override
  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': 'function',
        'name': name,
        'arguments': arguments.map((a) => a.toJson()).toList(),
      };

  static FunctionNode fromJson(Map<String, dynamic> json) =>
      FunctionNode(
        json['name'] as String,
        arguments: (json['arguments'] as List<dynamic>)
            .map((a) => AstNode.fromJson(a as Map<String, dynamic>)!)
            .toList(),
      );

  @override
  bool equals(AstNode other) =>
      other is FunctionNode &&
      other.name == name &&
      other.arguments.length == arguments.length &&
      _listEquals(other.arguments, arguments);

  @override
  bool operator ==(Object other) => other is AstNode && equals(other);

  @override
  int get hashCode => Object.hash(name, Object.hashAll(arguments));

  @override
  String toString() {
    final args = arguments.map((a) => a.toString()).join(', ');
    return '$name($args)';
  }

  static bool _listEquals(List<AstNode> a, List<AstNode> b) {
    for (var i = 0; i < a.length; i++) {
      if (!a[i].equals(b[i])) return false;
    }
    return true;
  }
}
