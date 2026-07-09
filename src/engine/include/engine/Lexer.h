#ifndef CALCULATOR_LEXER_H
#define CALCULATOR_LEXER_H

#include "engine/Token.h"

#include <string>
#include <string_view>
#include <vector>
#include <stdexcept>
#include <optional>

namespace calculator::engine {

/// Exception thrown on lexer errors (e.g., invalid characters, malformed numbers).
class LexerError : public std::runtime_error {
public:
    explicit LexerError(const std::string& message, size_t position = 0)
        : std::runtime_error(message)
        , m_position(position)
    {}

    size_t position() const noexcept { return m_position; }

private:
    size_t m_position;
};

/// Converts a source string into a sequence of Tokens.
///
/// The Lexer performs a single left-to-right scan of the input,
/// recognizing numbers (integer, decimal, scientific notation, hex),
/// identifiers (including built-in function names), operators,
/// parentheses, commas, semicolons, and keywords.
///
/// All tokens are heap-allocated into a vector for later consumption
/// by the Parser (Shunting-Yard converter).
class Lexer {
public:
    explicit Lexer(std::string_view source);

    /// Tokenize the entire source string.
    /// Throws LexerError on invalid input.
    std::vector<Token> tokenize();

    /// Tokenize and return tokens (convenience wrapper).
    std::vector<Token> operator()() { return tokenize(); }

private:
    std::string m_source;
    mutable size_t m_pos = 0;

    // ── Character helpers ─────────────────────────────────
    char peek() const noexcept;
    char advance() noexcept;
    bool eof() const noexcept;
    void skipWhitespace() noexcept;

    // ── Token recognizers ─────────────────────────────────
    Token readNumber();
    Token readIdentifierOrKeyword();
    Token readOperator();

    // ── Lookup helpers ──────────────────────────────────────
    static bool isDigit(char c) noexcept;
    static bool isHexDigit(char c) noexcept;
    static bool isIdentStart(char c) noexcept;
    static bool isIdentCont(char c) noexcept;
    static bool isOperatorChar(char c) noexcept;
    static std::optional<TokenType> keywordType(std::string_view word) noexcept;
};

} // namespace calculator::engine

#endif // CALCULATOR_LEXER_H