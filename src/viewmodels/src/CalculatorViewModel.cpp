#include "viewmodels/CalculatorViewModel.h"
#include <QAbstractListModel>
#include <QAbstractItemModel>
#include "viewmodels/HistoryViewModel.h"

#include "engine/Lexer.h"
#include "engine/Parser.h"
#include "engine/ASTNode.h"

#include <QDebug>
#include <cmath>
#include <sstream>

namespace calculator::viewmodels {

CalculatorViewModel::CalculatorViewModel(QObject* parent)
    : QObject(parent)
{
}

void CalculatorViewModel::setHistoryViewModel(HistoryViewModel* history)
{
    m_history = history;
}

void CalculatorViewModel::setExpression(const QString& expr)
{
    if (m_expression == expr)
        return;
    m_expression = expr;
    emit expressionChanged();
}

void CalculatorViewModel::setResult(const QString& res)
{
    if (m_result == res)
        return;
    m_result = res;
    emit resultChanged();
}

void CalculatorViewModel::setErrorMessage(const QString& msg)
{
    if (m_errorMessage == msg)
        return;
    m_errorMessage = msg;
    emit errorMessageChanged();
}

void CalculatorViewModel::appendChar(const QString& ch)
{
    // Clear error on new input
    if (!m_errorMessage.isEmpty())
        setErrorMessage({});

    // If we just showed a result, start fresh when typing a digit or operator
    if (ch.length() == 1) {
        QChar c = ch.at(0);
        bool isDigit = (c >= '0' && c <= '9') || c == '.';
        bool isOperator = (c == '+' || c == '-' || c == '*' || c == '/'
                           || c == '^' || c == '%');
        // If expression is empty and we got a digit, replace "0"
        if (m_expression.isEmpty() && isDigit) {
            setExpression(ch);
            return;
        }
    }

    setExpression(m_expression + ch);
}

void CalculatorViewModel::clear()
{
    setExpression({});
    setResult(QStringLiteral("0"));
    setErrorMessage({});
}

void CalculatorViewModel::backspace()
{
    if (m_expression.isEmpty())
        return;
    if (!m_errorMessage.isEmpty())
        setErrorMessage({});
    setExpression(m_expression.chopped(1));
}

void CalculatorViewModel::evaluate()
{
    if (m_expression.trimmed().isEmpty()) {
        setResult(QStringLiteral("0"));
        return;
    }

    try {
        // Phase 1 engine pipeline: Lexer → Parser → AST → evaluate
        std::string expr = m_expression.toStdString();

        engine::Lexer lexer(expr);
        auto tokens = lexer.tokenize();

        engine::Parser parser(std::move(tokens));
        auto rpn = parser.parseToRPN();

        auto ast = engine::ASTBuilder::buildFromRPN(rpn);

        engine::Context ctx;
        ctx.isDegreeMode = false; // radian mode by default
        engine::Complex value = ast->evaluate(ctx);

        // Format the result
        double real = value.real();
        double imag = value.imag();

        if (std::isnan(real) && std::isnan(imag)) {
            setResult(QStringLiteral("NaN"));
        } else if (std::isinf(real) && std::isinf(imag)) {
            setResult(QStringLiteral("Infinity"));
        } else if (std::abs(imag) < 1e-15) {
            // Pure real result
            if (std::abs(real) < 1e-15)
                setResult(QStringLiteral("0"));
            else if (real == std::floor(real) && std::abs(real) < 1e15)
                setResult(QString::number(static_cast<long long>(real)));
            else
                setResult(QString::number(real, 'g', 12));
        } else {
            // Complex result
            QString res;
            if (std::abs(real) < 1e-15) real = 0.0;
            if (std::abs(imag) < 1e-15) imag = 0.0;

            if (real != 0.0) {
                if (std::abs(real) < 1e-15)
                    res = QStringLiteral("0");
                else if (real == std::real(real) && std::abs(real) < 1e15)
                    res = QString::number(static_cast<long long>(real));
                else
                    res = QString::number(real, 'g', 12);
            }

            if (imag != 0.0) {
                if (!res.isEmpty() && imag > 0)
                    res += QStringLiteral(" + ");
                else if (!res.isEmpty())
                    res += QStringLiteral(" - ");
                else if (imag < 0) {
                    res = QStringLiteral("-");
                    imag = -imag;
                }

                if (std::abs(imag) < 1e-15)
                    res += QStringLiteral("0");
                else if (imag == std::real(imag) && std::abs(imag) < 1e15)
                    res += QString::number(static_cast<long long>(imag)) + QStringLiteral("i");
                else
                    res += QString::number(imag, 'g', 12) + QStringLiteral("i");
            }

            if (res.isEmpty())
                res = QStringLiteral("0");
            setResult(res);
        }

        setErrorMessage({});

        // Record in history
        if (m_history) {
            m_history->addEntry(m_expression, m_result);
        }
    } catch (const engine::LexerError& e) {
        setErrorMessage(QString::fromStdString(e.what()));
        setResult(QStringLiteral("Error"));
    } catch (const engine::ParseError& e) {
        setErrorMessage(QString::fromStdString(e.what()));
        setResult(QStringLiteral("Error"));
    } catch (const std::exception& e) {
        setErrorMessage(QString::fromStdString(e.what()));
        setResult(QStringLiteral("Error"));
    }
}

} // namespace calculator::viewmodels