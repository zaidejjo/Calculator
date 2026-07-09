#include <QtTest/QtTest>
#include "engine/ASTNode.h"
#include "engine/Lexer.h"
#include "engine/Parser.h"
#include "engine/Token.h"

#include <cmath>
#include <memory>

using namespace calculator::engine;

// ── Helper: parse expression string to AST ──────────────────────
static std::unique_ptr<ASTNode> parseToAST(const std::string& expr) {
    Lexer lexer(expr);
    auto tokens = lexer.tokenize();
    Parser parser(std::move(tokens));
    auto rpn = parser.parseToRPN();
    return ASTBuilder::buildFromRPN(rpn);
}

class TestAST : public QObject {
    Q_OBJECT

private slots:
    // ── Node construction ───────────────────────────────────
    void testNumberNode();
    void testVariableNode();

    // ── Tree topology ───────────────────────────────────────
    void testSimpleBinaryOp();
    void testPrecedenceTree();
    void testParenthesesTree();
    void testNestedBinaryOps();

    // ── Unary minus ─────────────────────────────────────────
    void testUnaryMinusTree();

    // ── Function calls ──────────────────────────────────────
    void testFunctionCallTree();
    void testNestedFunctionTree();

    // ── Error cases ─────────────────────────────────────────
    void testEmptyExpression();
    void testTooManyOperands();

    // ── Dynamic casts for type verification ─────────────────
    void testNodeTypes();
};

// ═══════════════════════════════════════════════════════════════
//  Node construction
// ═══════════════════════════════════════════════════════════════

void TestAST::testNumberNode() {
    NumberNode node(Complex(42.0, 0.0));
    QCOMPARE(node.value().real(), 42.0);
    QCOMPARE(node.value().imag(), 0.0);
}

void TestAST::testVariableNode() {
    VariableNode node("x");
    QCOMPARE(node.name(), "x");
}

// ═══════════════════════════════════════════════════════════════
//  Tree topology
// ═══════════════════════════════════════════════════════════════

void TestAST::testSimpleBinaryOp() {
    // "3 + 5" → BinaryOpNode(Add, Number(3), Number(5))
    auto ast = parseToAST("3 + 5");
    QVERIFY(ast != nullptr);

    auto* binOp = dynamic_cast<BinaryOpNode*>(ast.get());
    QVERIFY(binOp != nullptr);
    QCOMPARE(binOp->op(), BinaryOpNode::Op::Add);

    const auto* left = dynamic_cast<const NumberNode*>(&binOp->left());
    QVERIFY(left != nullptr);
    QCOMPARE(left->value().real(), 3.0);

    const auto* right = dynamic_cast<const NumberNode*>(&binOp->right());
    QVERIFY(right != nullptr);
    QCOMPARE(right->value().real(), 5.0);
}

void TestAST::testPrecedenceTree() {
    // "3 + 5 * 2" → BinaryOpNode(Add, Number(3), BinaryOpNode(Mul, Number(5), Number(2)))
    auto ast = parseToAST("3 + 5 * 2");
    QVERIFY(ast != nullptr);

    auto* add = dynamic_cast<BinaryOpNode*>(ast.get());
    QVERIFY(add != nullptr);
    QCOMPARE(add->op(), BinaryOpNode::Op::Add);

    // Left child should be Number(3)
    const auto* leftNum = dynamic_cast<const NumberNode*>(&add->left());
    QVERIFY(leftNum != nullptr);
    QCOMPARE(leftNum->value().real(), 3.0);

    // Right child should be BinaryOpNode(Mul, 5, 2)
    const auto* mul = dynamic_cast<const BinaryOpNode*>(&add->right());
    QVERIFY(mul != nullptr);
    QCOMPARE(mul->op(), BinaryOpNode::Op::Mul);

    const auto* mulLeft = dynamic_cast<const NumberNode*>(&mul->left());
    QVERIFY(mulLeft != nullptr);
    QCOMPARE(mulLeft->value().real(), 5.0);

    const auto* mulRight = dynamic_cast<const NumberNode*>(&mul->right());
    QVERIFY(mulRight != nullptr);
    QCOMPARE(mulRight->value().real(), 2.0);
}

void TestAST::testParenthesesTree() {
    // "(3 + 5) * 2" → BinaryOpNode(Mul, BinaryOpNode(Add, 3, 5), Number(2))
    auto ast = parseToAST("(3 + 5) * 2");
    QVERIFY(ast != nullptr);

    auto* mul = dynamic_cast<BinaryOpNode*>(ast.get());
    QVERIFY(mul != nullptr);
    QCOMPARE(mul->op(), BinaryOpNode::Op::Mul);

    // Left child should be BinaryOpNode(Add, 3, 5)
    const auto* add = dynamic_cast<const BinaryOpNode*>(&mul->left());
    QVERIFY(add != nullptr);
    QCOMPARE(add->op(), BinaryOpNode::Op::Add);

    // Right child should be Number(2)
    const auto* right = dynamic_cast<const NumberNode*>(&mul->right());
    QVERIFY(right != nullptr);
    QCOMPARE(right->value().real(), 2.0);
}

