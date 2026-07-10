#include "engine/ASTNode.h"
#include "engine/Token.h"
#include "engine/Parser.h"

#include <cmath>
#include <stack>
#include <stdexcept>
#include <unordered_map>
#include <unordered_set>

namespace calculator::engine {

// ═══════════════════════════════════════════════════════════════
//  NumberNode
// ═══════════════════════════════════════════════════════════════

NumberNode::NumberNode(Complex value)
    : m_value(value)
{}

Complex NumberNode::evaluate(const Context& /*ctx*/) const {
    return m_value;
}

// ═══════════════════════════════════════════════════════════════
//  VariableNode
// ═══════════════════════════════════════════════════════════════

VariableNode::VariableNode(std::string name)
    : m_name(std::move(name))
{}

Complex VariableNode::evaluate(const Context& ctx) const {
    auto it = ctx.variables.find(m_name);
    if (it != ctx.variables.end()) {
        return Complex(it->second, 0.0);
    }
    // Unknown variable: return NaN
    return Complex(NAN, NAN);
}

// ═══════════════════════════════════════════════════════════════
//  UnaryOpNode
// ═══════════════════════════════════════════════════════════════

UnaryOpNode::UnaryOpNode(Op op, std::unique_ptr<ASTNode> operand)
    : m_op(op)
    , m_operand(std::move(operand))
{}

Complex UnaryOpNode::evaluate(const Context& ctx) const {
    Complex val = m_operand->evaluate(ctx);
    switch (m_op) {
        case Op::Negate:
            return -val;
        case Op::Not:
            // Logical not: 0.0 → 1.0, anything else → 0.0
            return Complex(std::norm(val) == 0.0 ? 1.0 : 0.0, 0.0);
    }
    return Complex(NAN, NAN);
}

// ═══════════════════════════════════════════════════════════════
//  BinaryOpNode
// ═══════════════════════════════════════════════════════════════

BinaryOpNode::BinaryOpNode(Op op, std::unique_ptr<ASTNode> left,
                           std::unique_ptr<ASTNode> right)
    : m_op(op)
    , m_left(std::move(left))
    , m_right(std::move(right))
{}

Complex BinaryOpNode::evaluate(const Context& ctx) const {
    Complex l = m_left->evaluate(ctx);
    Complex r = m_right->evaluate(ctx);

    switch (m_op) {
        case Op::Add: return l + r;
        case Op::Sub: return l - r;
        case Op::Mul: return l * r;
        case Op::Div:
            if (std::norm(r) == 0.0) {
                return Complex(INFINITY, INFINITY);
            }
            return l / r;
        case Op::Pow: return std::pow(l, r);
        case Op::Mod:
            if (std::norm(r) == 0.0) {
                return Complex(NAN, NAN);
            }
            return Complex(std::fmod(l.real(), r.real()), 0.0);
        case Op::LT:
            return Complex(l.real() < r.real() ? 1.0 : 0.0, 0.0);
        case Op::GT:
            return Complex(l.real() > r.real() ? 1.0 : 0.0, 0.0);
        case Op::LE:
            return Complex(l.real() <= r.real() ? 1.0 : 0.0, 0.0);
        case Op::GE:
            return Complex(l.real() >= r.real() ? 1.0 : 0.0, 0.0);
        case Op::EQ:
            return Complex(l.real() == r.real() ? 1.0 : 0.0, 0.0);
        case Op::NE:
            return Complex(l.real() != r.real() ? 1.0 : 0.0, 0.0);
    }
    return Complex(NAN, NAN);
}

// ═══════════════════════════════════════════════════════════════
//  FunctionNode
// ═══════════════════════════════════════════════════════════════

FunctionNode::FunctionNode(std::string name,
                           std::vector<std::unique_ptr<ASTNode>> args)
    : m_name(std::move(name))
    , m_args(std::move(args))
{}

Complex FunctionNode::evaluate(const Context& ctx) const {
    // Evaluate all arguments
    std::vector<Complex> argVals;
    argVals.reserve(m_args.size());
    for (const auto& arg : m_args) {
        argVals.push_back(arg->evaluate(ctx));
    }

    const std::string& name = m_name;

    // Unary functions
    if (m_args.size() == 1) {
        double x = argVals[0].real();
        double angle = ctx.isDegreeMode ? x * M_PI / 180.0 : x;

        if (name == "sin")    return Complex(std::sin(angle), 0.0);
        if (name == "cos")    return Complex(std::cos(angle), 0.0);
        if (name == "tan")    return Complex(std::tan(angle), 0.0);
        if (name == "asin")   return Complex(std::asin(x), 0.0);
        if (name == "acos")   return Complex(std::acos(x), 0.0);
        if (name == "atan")   return Complex(std::atan(x), 0.0);
        if (name == "sinh")   return Complex(std::sinh(x), 0.0);
        if (name == "cosh")   return Complex(std::cosh(x), 0.0);
        if (name == "tanh")   return Complex(std::tanh(x), 0.0);
        if (name == "sqrt")   return std::sqrt(argVals[0]);
        if (name == "log")    return Complex(std::log10(x), 0.0);
        if (name == "ln")     return Complex(std::log(x), 0.0);
        if (name == "abs")    return Complex(std::abs(x), 0.0);
        if (name == "floor")  return Complex(std::floor(x), 0.0);
        if (name == "ceil")   return Complex(std::ceil(x), 0.0);
        if (name == "round")  return Complex(std::round(x), 0.0);
        if (name == "sign")   return Complex(x > 0 ? 1.0 : (x < 0 ? -1.0 : 0.0), 0.0);
        if (name == "exp")    return std::exp(argVals[0]);
    }

    // Binary functions
    if (m_args.size() == 2) {
        double a = argVals[0].real();
        double b = argVals[1].real();
        if (name == "min")    return Complex(std::min(a, b), 0.0);
        if (name == "max")    return Complex(std::max(a, b), 0.0);
        if (name == "atan2")  return Complex(std::atan2(a, b), 0.0);
    }

    // Unknown function
    return Complex(NAN, NAN);
}

// ═══════════════════════════════════════════════════════════════
//  PiecewiseNode
// ═══════════════════════════════════════════════════════════════

PiecewiseNode::PiecewiseNode(std::vector<Branch> branches)
    : m_branches(std::move(branches))
{}

Complex PiecewiseNode::evaluate(const Context& ctx) const {
    for (const auto& branch : m_branches) {
        if (!branch.condition) {
            // Default/else branch
            return branch.value->evaluate(ctx);
        }
        Complex condVal = branch.condition->evaluate(ctx);
        if (std::norm(condVal) > 0.0) {
            return branch.value->evaluate(ctx);
        }
    }
    // No branch matched
    return Complex(NAN, NAN);
}

// ═══════════════════════════════════════════════════════════════
//  ASTBuilder — RPN → AST tree
// ═══════════════════════════════════════════════════════════════

BinaryOpNode::Op ASTBuilder::tokenToBinaryOp(const std::string& text) {
    static const std::unordered_map<std::string, BinaryOpNode::Op> map = {
        {"+",  BinaryOpNode::Op::Add},
        {"-",  BinaryOpNode::Op::Sub},
        {"*",  BinaryOpNode::Op::Mul},
        {"/",  BinaryOpNode::Op::Div},
        {"^",  BinaryOpNode::Op::Pow},
        {"%",  BinaryOpNode::Op::Mod},
        {"<",  BinaryOpNode::Op::LT},
        {">",  BinaryOpNode::Op::GT},
        {"<=", BinaryOpNode::Op::LE},
        {">=", BinaryOpNode::Op::GE},
        {"==", BinaryOpNode::Op::EQ},
        {"!=", BinaryOpNode::Op::NE},
    };
    auto it = map.find(text);
    if (it != map.end()) return it->second;
    throw ParseError("Unknown operator: " + text);
}

std::unique_ptr<ASTNode> ASTBuilder::buildFunctionNode(
    const std::string& name, std::vector<std::unique_ptr<ASTNode>> args)
{
    // Check for piecewise
    if (name == "piecewise") {
        // piecewise args come in pairs: value, condition, value, condition, ...
        // If odd count, last is default (no condition)
        std::vector<PiecewiseNode::Branch> branches;
        size_t i = 0;
        while (i + 1 < args.size()) {
            PiecewiseNode::Branch branch;
            branch.value = std::move(args[i]);
            branch.condition = std::move(args[i + 1]);
            branches.push_back(std::move(branch));
            i += 2;
        }
        if (i < args.size()) {
            // Last arg is default branch
            PiecewiseNode::Branch branch;
            branch.value = std::move(args[i]);
            branch.condition = nullptr;
            branches.push_back(std::move(branch));
        }
        return std::make_unique<PiecewiseNode>(std::move(branches));
    }

    return std::make_unique<FunctionNode>(name, std::move(args));
}

std::unique_ptr<ASTNode> ASTBuilder::buildFromRPN(const std::vector<Token>& rpn) {
    // Stack of AST nodes being built
    std::vector<std::unique_ptr<ASTNode>> nodeStack;

    for (const auto& tok : rpn) {
        if (tok.is(TokenType::Number)) {
            nodeStack.push_back(
                std::make_unique<NumberNode>(Complex(tok.numericValue, 0.0)));
        }
        else if (tok.is(TokenType::Identifier)) {
            // Could be a variable reference or a function name (from RPN)
            // Check if it's a known function name
            static const std::unordered_set<std::string> knownFunctions = {
                "sin", "cos", "tan", "asin", "acos", "atan",
                "sinh", "cosh", "tanh",
                "sqrt", "log", "ln", "abs", "exp",
                "floor", "ceil", "round", "sign",
                "min", "max", "atan2",
                "piecewise"
            };

            if (knownFunctions.count(tok.text) > 0) {
                // Function call: pop arguments from stack
                // For piecewise, we need to know arg count — handled in buildFunctionNode
                // For now, all standard functions take 1 arg, min/max/atan2 take 2
                int argCount = 1;
                if (tok.text == "min" || tok.text == "max" || tok.text == "atan2") {
                    argCount = 2;
                }

                if (nodeStack.size() < static_cast<size_t>(argCount)) {
                    throw ParseError("Not enough arguments for function '" + tok.text + "'",
                                    tok.position);
                }

                std::vector<std::unique_ptr<ASTNode>> args;
                for (int i = 0; i < argCount; ++i) {
                    args.insert(args.begin(), std::move(nodeStack.back()));
                    nodeStack.pop_back();
                }

                nodeStack.push_back(buildFunctionNode(tok.text, std::move(args)));
            } else {
                // Variable reference
                nodeStack.push_back(
                    std::make_unique<VariableNode>(tok.text));
            }
        }
        else if (tok.is(TokenType::Operator)) {
            // Binary operator — pop two operands
            if (nodeStack.size() < 2) {
                throw ParseError("Not enough operands for operator '" + tok.text + "'",
                                tok.position);
            }
            auto right = std::move(nodeStack.back());
            nodeStack.pop_back();
            auto left = std::move(nodeStack.back());
            nodeStack.pop_back();

            BinaryOpNode::Op op = tokenToBinaryOp(tok.text);
            nodeStack.push_back(
                std::make_unique<BinaryOpNode>(op, std::move(left), std::move(right)));
        }
        else if (tok.is(TokenType::Keyword)) {
            // Keywords (if, then, else, otherwise) — for now push as variables
            // Full ternary handling will be in a later phase
            nodeStack.push_back(
                std::make_unique<VariableNode>(tok.text));
        }
        else {
            // Skip LParen, RParen, Comma, Semicolon, EndOfInput in RPN
            // (they should not appear in a valid RPN stream)
        }
    }

    if (nodeStack.empty()) {
        throw ParseError("Empty expression");
    }

    if (nodeStack.size() > 1) {
        throw ParseError("Invalid expression: too many operands");
    }

    return std::move(nodeStack.back());
}

} // namespace calculator::engine