#include <QtTest/QtTest>
#include "engine/Lexer.h"
#include "engine/Parser.h"
#include "engine/Token.h"

#include <vector>
#include <string>
#include <sstream>

using namespace calculator::engine;

// ── Helper: tokenize then parse to RPN ─────────────────────────
static std::vector<Token> parseToRPN(const std::string& expr) {
    Lexer lexer(expr);
    auto tokens = lexer.tokenize();
    Parser parser(std::move(tokens));
    return parser.parseToRPN();
}

class TestParser : public QObject {
    Q_OBJECT

private slots:
    // ── Basic arithmetic ───────────────────────────────────
    void testSimpleAddition();
    void testSimpleSubtraction();
    void testSimpleMultiplication();
    void testSimpleDivision();

    // ── Precedence ─────────────────────────────────────────
    void testPrecedenceMulBeforeAdd();
    void testPrecedencePowBeforeMul();
    void testPrecedenceMultipleSameLevel();

    // ── Parentheses ────────────────────────────────────────
    void testParenthesesOverridePrecedence();
    void testNestedParentheses();

    // ── Unary minus ────────────────────────────────────────
    void testUnaryMinusAtStart();
    void testUnaryMinusAfterOperator();
    void testUnaryMinusAfterLParen();
    void testDoubleUnaryMinus();

    // ── Function calls ─────────────────────────────────────
    void testSimpleFunctionCall();
    void testFunctionWithExpression();
    void testNestedFunction();

    // ── Mixed expressions ──────────────────────────────────
    void testComplexExpression();
    void testPowerExpression();

    // ── Comparison operators ───────────────────────────────
    void testComparisonOperators();

    // ── Error cases ────────────────────────────────────────
    void testMismatchedParens();
    void testMisplacedComma();

    // ── Edge cases ────────────────────────────────────
    void testSingleNumber();
    void testSingleVariable();
    void testMultipleOperators();
};

// ═══════════════════════════════════════════════════════════════
//  Basic arithmetic
// ═══════════════════════════════════════════════════════════════

void TestParser::testSimpleAddition() {
    // "3 + 5" → RPN: 3 5 +
    auto rpn = parseToRPN("3 + 5");
    QCOMPARE(rpn.size(), size_t(3));
    QCOMPARE(rpn[0].numericValue, 3.0);
    QCOMPARE(rpn[1].numericValue, 5.0);
    QVERIFY(rpn[2].is(TokenType::Operator));
    QCOMPARE(rpn[2].text, "+");
}

void TestParser::testSimpleSubtraction() {
    // "10 - 4" → RPN: 10 4 -
    auto rpn = parseToRPN("10 - 4");
    QCOMPARE(rpn.size(), size_t(3));
    QCOMPARE(rpn[0].numericValue, 10.0);
    QCOMPARE(rpn[1].numericValue, 4.0);
    QCOMPARE(rpn[2].text, "-");
}

void TestParser::testSimpleMultiplication() {
    // "7 * 8" → RPN: 7 8 *
    auto rpn = parseToRPN("7 * 8");
    QCOMPARE(rpn.size(), size_t(3));
    QCOMPARE(rpn[0].numericValue, 7.0);
    QCOMPARE(rpn[1].numericValue, 8.0);
    QCOMPARE(rpn[2].text, "*");
}

void TestParser::testSimpleDivision() {
    // "20 / 4" → RPN: 20 4 /
    auto rpn = parseToRPN("20 / 4");
    QCOMPARE(rpn.size(), size_t(3));
    QCOMPARE(rpn[0].numericValue, 20.0);
    QCOMPARE(rpn[1].numericValue, 4.0);
    QCOMPARE(rpn[2].text, "/");
}

// ═══════════════════════════════════════════════════════════════
//  Precedence
// ═══════════════════════════════════════════════════════════════

void TestParser::testPrecedenceMulBeforeAdd() {
    // "3 + 5 * 2" → RPN: 3 5 2 * +
    auto rpn = parseToRPN("3 + 5 * 2");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 3.0);
    QCOMPARE(rpn[1].numericValue, 5.0);
    QCOMPARE(rpn[2].numericValue, 2.0);
    QCOMPARE(rpn[3].text, "*");
    QCOMPARE(rpn[4].text, "+");
}

