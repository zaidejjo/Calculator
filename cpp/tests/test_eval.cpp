#include <QtTest/QtTest>
#include "engine/ASTNode.h"
#include "engine/Lexer.h"
#include "engine/Parser.h"
#include "engine/Token.h"

#include <cmath>
#include <memory>
#include <unordered_map>

using namespace calculator::engine;

// ── Helper: parse and evaluate an expression ────────────────────
static Complex evalExpr(const std::string& expr,
                        const std::unordered_map<std::string, double>& vars = {},
                        bool degreeMode = false)
{
    Lexer lexer(expr);
    auto tokens = lexer.tokenize();
    Parser parser(std::move(tokens));
    auto rpn = parser.parseToRPN();
    auto ast = ASTBuilder::buildFromRPN(rpn);
    Context ctx;
    ctx.variables = vars;
    ctx.isDegreeMode = degreeMode;
    return ast->evaluate(ctx);
}

class TestEval : public QObject {
    Q_OBJECT

private slots:
    // ── Basic arithmetic ───────────────────────────────────
    void testAddition();
    void testSubtraction();
    void testMultiplication();
    void testDivision();
    void testPower();

    // ── Precedence ─────────────────────────────────────────
    void testPrecedenceEval();
    void testParenthesesEval();

    // ── Unary minus ────────────────────────────────────────
    void testUnaryMinus();
    void testUnaryMinusInExpression();

    // ── Variables ──────────────────────────────────────────
    void testVariableLookup();
    void testUnknownVariable();

    // ── Functions ────────────────────────────────────────────
    void testSin();
    void testCos();
    void testTan();
    void testSqrt();
    void testLog();
    void testLn();
    void testAbs();
    void testExp();
    void testFloorCeilRound();
    void testSign();
    void testMinMax();
    void testAtan2();

    // ── Degree mode ────────────────────────────────────────
    void testDegreeMode();

    // ── Comparison operators ───────────────────────────────
    void testComparisons();

    // ── Error handling ───────────────────────────────────
    void testDivisionByZero();
    void testModByZero();

    // ── Edge cases ─────────────────────────────────────────
    void testZero();
    void testNegativeNumbers();
    void testNestedExpression();
};

// ═══════════════════════════════════════════════════════════════
//  Basic arithmetic
// ═══════════════════════════════════════════════════════════════

void TestEval::testAddition() {
    Complex result = evalExpr("3 + 5");
    QCOMPARE(result.real(), 8.0);
    QCOMPARE(result.imag(), 0.0);
}

void TestEval::testSubtraction() {
    Complex result = evalExpr("10 - 4");
    QCOMPARE(result.real(), 6.0);
}

void TestEval::testMultiplication() {
    Complex result = evalExpr("7 * 8");
    QCOMPARE(result.real(), 56.0);
}

void TestEval::testDivision() {
    Complex result = evalExpr("20 / 4");
    QCOMPARE(result.real(), 5.0);
}

void TestEval::testPower() {
    Complex result = evalExpr("2^3");
    QCOMPARE(result.real(), 8.0);
}

// ═══════════════════════════════════════════════════════════════
//  Precedence
// ═══════════════════════════════════════════════════════════════

void TestEval::testPrecedenceEval() {
    // 3 + 5 * 2 = 3 + 10 = 13
    Complex result = evalExpr("3 + 5 * 2");
    QCOMPARE(result.real(), 13.0);
}

void TestEval::testParenthesesEval() {
    // (3 + 5) * 2 = 8 * 2 = 16
    Complex result = evalExpr("(3 + 5) * 2");
    QCOMPARE(result.real(), 16.0);
}

// ═══════════════════════════════════════════════════════════════
//  Unary minus
// ═══════════════════════════════════════════════════════════════

void TestEval::testUnaryMinus() {
    Complex result = evalExpr("-5");
    QCOMPARE(result.real(), -5.0);
}

void TestEval::testUnaryMinusInExpression() {
    // 3 * -5 = -15
    Complex result = evalExpr("3 * -5");
    QCOMPARE(result.real(), -15.0);
}

// ═══════════════════════════════════════════════════════════════
//  Variables
// ═══════════════════════════════════════════════════════════════

void TestEval::testVariableLookup() {
    Complex result = evalExpr("x + 1", {{"x", 5.0}});
    QCOMPARE(result.real(), 6.0);
}

void TestEval::testUnknownVariable() {
    Complex result = evalExpr("unknown_var");
    QVERIFY(std::isnan(result.real()));
}

// ═══════════════════════════════════════════════════════════════
//  Functions
// ═══════════════════════════════════════════════════════════════

