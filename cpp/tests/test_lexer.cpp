#include <QtTest/QtTest>
#include "engine/Lexer.h"
#include "engine/Token.h"

#include <vector>

using namespace calculator::engine;

class TestLexer : public QObject {
    Q_OBJECT

private slots:
    // ── Basic number tokens ─────────────────────────────────
    void testInteger();
    void testDecimal();
    void testNegativeNumber();
    void testScientificNotation();
    void testHexNumber();

    // ── Identifier tokens ──────────────────────────────────
    void testSimpleIdentifier();
    void testFunctionName();
    void testPiecewiseIdentifier();

    // ── Operator tokens ────────────────────────────────────
    void testBasicOperators();
    void testTwoCharOperators();

    // ── Parentheses and delimiters ──────────────────────────────
    void testParentheses();
    void testCommaAndSemicolon();

    // ── Keywords ───────────────────────────────────────────
    void testKeywords();

    // ── Mixed expressions ──────────────────────────────────
    void testSimpleExpression();
    void testComplexExpression();

    // ── Whitespace handling ────────────────────────────────
    void testWhitespaceIgnored();

    // ── Error cases ────────────────────────────────────────
    void testInvalidCharacter();
    void testIncompleteDecimal();
    void testIncompleteExponent();
    void testIncompleteHex();

    // ── Edge cases ─────────────────────────────────────────
    void testEmptyInput();
    void testSingleCharTokens();
    void testUnderscoreIdentifier();
};

// ── Number tests ───────────────────────────────────────────────

void TestLexer::testInteger() {
    Lexer lexer("42");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2)); // Number + EndOfInput
    QVERIFY(tokens[0].is(TokenType::Number));
    QCOMPARE(tokens[0].numericValue, 42.0);
    QCOMPARE(tokens[0].text, "42");
    QVERIFY(tokens[1].is(TokenType::EndOfInput));
}

void TestLexer::testDecimal() {
    Lexer lexer("3.14159");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2));
    QVERIFY(tokens[0].is(TokenType::Number));
    QCOMPARE(tokens[0].numericValue, 3.14159);
    QCOMPARE(tokens[0].text, "3.14159");
}

void TestLexer::testNegativeNumber() {
    // Note: unary minus is handled by the parser; the lexer sees '-' as operator
    Lexer lexer("-5");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(3)); // Operator(-) + Number(5) + EndOfInput
    QVERIFY(tokens[0].is(TokenType::Operator));
    QCOMPARE(tokens[0].text, "-");
    QVERIFY(tokens[1].is(TokenType::Number));
    QCOMPARE(tokens[1].numericValue, 5.0);
}

void TestLexer::testScientificNotation() {
    Lexer lexer("1.5e-3");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2));
    QVERIFY(tokens[0].is(TokenType::Number));
    QCOMPARE(tokens[0].numericValue, 0.0015);
    QCOMPARE(tokens[0].text, "1.5e-3");
}

void TestLexer::testHexNumber() {
    Lexer lexer("0xFF");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2));
    QVERIFY(tokens[0].is(TokenType::Number));
    QCOMPARE(tokens[0].numericValue, 255.0);
    QCOMPARE(tokens[0].text, "0xFF");
}

// ── Identifier tests ───────────────────────────────────────────

void TestLexer::testSimpleIdentifier() {
    Lexer lexer("x");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2));
    QVERIFY(tokens[0].is(TokenType::Identifier));
    QCOMPARE(tokens[0].text, "x");
}

void TestLexer::testFunctionName() {
    Lexer lexer("sin");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2));
    QVERIFY(tokens[0].is(TokenType::Identifier));
    QCOMPARE(tokens[0].text, "sin");
}

void TestLexer::testPiecewiseIdentifier() {
    Lexer lexer("piecewise");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2));
    QVERIFY(tokens[0].is(TokenType::Identifier));
    QCOMPARE(tokens[0].text, "piecewise");
}

// ── Operator tests ─────────────────────────────────────────────

void TestLexer::testBasicOperators() {
    Lexer lexer("+-*/^%");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(7)); // 6 operators + EndOfInput
    QCOMPARE(tokens[0].text, "+");
    QCOMPARE(tokens[1].text, "-");
    QCOMPARE(tokens[2].text, "*");
    QCOMPARE(tokens[3].text, "/");
    QCOMPARE(tokens[4].text, "^");
    QCOMPARE(tokens[5].text, "%");
    for (int i = 0; i < 6; ++i) {
        QVERIFY(tokens[i].is(TokenType::Operator));
    }
}

void TestLexer::testTwoCharOperators() {
    Lexer lexer("<= >= == !=");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(5)); // 4 operators + EndOfInput
    QCOMPARE(tokens[0].text, "<=");
    QCOMPARE(tokens[1].text, ">=");
    QCOMPARE(tokens[2].text, "==");
    QCOMPARE(tokens[3].text, "!=");
    for (int i = 0; i < 4; ++i) {
        QVERIFY(tokens[i].is(TokenType::Operator));
    }
}

// ── Parentheses and delimiters ─────────────────────────────────

void TestLexer::testParentheses() {
    Lexer lexer("()");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(3));
    QVERIFY(tokens[0].is(TokenType::LParen));
    QCOMPARE(tokens[0].text, "(");
    QVERIFY(tokens[1].is(TokenType::RParen));
    QCOMPARE(tokens[1].text, ")");
}

