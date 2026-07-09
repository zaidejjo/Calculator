#ifndef CALCULATOR_PARSER_H
#define CALCULATOR_PARSER_H

#include "engine/Token.h"

#include <string>
#include <vector>
#include <stdexcept>
#include <functional>

namespace calculator::engine {

/// Exception thrown on parser errors (e.g., mismatched parentheses, misplaced operators).
class ParseError : public std::runtime_error {
public:
    explicit ParseError(const std::string& message, size_t position = 0)
        : std::runtime_error(message)
        , m_position(position)
    {}

    size_t position() const noexcept { return m_position; }

private:
    size_t m_position;
};

/// Operator associativity.
enum class Assoc { Left, Right };

/// Operator precedence and associativity information.
struct OpInfo {
    int precedence;
    Assoc assoc;
};

/// Converts an infix token stream (from Lexer) into Reverse Polish Notation (RPN).
///
/// Uses Dijkstra's Shunting-Yard algorithm with support for:
///   - Standard binary operators with precedence and associativity
///   - Unary minus (detected contextually)
///   - Function calls (identifier followed by LParen)
///   - Comma-separated function arguments
///   - Keywords (if/then/else/otherwise)
///
/// The output is a vector of tokens in RPN order, where:
///   - Numbers and variables are output immediately
///   - Operators are deferred to the operator stack
///   - Function calls are represented as: arg1 arg2 ... argN function_marker
///   - Unary minus is represented as a Number(0) followed by Operator("-")
class Parser {
public:
    explicit Parser(std::vector<Token> tokens);

    /// Convert the infix token stream to RPN.
    /// Throws ParseError on invalid syntax.
    std::vector<Token> parseToRPN();

    /// Convenience wrapper.
    std::vector<Token> operator()() { return parseToRPN(); }

    /// Look up operator precedence and associativity.
    static OpInfo getOperatorInfo(const std::string& op) noexcept;

    /// Returns true if the operator is a comparison operator.
    static bool isComparison(const std::string& op) noexcept;

private:
    std::vector<Token> m_tokens;
    size_t m_pos = 0;

    // ── Token stream helpers ──────────────────────────────
    const Token& peek() const;
    const Token& advance();
    bool eof() const;
    void expect(TokenType type);

    // ── Shunting-Yard core ─────────────────────────────────
    void handleOperator(const Token& op, std::vector<Token>& output,
                        std::vector<Token>& opStack);
    void handleRParen(std::vector<Token>& output,
                      std::vector<Token>& opStack);
    void handleComma(std::vector<Token>& output,
                     std::vector<Token>& opStack);

    // ── Unary minus detection ────────────────────────────────
    static bool isUnaryContext(const Token& prev);
};

} // namespace calculator::engine

#endif // CALCULATOR_PARSER_H