void TestParser::testPrecedencePowBeforeMul() {
    // "5 * 2^3" → RPN: 5 2 3 ^ *
    auto rpn = parseToRPN("5 * 2^3");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 5.0);
    QCOMPARE(rpn[1].numericValue, 2.0);
    QCOMPARE(rpn[2].numericValue, 3.0);
    QCOMPARE(rpn[3].text, "^");
    QCOMPARE(rpn[4].text, "*");
}

void TestParser::testPrecedenceMultipleSameLevel() {
    // "3 + 5 - 2" → RPN: 3 5 + 2 -  (left-associative)
    auto rpn = parseToRPN("3 + 5 - 2");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 3.0);
    QCOMPARE(rpn[1].numericValue, 5.0);
    QCOMPARE(rpn[2].text, "+");
    QCOMPARE(rpn[3].numericValue, 2.0);
    QCOMPARE(rpn[4].text, "-");
}

// ═══════════════════════════════════════════════════════════════
//  Parentheses
// ═══════════════════════════════════════════════════════════════

void TestParser::testParenthesesOverridePrecedence() {
    // "(3 + 5) * 2" → RPN: 3 5 + 2 *
    auto rpn = parseToRPN("(3 + 5) * 2");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 3.0);
    QCOMPARE(rpn[1].numericValue, 5.0);
    QCOMPARE(rpn[2].text, "+");
    QCOMPARE(rpn[3].numericValue, 2.0);
    QCOMPARE(rpn[4].text, "*");
}

void TestParser::testNestedParentheses() {
    // "((3 + 5) * 2)" → RPN: 3 5 + 2 *
    auto rpn = parseToRPN("((3 + 5) * 2)");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 3.0);
    QCOMPARE(rpn[1].numericValue, 5.0);
    QCOMPARE(rpn[2].text, "+");
    QCOMPARE(rpn[3].numericValue, 2.0);
    QCOMPARE(rpn[4].text, "*");
}

// ═══════════════════════════════════════════════════════════════
//  Unary minus
// ═══════════════════════════════════════════════════════════════

void TestParser::testUnaryMinusAtStart() {
    // "-5" → RPN: 0 5 -
    auto rpn = parseToRPN("-5");
    QCOMPARE(rpn.size(), size_t(3));
    QCOMPARE(rpn[0].numericValue, 0.0);
    QCOMPARE(rpn[1].numericValue, 5.0);
    QCOMPARE(rpn[2].text, "-");
}

void TestParser::testUnaryMinusAfterOperator() {
    // "3 * -5" → RPN: 3 0 5 - *
    auto rpn = parseToRPN("3 * -5");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 3.0);
    QCOMPARE(rpn[1].numericValue, 0.0);
    QCOMPARE(rpn[2].numericValue, 5.0);
    QCOMPARE(rpn[3].text, "-");
    QCOMPARE(rpn[4].text, "*");
}

void TestParser::testUnaryMinusAfterLParen() {
    // "(-3 + 5)" → RPN: 0 3 - 5 +
    auto rpn = parseToRPN("(-3 + 5)");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 0.0);
    QCOMPARE(rpn[1].numericValue, 3.0);
    QCOMPARE(rpn[2].text, "-");
    QCOMPARE(rpn[3].numericValue, 5.0);
    QCOMPARE(rpn[4].text, "+");
}

void TestParser::testDoubleUnaryMinus() {
    // "--5" → RPN: 0 0 5 - -
    auto rpn = parseToRPN("--5");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 0.0);
    QCOMPARE(rpn[1].numericValue, 0.0);
    QCOMPARE(rpn[2].numericValue, 5.0);
    QCOMPARE(rpn[3].text, "-");
    QCOMPARE(rpn[4].text, "-");
}

// ═══════════════════════════════════════════════════════════════
//  Function calls
// ═══════════════════════════════════════════════════════════════

void TestParser::testSimpleFunctionCall() {
    // "sin(x)" → RPN: x sin
    auto rpn = parseToRPN("sin(x)");
    QCOMPARE(rpn.size(), size_t(2));
    QVERIFY(rpn[0].is(TokenType::Identifier));
    QCOMPARE(rpn[0].text, "x");
    QVERIFY(rpn[1].is(TokenType::Identifier));
    QCOMPARE(rpn[1].text, "sin");
}

void TestParser::testFunctionWithExpression() {
    // "sin(3 + 5)" → RPN: 3 5 + sin
    auto rpn = parseToRPN("sin(3 + 5)");
    QCOMPARE(rpn.size(), size_t(4));
    QCOMPARE(rpn[0].numericValue, 3.0);
    QCOMPARE(rpn[1].numericValue, 5.0);
    QCOMPARE(rpn[2].text, "+");
    QCOMPARE(rpn[3].text, "sin");
}