void TestAST::testNestedBinaryOps() {
    // "((3 + 5) * 2)" → same as above
    auto ast = parseToAST("((3 + 5) * 2)");
    QVERIFY(ast != nullptr);

    auto* mul = dynamic_cast<BinaryOpNode*>(ast.get());
    QVERIFY(mul != nullptr);
    QCOMPARE(mul->op(), BinaryOpNode::Op::Mul);
}

// ═══════════════════════════════════════════════════════════════
//  Unary minus
// ═══════════════════════════════════════════════════════════════

void TestAST::testUnaryMinusTree() {
    // "-5" → BinaryOpNode(Sub, Number(0), Number(5))
    auto ast = parseToAST("-5");
    QVERIFY(ast != nullptr);

    auto* sub = dynamic_cast<BinaryOpNode*>(ast.get());
    QVERIFY(sub != nullptr);
    QCOMPARE(sub->op(), BinaryOpNode::Op::Sub);

    const auto* left = dynamic_cast<const NumberNode*>(&sub->left());
    QVERIFY(left != nullptr);
    QCOMPARE(left->value().real(), 0.0);

    const auto* right = dynamic_cast<const NumberNode*>(&sub->right());
    QVERIFY(right != nullptr);
    QCOMPARE(right->value().real(), 5.0);
}

// ═══════════════════════════════════════════════════════════════
//  Function calls
// ═══════════════════════════════════════════════════════════════

void TestAST::testFunctionCallTree() {
    // "sin(x)" → FunctionNode("sin", [VariableNode("x")])
    auto ast = parseToAST("sin(x)");
    QVERIFY(ast != nullptr);

    const auto* func = dynamic_cast<const FunctionNode*>(ast.get());
    QVERIFY(func != nullptr);
    QCOMPARE(func->name(), "sin");
    QCOMPARE(func->args().size(), size_t(1));

    const auto* arg = dynamic_cast<const VariableNode*>(func->args()[0].get());
    QVERIFY(arg != nullptr);
    QCOMPARE(arg->name(), "x");
}

void TestAST::testNestedFunctionTree() {
    // "cos(sin(x))" → FunctionNode("cos", [FunctionNode("sin", [VariableNode("x")])])
    auto ast = parseToAST("cos(sin(x))");
    QVERIFY(ast != nullptr);

    const auto* cos = dynamic_cast<const FunctionNode*>(ast.get());
    QVERIFY(cos != nullptr);
    QCOMPARE(cos->name(), "cos");
    QCOMPARE(cos->args().size(), size_t(1));

    const auto* sin = dynamic_cast<const FunctionNode*>(cos->args()[0].get());
    QVERIFY(sin != nullptr);
    QCOMPARE(sin->name(), "sin");
    QCOMPARE(sin->args().size(), size_t(1));

    const auto* arg = dynamic_cast<const VariableNode*>(sin->args()[0].get());
    QVERIFY(arg != nullptr);
    QCOMPARE(arg->name(), "x");
}

// ═══════════════════════════════════════════════════════════════
//  Error cases
// ═══════════════════════════════════════════════════════════════

void TestAST::testEmptyExpression() {
    std::vector<Token> empty;
    QVERIFY_THROWS_EXCEPTION(ParseError, ASTBuilder::buildFromRPN(empty));
}

void TestAST::testTooManyOperands() {
    // RPN with too many operands: "3 5" (no operator)
    Lexer lexer("3 5");
    auto tokens = lexer.tokenize();
    // This will produce: Number(3), Number(5), EndOfInput
    // The parser will output: Number(3), Number(5) (operators go to output)
    // Wait — actually the parser will just output both numbers since there's no operator
    Parser parser(std::move(tokens));
    auto rpn = parser.parseToRPN();
    // RPN should be: 3, 5 (two numbers, no operator)
    QVERIFY_THROWS_EXCEPTION(ParseError, ASTBuilder::buildFromRPN(rpn));
}

// ═══════════════════════════════════════════════════════════════
//  Dynamic type verification
// ═══════════════════════════════════════════════════════════════

void TestAST::testNodeTypes() {
    // Verify that different expressions produce correct node types
    auto numAst = parseToAST("42");
    QVERIFY(dynamic_cast<NumberNode*>(numAst.get()) != nullptr);

    auto varAst = parseToAST("x");
    QVERIFY(dynamic_cast<VariableNode*>(varAst.get()) != nullptr);

    auto binAst = parseToAST("3 - 5");
    QVERIFY(dynamic_cast<BinaryOpNode*>(binAst.get()) != nullptr);

    auto funcAst = parseToAST("sqrt(9)");
    QVERIFY(dynamic_cast<FunctionNode*>(funcAst.get()) != nullptr);
}

QTEST_MAIN(TestAST)
#include "test_ast.moc"