void TestEval::testSin() {
    // sin(0) = 0
    Complex result = evalExpr("sin(0)");
    QCOMPARE(result.real(), 0.0);
}

void TestEval::testCos() {
    // cos(0) = 1
    Complex result = evalExpr("cos(0)");
    QCOMPARE(result.real(), 1.0);
}

void TestEval::testTan() {
    // tan(0) = 0
    Complex result = evalExpr("tan(0)");
    QCOMPARE(result.real(), 0.0);
}

void TestEval::testSqrt() {
    // sqrt(9) = 3
    Complex result = evalExpr("sqrt(9)");
    QCOMPARE(result.real(), 3.0);
}

void TestEval::testLog() {
    // log(100) = 2 (base 10)
    Complex result = evalExpr("log(100)");
    QCOMPARE(result.real(), 2.0);
}

void TestEval::testLn() {
    // ln(e) ≈ 1
    Complex result = evalExpr("ln(2.718281828459045)");
    QVERIFY(std::abs(result.real() - 1.0) < 1e-10);
}

void TestEval::testAbs() {
    Complex result = evalExpr("abs(-5)");
    QCOMPARE(result.real(), 5.0);
}

void TestEval::testExp() {
    // exp(0) = 1
    Complex result = evalExpr("exp(0)");
    QCOMPARE(result.real(), 1.0);
}

void TestEval::testFloorCeilRound() {
    QCOMPARE(evalExpr("floor(3.7)").real(), 3.0);
    QCOMPARE(evalExpr("ceil(3.2)").real(), 4.0);
    QCOMPARE(evalExpr("round(3.5)").real(), 4.0);
}

void TestEval::testSign() {
    QCOMPARE(evalExpr("sign(5)").real(), 1.0);
    QCOMPARE(evalExpr("sign(-3)").real(), -1.0);
    QCOMPARE(evalExpr("sign(0)").real(), 0.0);
}

void TestEval::testMinMax() {
    QCOMPARE(evalExpr("min(3, 7)").real(), 3.0);
    QCOMPARE(evalExpr("max(3, 7)").real(), 7.0);
}

void TestEval::testAtan2() {
    // atan2(0, 1) = 0
    Complex result = evalExpr("atan2(0, 1)");
    QCOMPARE(result.real(), 0.0);
}

// ═══════════════════════════════════════════════════════════════
//  Degree mode
// ═══════════════════════════════════════════════════════════════

void TestEval::testDegreeMode() {
    // sin(90°) = 1
    Complex result = evalExpr("sin(90)", {}, true);
    QVERIFY(std::abs(result.real() - 1.0) < 1e-10);

    // cos(180°) = -1
    result = evalExpr("cos(180)", {}, true);
    QVERIFY(std::abs(result.real() + 1.0) < 1e-10);
}

// ═══════════════════════════════════════════════════════════════
//  Comparison operators
// ═══════════════════════════════════════════════════════════════

void TestEval::testComparisons() {
    QCOMPARE(evalExpr("3 < 5").real(), 1.0);
    QCOMPARE(evalExpr("3 > 5").real(), 0.0);
    QCOMPARE(evalExpr("3 <= 3").real(), 1.0);
    QCOMPARE(evalExpr("3 >= 5").real(), 0.0);
    QCOMPARE(evalExpr("3 == 3").real(), 1.0);
    QCOMPARE(evalExpr("3 != 3").real(), 0.0);
}

// ═══════════════════════════════════════════════════════════════
//  Error handling
// ═══════════════════════════════════════════════════════════════

void TestEval::testDivisionByZero() {
    Complex result = evalExpr("1 / 0");
    QVERIFY(std::isinf(result.real()));
}

void TestEval::testModByZero() {
    Complex result = evalExpr("5 % 0");
    QVERIFY(std::isnan(result.real()));
}

// ═══════════════════════════════════════════════════════════════
//  Edge cases
// ═══════════════════════════════════════════════════════════════

void TestEval::testZero() {
    QCOMPARE(evalExpr("0").real(), 0.0);
}

void TestEval::testNegativeNumbers() {
    QCOMPARE(evalExpr("-3 + 7").real(), 4.0);
    QCOMPARE(evalExpr("5 - -3").real(), 8.0);
}

void TestEval::testNestedExpression() {
    // 2 * (3 + 4) ^ 2 = 2 * 49 = 98
    Complex result = evalExpr("2 * (3 + 4)^2");
    QCOMPARE(result.real(), 98.0);
}

QTEST_MAIN(TestEval)
#include "test_eval.moc"