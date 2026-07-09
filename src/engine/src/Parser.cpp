#include "engine/Parser.h"

#include <unordered_map>
#include <sstream>

namespace calculator::engine {

// ── Operator lookup table ───────────────────────────────────────

static const std::unordered_map<std::string, OpInfo> s_opTable = {
    {"^",  {4, Assoc::Right}},
    {"*",  {3, Assoc::Left}},
    {"/",  {3, Assoc::Left}},
    {"%",  {3, Assoc::Left}},
    {"+",  {2, Assoc::Left}},
    {"-",  {2, Assoc::Left}},
    {"<",  {1, Assoc::Left}},
    {">",  {1, Assoc::Left}},
    {"<=", {1, Assoc::Left}},
    {">=", {1, Assoc::Left}},
    {"==", {1, Assoc::Left}},
    {"!=", {1, Assoc::Left}},
};

OpInfo Parser::getOperatorInfo(const std::string& op) noexcept {
    auto it = s_opTable.find(op);
    if (it != s_opTable.end()) {
        return it->second;
    }
    return {0, Assoc::Left}; // fallback for unknown operators
}

bool Parser::isComparison(const std::string& op) noexcept {
    return op == "<" || op == ">" || op == "<=" || op == ">="
        || op == "==" || op == "!=";
}

// ── Construction ──────────────────────────────────────────────

Parser::Parser(std::vector<Token> tokens)
    : m_tokens(std::move(tokens))
{}

// ── Token stream helpers ──────────────────────────────────────

const Token& Parser::peek() const {
    return m_pos < m_tokens.size() ? m_tokens[m_pos] : m_tokens.back();
}

const Token& Parser::advance() {
    if (m_pos < m_tokens.size()) {
        ++m_pos;
    }
    return m_pos > 0 ? m_tokens[m_pos - 1] : m_tokens[0];
}

bool Parser::eof() const {
    return m_pos >= m_tokens.size() || m_tokens[m_pos].is(TokenType::EndOfInput);
}

void Parser::expect(TokenType type) {
    if (eof() || !peek().is(type)) {
        std::string msg = "Expected ";
        msg += tokenTypeToString(type);
        msg += " but got ";
        msg += tokenTypeToString(peek().type);
        throw ParseError(msg, peek().position);
    }
    advance();
}

// ── Unary minus detection ─────────────────────────────────────

bool Parser::isUnaryContext(const Token& prev) {
    // Unary minus occurs when the previous token is:
    // - Nothing (start of expression)
    // - An operator (including another unary minus)
    // - LParen
    // - Comma or Semicolon
    // - A comparison operator
    if (prev.is(TokenType::EndOfInput)) return true;
    if (prev.is(TokenType::Operator)) {
        // '-' after another operator is unary (e.g., "5 * -3")
        // But '-' after a number/variable is binary (e.g., "5 - 3")
        return true;
    }
    if (prev.isAny(TokenType::LParen, TokenType::Comma, TokenType::Semicolon)) {
        return true;
    }
    return false;
}

// ── Shunting-Yard core ─────────────────────────────────────────

void Parser::handleOperator(const Token& op, std::vector<Token>& output,
                            std::vector<Token>& opStack) {
    OpInfo opInfo = getOperatorInfo(op.text);

    while (!opStack.empty()) {
        const Token& top = opStack.back();

        // Stop if we hit LParen
        if (top.is(TokenType::LParen)) break;

        // If top is a function identifier, stop (function binds tighter)
        if (top.is(TokenType::Identifier)) break;

        // Top must be an operator for the precedence check
        if (!top.is(TokenType::Operator)) break;

        OpInfo topInfo = getOperatorInfo(top.text);

        // Pop if:
        //   - top has higher precedence, OR
        //   - top has equal precedence and op is left-associative
        bool shouldPop = topInfo.precedence > opInfo.precedence
            || (topInfo.precedence == opInfo.precedence
                && opInfo.assoc == Assoc::Left);

        if (!shouldPop) break;

        output.push_back(top);
        opStack.pop_back();
    }

    opStack.push_back(op);
}

void Parser::handleRParen(std::vector<Token>& output,
                          std::vector<Token>& opStack) {
    // Pop operators until matching LParen
    while (!opStack.empty() && !opStack.back().is(TokenType::LParen)) {
        output.push_back(opStack.back());
        opStack.pop_back();
    }

    if (opStack.empty()) {
        throw ParseError("Mismatched parentheses: no matching '('", peek().position);
    }

    // Pop the LParen
    opStack.pop_back();

    // If the top of the stack is a function identifier, pop it to output
    if (!opStack.empty() && opStack.back().is(TokenType::Identifier)) {
        output.push_back(opStack.back());
        opStack.pop_back();
    }
}

void Parser::handleComma(std::vector<Token>& output,
                         std::vector<Token>& opStack) {
    // Pop operators until LParen (argument separator)
    while (!opStack.empty() && !opStack.back().is(TokenType::LParen)) {
        output.push_back(opStack.back());
        opStack.pop_back();
    }

    if (opStack.empty()) {
        throw ParseError("Misplaced comma outside function call", peek().position);
    }
}

// ── Main parsing entry point ───────────────────────────────────

std::vector<Token> Parser::parseToRPN() {
    std::vector<Token> output;   // RPN result queue
    std::vector<Token> opStack;  // Operator stack
    Token prev;                   // Previous token for unary detection
    m_pos = 0;

    while (!eof()) {
        const Token& tok = peek();

        if (tok.is(TokenType::Number)) {
            // Numbers go directly to output
            output.push_back(advance());
            prev = tok;
        }
        else if (tok.is(TokenType::Identifier)) {
            // Could be a variable or a function name.
            // Peek ahead: if next token is LParen, it's a function call.
            // We push the identifier onto the operator stack as a function marker.
            Token ident = advance();
            if (!eof() && peek().is(TokenType::LParen)) {
                // Function call: push identifier onto opStack as marker
                opStack.push_back(ident);
                // Push LParen onto opStack (it will be popped by RParen handler)
                Token lparen = advance();
                opStack.push_back(lparen);
                prev = lparen;  // LParen so unary minus detection works
            } else {
                // Variable: output directly
                output.push_back(ident);
                prev = ident;
            }
        }
        else if (tok.is(TokenType::Keyword)) {
            // Keywords (if, then, else, otherwise) go to output for now
            // The AST builder will handle the ternary structure
            output.push_back(advance());
            prev = tok;
        }
        else if (tok.is(TokenType::Operator)) {
            advance();

            // Detect unary minus
            if (tok.text == "-" && isUnaryContext(prev)) {
                // Represent unary minus as: 0 <operand> -
                // Push a 0 to output and '-' directly to opStack.
                // Unary minus binds tighter than any binary operator,
                // so we push without popping the stack.
                Token zeroToken(0.0, "0", tok.position);
                output.push_back(zeroToken);
                opStack.push_back(tok);
            } else {
                handleOperator(tok, output, opStack);
            }
            prev = tok;
        }
        else if (tok.is(TokenType::LParen)) {
            advance();
            opStack.push_back(tok);
            prev = tok;
        }
        else if (tok.is(TokenType::RParen)) {
            advance();
            handleRParen(output, opStack);
            prev = tok;
        }
        else if (tok.is(TokenType::Comma)) {
            advance();
            handleComma(output, opStack);
            prev = tok;
        }
        else if (tok.is(TokenType::Semicolon)) {
            // Semicolons in piecewise: treat as argument separator
            advance();
            handleComma(output, opStack);
            prev = tok;
        }
        else if (tok.is(TokenType::EndOfInput)) {
            break;
        }
        else {
            std::string msg = "Unexpected token: ";
            msg += tokenTypeToString(tok.type);
            msg += " ('" + tok.text + "')";
            throw ParseError(msg, tok.position);
        }
    }

    // Pop remaining operators from the stack to output
    while (!opStack.empty()) {
        const Token& tok = opStack.back();
        if (tok.is(TokenType::LParen)) {
            throw ParseError("Mismatched parentheses: unclosed '('", tok.position);
        }
        output.push_back(tok);
        opStack.pop_back();
    }

    return output;
}

} // namespace calculator::engine