#include "engine/Lexer.h"

#include <cctype>
#include <cmath>
#include <sstream>
#include <unordered_set>

namespace calculator::engine {

// ── Construction ──────────────────────────────────────────────

Lexer::Lexer(std::string_view source)
    : m_source(source)
{}

// ── Character helpers ──────────────────────────────────────────

char Lexer::peek() const noexcept {
    return m_pos < m_source.size() ? m_source[m_pos] : '\0';
}

char Lexer::advance() noexcept {
    m_pos++;
    return m_pos > 0 ? m_source[m_pos - 1] : '\0';
}

bool Lexer::eof() const noexcept {
    return m_pos >= m_source.size();
}

void Lexer::skipWhitespace() noexcept {
    while (!eof() && std::isspace(static_cast<unsigned char>(peek()))) {
        advance();
    }
}

// ── Static helpers ─────────────────────────────────────────────

bool Lexer::isDigit(char c) noexcept {
    return c >= '0' && c <= '9';
}

bool Lexer::isHexDigit(char c) noexcept {
    return isDigit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F');
}

bool Lexer::isIdentStart(char c) noexcept {
    return std::isalpha(static_cast<unsigned char>(c)) || c == '_';
}

bool Lexer::isIdentCont(char c) noexcept {
    return isIdentStart(c) || isDigit(c);
}

bool Lexer::isOperatorChar(char c) noexcept {
    static const std::unordered_set<char> ops = {
        '+', '-', '*', '/', '^', '%', '<', '>', '=', '!'
    };
    return ops.count(c) > 0;
}

std::optional<TokenType> Lexer::keywordType(std::string_view word) noexcept {
    static const std::unordered_set<std::string_view> keywords = {
        "if", "then", "else", "otherwise"
    };
    if (keywords.count(word) > 0) {
        return TokenType::Keyword;
    }
    return std::nullopt;
}

// ── Token recognizers ──────────────────────────────────────────

Token Lexer::readNumber() {
    size_t start = m_pos;
    std::string numStr;
    double numericValue = 0.0;

    // Check for hex prefix: 0x or 0X
    if (peek() == '0' && (m_pos + 1 < m_source.size()) &&
        (m_source[m_pos + 1] == 'x' || m_source[m_pos + 1] == 'X')) {
        // Hex integer
        numStr += advance(); // '0'
        numStr += advance(); // 'x' or 'X'
        while (isHexDigit(peek())) {
            numStr += advance();
        }
        if (numStr.size() == 2) {
            throw LexerError("Incomplete hex number", start);
        }
        // Parse hex using string stream
        std::stringstream ss;
        ss << std::hex << numStr;
        unsigned long long val;
        ss >> val;
        numericValue = static_cast<double>(val);
    } else {
        // Decimal integer or float
        while (isDigit(peek())) {
            numStr += advance();
        }

        // Fractional part
        if (peek() == '.') {
            numStr += advance();
            if (!isDigit(peek())) {
                throw LexerError("Expected digit after decimal point", start);
            }
            while (isDigit(peek())) {
                numStr += advance();
            }
        }

        // Scientific notation
        if (peek() == 'e' || peek() == 'E') {
            numStr += advance();
            if (peek() == '+' || peek() == '-') {
                numStr += advance();
            }
            if (!isDigit(peek())) {
                throw LexerError("Expected digit in scientific notation exponent", start);
            }
            while (isDigit(peek())) {
                numStr += advance();
            }
        }

        numericValue = std::stod(numStr);
    }

    return Token(numericValue, numStr, start);
}

Token Lexer::readIdentifierOrKeyword() {
    size_t start = m_pos;
    std::string ident;
    while (isIdentCont(peek())) {
        ident += advance();
    }

    // Check if it's a keyword
    auto kw = keywordType(ident);
    if (kw.has_value()) {
        return Token(kw.value(), ident, start);
    }

    return Token(TokenType::Identifier, ident, start);
}

Token Lexer::readOperator() {
    size_t start = m_pos;
    std::string opStr;
    opStr += advance();

    // Check for two-character operators: <=, >=, ==, !=
    if (!eof()) {
        char next = peek();
        if ((opStr[0] == '<' && next == '=') ||
            (opStr[0] == '>' && next == '=') ||
            (opStr[0] == '=' && next == '=') ||
            (opStr[0] == '!' && next == '=')) {
            opStr += advance();
        }
    }

    return Token(TokenType::Operator, opStr, start);
}

// ── Main tokenizer ─────────────────────────────────────────────

std::vector<Token> Lexer::tokenize() {
    std::vector<Token> tokens;
    m_pos = 0;

    while (!eof()) {
        skipWhitespace();
        if (eof()) break;

        char c = peek();
        size_t pos = m_pos;

        if (isDigit(c)) {
            tokens.push_back(readNumber());
        } else if (isIdentStart(c)) {
            tokens.push_back(readIdentifierOrKeyword());
        } else if (isOperatorChar(c)) {
            tokens.push_back(readOperator());
        } else {
            switch (c) {
                case '(':
                    advance();
                    tokens.emplace_back(TokenType::LParen, "(", pos);
                    break;
                case ')':
                    advance();
                    tokens.emplace_back(TokenType::RParen, ")", pos);
                    break;
                case ',':
                    advance();
                    tokens.emplace_back(TokenType::Comma, ",", pos);
                    break;
                case ';':
                    advance();
                    tokens.emplace_back(TokenType::Semicolon, ";", pos);
                    break;
                default:
                {
                    std::string msg = "Unexpected character: '";
                    msg += c;
                    msg += "'";
                    throw LexerError(msg, pos);
                }
            }
        }
    }

    tokens.emplace_back(TokenType::EndOfInput, "", m_pos);
    return tokens;
}

} // namespace calculator::engine