void TestLexer::testCommaAndSemicolon() {
    Lexer lexer(",;");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(3));
    QVERIFY(tokens[0].is(TokenType::Comma));
    QCOMPARE(tokens[0].text, ",");
    QVERIFY(tokens[1].is(TokenType::Semicolon));
    QCOMPARE(tokens[1].text, ";");
}

// ── Keywords ────────────────────────────────────────────────────

void TestLexer::testKeywords() {
    Lexer lexer("if then else otherwise");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(5)); // 4 keywords + EndOfInput
    QVERIFY(tokens[0].is(TokenType::Keyword));
    QCOMPARE(tokens[0].text, "if");
    QVERIFY(tokens[1].is(TokenType::Keyword));
    QCOMPARE(tokens[1].text, "then");
    QVERIFY(tokens[2].is(TokenType::Keyword));
    QCOMPARE(tokens[2].text, "else");
    QVERIFY(tokens[3].is(TokenType::Keyword));
    QCOMPARE(tokens[3].text, "otherwise");
}

// ── Mixed expressions ──────────────────────────────────────────

void TestLexer::testSimpleExpression() {
    Lexer lexer("3 + 5");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(4)); // Number + Operator + Number + EndOfInput
    QVERIFY(tokens[0].is(TokenType::Number));
    QCOMPARE(tokens[0].numericValue, 3.0);
    QVERIFY(tokens[1].is(TokenType::Operator));
    QCOMPARE(tokens[1].text, "+");
    QVERIFY(tokens[2].is(TokenType::Number));
    QCOMPARE(tokens[2].numericValue, 5.0);
}

void TestLexer::testComplexExpression() {
    Lexer lexer("sin(x)^2 + piecewise(x^2, x > 0, -x, x <= 0)");
    auto tokens = lexer.tokenize();

    // Verify the token sequence structure
    QVERIFY(tokens.size() > 10);

    // sin ( identifier )
    QVERIFY(tokens[0].is(TokenType::Identifier));
    QCOMPARE(tokens[0].text, "sin");
    QVERIFY(tokens[1].is(TokenType::LParen));
    QVERIFY(tokens[2].is(TokenType::Identifier));
    QCOMPARE(tokens[2].text, "x");
    QVERIFY(tokens[3].is(TokenType::RParen));

    // ^ operator
    QVERIFY(tokens[4].is(TokenType::Operator));
    QCOMPARE(tokens[4].text, "^");

    // Number 2
    QVERIFY(tokens[5].is(TokenType::Number));
    QCOMPARE(tokens[5].numericValue, 2.0);

    // + operator
    QVERIFY(tokens[6].is(TokenType::Operator));
    QCOMPARE(tokens[6].text, "+");

    // piecewise identifier
    QVERIFY(tokens[7].is(TokenType::Identifier));
    QCOMPARE(tokens[7].text, "piecewise");

    // ( ... )
    QVERIFY(tokens[8].is(TokenType::LParen));

    // Last token should be EndOfInput
    QVERIFY(tokens.back().is(TokenType::EndOfInput));
}

// ── Whitespace ─────────────────────────────────────────────────

void TestLexer::testWhitespaceIgnored() {
    Lexer lexer("  42  +  13  ");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(4)); // Number + Operator + Number + EndOfInput
    QVERIFY(tokens[0].is(TokenType::Number));
    QCOMPARE(tokens[0].numericValue, 42.0);
    QVERIFY(tokens[1].is(TokenType::Operator));
    QCOMPARE(tokens[1].text, "+");
    QVERIFY(tokens[2].is(TokenType::Number));
    QCOMPARE(tokens[2].numericValue, 13.0);
}

// ── Error cases ─────────────────────────────────────────────────

void TestLexer::testInvalidCharacter() {
    Lexer lexer("3 @ 5");
    QVERIFY_THROWS_EXCEPTION(LexerError, lexer.tokenize());
}

void TestLexer::testIncompleteDecimal() {
    Lexer lexer("3.");
    QVERIFY_THROWS_EXCEPTION(LexerError, lexer.tokenize());
}

void TestLexer::testIncompleteExponent() {
    Lexer lexer("1e");
    QVERIFY_THROWS_EXCEPTION(LexerError, lexer.tokenize());
}

void TestLexer::testIncompleteHex() {
    Lexer lexer("0x");
    QVERIFY_THROWS_EXCEPTION(LexerError, lexer.tokenize());
}

// ── Edge cases ─────────────────────────────────────────────────

void TestLexer::testEmptyInput() {
    Lexer lexer("");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(1));
    QVERIFY(tokens[0].is(TokenType::EndOfInput));
}

void TestLexer::testSingleCharTokens() {
    Lexer lexer("x");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2));
    QVERIFY(tokens[0].is(TokenType::Identifier));
    QCOMPARE(tokens[0].text, "x");
}

void TestLexer::testUnderscoreIdentifier() {
    Lexer lexer("_myVar");
    auto tokens = lexer.tokenize();

    QCOMPARE(tokens.size(), size_t(2));
    QVERIFY(tokens[0].is(TokenType::Identifier));
    QCOMPARE(tokens[0].text, "_myVar");
}

QTEST_MAIN(TestLexer)
#include "test_lexer.moc"