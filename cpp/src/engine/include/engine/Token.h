#ifndef CALCULATOR_TOKEN_H
#define CALCULATOR_TOKEN_H

#include <string>
#include <string_view>
#include <ostream>

namespace calculator::engine {

enum class TokenType {
    Number,        // 3.14, 42, 1e-5, 0xFF
    Identifier,    // x, y, sin, piecewise, sqrt
    Operator,      // +, -, *, /, ^, %, <, >, <=, >=, ==, !=
    LParen,        // (
    RParen,        // )
    Comma,         // ,
    Semicolon,     // ;
    Keyword,       // if, then, else, otherwise
    EndOfInput
};

/// Convert a TokenType to its human-readable string representation.
constexpr const char* tokenTypeToString(TokenType type) noexcept {
    switch (type) {
        case TokenType::Number:      return "Number";
        case TokenType::Identifier:  return "Identifier";
        case TokenType::Operator:    return "Operator";
        case TokenType::LParen:      return "LParen";
        case TokenType::RParen:      return "RParen";
        case TokenType::Comma:       return "Comma";
        case TokenType::Semicolon:   return "Semicolon";
        case TokenType::Keyword:     return "Keyword";
        case TokenType::EndOfInput:  return "EndOfInput";
    }
    return "Unknown";
}

/// A single token produced by the Lexer.
struct Token {
    TokenType     type         = TokenType::EndOfInput;
    std::string   text;                 // The original text of the token
    double        numericValue = 0.0;   // Populated only for Number tokens
    size_t        position     = 0;     // Character offset in the source string

    Token() = default;

    Token(TokenType type, std::string_view text, size_t position = 0)
        : type(type)
        , text(text)
        , position(position)
    {}

    Token(double numericValue, std::string_view text, size_t position = 0)
        : type(TokenType::Number)
        , text(text)
        , numericValue(numericValue)
        , position(position)
    {}

    /// Returns true if this token is of the given type.
    bool is(TokenType t) const noexcept { return type == t; }

    /// Returns true if this token is one of the given types.
    template <typename... Ts>
    bool isAny(TokenType t, Ts... rest) const noexcept {
        return is(t) || (is(rest) || ...);
    }

    /// Equality comparison (for tests).
    bool operator==(const Token& other) const {
        return type == other.type
            && text == other.text
            && numericValue == other.numericValue;
    }

    bool operator!=(const Token& other) const { return !(*this == other); }
};

/// Stream operator for debugging.
inline std::ostream& operator<<(std::ostream& os, const Token& tok) {
    os << "Token{type=" << tokenTypeToString(tok.type)
       << ", text=\"" << tok.text
       << "\", value=" << tok.numericValue
       << ", pos=" << tok.position << "}";
    return os;
}

} // namespace calculator::engine

#endif // CALCULATOR_TOKEN_H