void TestParser::testNestedFunction() {
    // "cos(sin(x))" → RPN: x sin cos
    auto rpn = parseToRPN("cos(sin(x))");
    QCOMPARE(rpn.size(), size_t(3));
    QCOMPARE(rpn[0].text, "x");
    QCOMPARE(rpn[1].text, "sin");
    QCOMPARE(rpn[2].text, "cos");
}

// ═══════════════════════════════════════════════════════════════
//  Mixed expressions
// ═══════════════════════════════════════════════════════════════

void TestParser::testComplexExpression() {
    // "5*sin(x)^2 + 3" → RPN: 5 x sin 2 ^ * 3 +
    auto rpn = parseToRPN("5*sin(x)^2 + 3");
    QCOMPARE(rpn.size(), size_t(8));
    QCOMPARE(rpn[0].numericValue, 5.0);
    QCOMPARE(rpn[1].text, "x");
    QCOMPARE(rpn[2].text, "sin");
    QCOMPARE(rpn[3].numericValue, 2.0);
    QCOMPARE(rpn[4].text, "^");
    QCOMPARE(rpn[5].text, "*");
    QCOMPARE(rpn[6].numericValue, 3.0);
    QCOMPARE(rpn[7].text, "+");
}

void TestParser::testPowerExpression() {
    // "2^3^2" → RPN: 2 3 2 ^ ^  (right-associative)
    auto rpn = parseToRPN("2^3^2");
    QCOMPARE(rpn.size(), size_t(5));
    QCOMPARE(rpn[0].numericValue, 2.0);
    QCOMPARE(rpn[1].numericValue, 3.0);
    QCOMPARE(rpn[2].numericValue, 2.0);
    QCOMPARE(rpn[3].text, "^");
    QCOMPARE(rpn[4].text, "^");
}

// ═══════════════════════════════════════════════════════════════
//  Comparison operators
// ═══════════════════════════════════════════════════════════════

void TestParser::testComparisonOperators() {
    // "x > 0" → RPN: x 0 >
    auto rpn = parseToRPN("x > 0");
    QCOMPARE(rpn.size(), size_t(3));
    QCOMPARE(rpn[0].text, "x");
    QCOMPARE(rpn[1].numericValue, 0.0);
    QCOMPARE(rpn[2].text, ">");
}

// ═══════════════════════════════════════════════════════════════
//  Error cases
// ═══════════════════════════════════════════════════════════════

void TestParser::testMismatchedParens() {
    Lexer lexer("(3 + 5");
    auto tokens = lexer.tokenize();
    Parser parser(std::move(tokens));
    QVERIFY_THROWS_EXCEPTION(ParseError, parser.parseToRPN());
}

void TestParser::testMisplacedComma() {
    Lexer lexer("3 , 5");
    auto tokens = lexer.tokenize();
    Parser parser(std::move(tokens));
    QVERIFY_THROWS_EXCEPTION(ParseError, parser.parseToRPN());
}

// ═══════════════════════════════════════════════════════════════
//  Edge cases
// ═══════════════════════════════════════════════════════════════

void TestParser::testSingleNumber() {
    auto rpn = parseToRPN("42");
    QCOMPARE(rpn.size(), size_t(1));
    QCOMPARE(rpn[0].numericValue, 42.0);
}

void TestParser::testSingleVariable() {
    auto rpn = parseToRPN("x");
    QCOMPARE(rpn.size(), size_t(1));
    QCOMPARE(rpn[0].text, "x");
}

void TestParser::testMultipleOperators() {
    // "3 + 5 * 2 - 8 / 4" → RPN: 3 5 2 * + 8 4 / -
    auto rpn = parseToRPN("3 + 5 * 2 - 8 / 4");
    QCOMPARE(rpn.size(), size_t(9));
    QCOMPARE(rpn[0].numericValue, 3.0);
    QCOMPARE(rpn[1].numericValue, 5.0);
    QCOMPARE(rpn[2].numericValue, 2.0);
    QCOMPARE(rpn[3].text, "*");
    QCOMPARE(rpn[4].text, "+");
    QCOMPARE(rpn[5].numericValue, 8.0);
    QCOMPARE(rpn[6].numericValue, 4.0);
    QCOMPARE(rpn[7].text, "/");
    QCOMPARE(rpn[8].text, "-");
}

QTEST_MAIN(TestParser)
#include "test_parser.moc"