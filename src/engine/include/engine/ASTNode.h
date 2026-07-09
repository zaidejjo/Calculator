#ifndef CALCULATOR_ASTNODE_H
#define CALCULATOR_ASTNODE_H

#include "engine/Token.h"

#include <complex>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

namespace calculator::engine {

using Complex = std::complex<double>;

/// Evaluation context: maps variable names to their values.
struct Context {
    std::unordered_map<std::string, double> variables;
    bool isDegreeMode = false;
};

// ── Forward declarations ───────────────────────────────────────
class ASTNode;
class NumberNode;
class VariableNode;
class UnaryOpNode;
class BinaryOpNode;
class FunctionNode;
class PiecewiseNode;

// ── Base class ──────────────────────────────────────────────────

/// Abstract base class for all AST nodes.
class ASTNode {
public:
    virtual ~ASTNode() = default;
    virtual Complex evaluate(const Context& ctx) const = 0;
};

// ── Derived node types ──────────────────────────────────────────

/// A literal number node.
class NumberNode : public ASTNode {
public:
    explicit NumberNode(Complex value);
    Complex evaluate(const Context& ctx) const override;
    Complex value() const { return m_value; }
private:
    Complex m_value;
};

/// A variable reference node (e.g., "x", "y").
class VariableNode : public ASTNode {
public:
    explicit VariableNode(std::string name);
    Complex evaluate(const Context& ctx) const override;
    const std::string& name() const { return m_name; }
private:
    std::string m_name;
};

/// Unary operator node (negate, logical not).
class UnaryOpNode : public ASTNode {
public:
    enum class Op { Negate, Not };

    UnaryOpNode(Op op, std::unique_ptr<ASTNode> operand);
    Complex evaluate(const Context& ctx) const override;
    Op op() const { return m_op; }
    const ASTNode& operand() const { return *m_operand; }

private:
    Op m_op;
    std::unique_ptr<ASTNode> m_operand;
};

/// Binary operator node (arithmetic and comparison).
class BinaryOpNode : public ASTNode {
public:
    enum class Op {
        Add, Sub, Mul, Div, Pow, Mod,
        LT, GT, LE, GE, EQ, NE
    };

    BinaryOpNode(Op op, std::unique_ptr<ASTNode> left, std::unique_ptr<ASTNode> right);
    Complex evaluate(const Context& ctx) const override;
    Op op() const { return m_op; }
    const ASTNode& left() const { return *m_left; }
    const ASTNode& right() const { return *m_right; }

private:
    Op m_op;
    std::unique_ptr<ASTNode> m_left;
    std::unique_ptr<ASTNode> m_right;
};

/// Function call node (e.g., sin, cos, log, sqrt).
class FunctionNode : public ASTNode {
public:
    FunctionNode(std::string name, std::vector<std::unique_ptr<ASTNode>> args);
    Complex evaluate(const Context& ctx) const override;
    const std::string& name() const { return m_name; }
    const std::vector<std::unique_ptr<ASTNode>>& args() const { return m_args; }

private:
    std::string m_name;
    std::vector<std::unique_ptr<ASTNode>> m_args;
};

/// Piecewise function node.
class PiecewiseNode : public ASTNode {
public:
    struct Branch {
        std::unique_ptr<ASTNode> value;
        std::unique_ptr<ASTNode> condition; // nullptr = else/default branch
    };

    explicit PiecewiseNode(std::vector<Branch> branches);
    Complex evaluate(const Context& ctx) const override;
    const std::vector<Branch>& branches() const { return m_branches; }

private:
    std::vector<Branch> m_branches;
};

// ── AST Builder ──────────────────────────────────────────────────

/// Builds an AST from an RPN token sequence (output of Parser::parseToRPN()).
class ASTBuilder {
public:
    /// Build the AST. Returns the root node.
    /// Throws ParseError on invalid RPN sequences.
    static std::unique_ptr<ASTNode> buildFromRPN(const std::vector<Token>& rpn);

private:
    struct StackFrame {
        std::unique_ptr<ASTNode> node;
        int argCount; // For function nodes: number of args expected
    };

    static BinaryOpNode::Op tokenToBinaryOp(const std::string& text);
    static std::unique_ptr<ASTNode> buildFunctionNode(
        const std::string& name, std::vector<std::unique_ptr<ASTNode>> args);
};

} // namespace calculator::engine

#endif // CALCULATOR_ASTNODE_H