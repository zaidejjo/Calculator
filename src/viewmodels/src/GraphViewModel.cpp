#include "viewmodels/GraphViewModel.h"
#include <QAbstractListModel>
#include <QAbstractItemModel>

#include "engine/Lexer.h"
#include "engine/Parser.h"
#include "engine/ASTNode.h"

#include <QDebug>
#include <QtMath>
#include <cmath>
#include <memory>

namespace calculator::viewmodels {

// ── Predefined color palette ────────────────────────────────────
static const QVector<QColor> s_palette = {
    QColor("#4AD9FF"),  // cyan
    QColor("#FF6B6B"),  // red
    QColor("#6BCB77"),  // green
    QColor("#FFD93D"),  // yellow
    QColor("#C084FC"),  // purple
    QColor("#FB923C"),  // orange
    QColor("#38BDF8"),  // sky
    QColor("#F472B6"),  // pink
};

GraphViewModel::GraphViewModel(QObject* parent)
    : QObject(parent)
{
}

// ── Function management ─────────────────────────────────────────

int GraphViewModel::addFunction(const QString& expression)
{
    // Parse and cache the AST
    std::shared_ptr<calculator::engine::ASTNode> ast;
    try {
        std::string expr = expression.toStdString();
        calculator::engine::Lexer lexer(expr);
        auto tokens = lexer.tokenize();
        calculator::engine::Parser parser(std::move(tokens));
        auto rpn = parser.parseToRPN();
        ast = calculator::engine::ASTBuilder::buildFromRPN(rpn);
    } catch (const std::exception& e) {
        qWarning() << "GraphViewModel: failed to parse" << expression << ":" << e.what();
        return -1;
    }

    GraphFunction func;
    func.expression = expression;
    func.color = s_palette[m_functions.size() % s_palette.size()];
    func.visible = true;
    func.ast = ast;

    m_functions.append(func);
    emit functionsChanged();
    resample();
    return m_functions.size() - 1;
}

void GraphViewModel::removeFunction(int index)
{
    if (index < 0 || index >= m_functions.size())
        return;
    m_functions.removeAt(index);
    emit functionsChanged();
    resample();
}

void GraphViewModel::toggleFunction(int index)
{
    if (index < 0 || index >= m_functions.size())
        return;
    m_functions[index].visible = !m_functions[index].visible;
    emit functionsChanged();
    resample();
}

void GraphViewModel::setFunctionColor(int index, const QColor& color)
{
    if (index < 0 || index >= m_functions.size())
        return;
    m_functions[index].color = color;
    emit functionsChanged();
}

void GraphViewModel::updateFunction(int index, const QString& expression)
{
    if (index < 0 || index >= m_functions.size())
        return;

    // Re-parse
    try {
        std::string expr = expression.toStdString();
        calculator::engine::Lexer lexer(expr);
        auto tokens = lexer.tokenize();
        calculator::engine::Parser parser(std::move(tokens));
        auto rpn = parser.parseToRPN();
        m_functions[index].ast = calculator::engine::ASTBuilder::buildFromRPN(rpn);
        m_functions[index].expression = expression;
        emit functionsChanged();
        resample();
    } catch (const std::exception& e) {
        qWarning() << "GraphViewModel: failed to update function:" << e.what();
    }
}

// ── Viewport control ────────────────────────────────────────────

void GraphViewModel::zoomIn()
{
    qreal cx = (m_xMin + m_xMax) / 2.0;
    qreal cy = (m_yMin + m_yMax) / 2.0;
    qreal xRange = (m_xMax - m_xMin) * 0.75;
    qreal yRange = (m_yMax - m_yMin) * 0.75;
    m_xMin = cx - xRange / 2.0;
    m_xMax = cx + xRange / 2.0;
    m_yMin = cy - yRange / 2.0;
    m_yMax = cy + yRange / 2.0;
    emit viewportChanged();
    resample();
}

void GraphViewModel::zoomOut()
{
    qreal cx = (m_xMin + m_xMax) / 2.0;
    qreal cy = (m_yMin + m_yMax) / 2.0;
    qreal xRange = (m_xMax - m_xMin) / 0.75;
    qreal yRange = (m_yMax - m_yMin) / 0.75;
    m_xMin = cx - xRange / 2.0;
    m_xMax = cx + xRange / 2.0;
    m_yMin = cy - yRange / 2.0;
    m_yMax = cy + yRange / 2.0;
    emit viewportChanged();
    resample();
}

void GraphViewModel::pan(qreal dx, qreal dy)
{
    qreal xRange = m_xMax - m_xMin;
    qreal yRange = m_yMax - m_yMin;
    m_xMin -= dx * xRange;
    m_xMax -= dx * xRange;
    m_yMin -= dy * yRange;
    m_yMax -= dy * yRange;
    emit viewportChanged();
    resample();
}

void GraphViewModel::resetView()
{
    m_xMin = -10.0;
    m_xMax = 10.0;
    m_yMin = -10.0;
    m_yMax = 10.0;
    emit viewportChanged();
    resample();
}

// ── Property setters ────────────────────────────────────────────

void GraphViewModel::setXMin(qreal v)
{
    if (qFuzzyCompare(m_xMin, v))
        return;
    m_xMin = v;
    emit viewportChanged();
    resample();
}

void GraphViewModel::setXMax(qreal v)
{
    if (qFuzzyCompare(m_xMax, v))
        return;
    m_xMax = v;
    emit viewportChanged();
    resample();
}

void GraphViewModel::setSampleCount(int n)
{
    if (m_sampleCount == n)
        return;
    m_sampleCount = qBound(50, n, 5000);
    emit sampleCountChanged();
    resample();
}

// ── Data export for QML ─────────────────────────────────────────

QVariantList GraphViewModel::functionsV() const
{
    QVariantList list;
    for (const auto& func : m_functions) {
        QVariantMap map;
        map["expression"] = func.expression;
        map["color"] = func.color;
        map["visible"] = func.visible;
        list.append(map);
    }
    return list;
}

QVariantList GraphViewModel::sampledData() const
{
    QVariantList allSeries;
    for (const auto& func : m_functions) {
        if (!func.visible)
            continue;
        allSeries.append(sampleFunction(func));
    }
    return allSeries;
}

// ── Sampling ────────────────────────────────────────────────────

QVariantList GraphViewModel::sampleFunction(const GraphFunction& func) const
{
    QVariantList points;
    if (!func.ast)
        return points;

    calculator::engine::Context ctx;
    ctx.isDegreeMode = false;

    qreal step = (m_xMax - m_xMin) / static_cast<qreal>(m_sampleCount);
    if (step <= 0.0)
        return points;

    points.reserve(m_sampleCount + 1);

    for (int i = 0; i <= m_sampleCount; ++i) {
        qreal x = m_xMin + i * step;
        ctx.variables["x"] = x;

        try {
            calculator::engine::Complex val = func.ast->evaluate(ctx);
            qreal y = val.real();

            // Skip NaN, inf, or extreme values
            if (std::isnan(y) || std::isinf(y) || std::abs(y) > 1e12)
                continue;

            QVariantMap pt;
            pt["x"] = x;
            pt["y"] = y;
            points.append(pt);
        } catch (...) {
            // Skip points that cause evaluation errors
            continue;
        }
    }

    return points;
}

void GraphViewModel::resample()
{
    // Auto-compute Y bounds from visible functions
    updateYBounds();
    emit sampledDataChanged();
}

void GraphViewModel::updateYBounds()
{
    if (m_functions.isEmpty()) {
        m_yMin = -10.0;
        m_yMax = 10.0;
        return;
    }

    qreal yMin = std::numeric_limits<qreal>::max();
    qreal yMax = std::numeric_limits<qreal>::lowest();
    bool hasData = false;

    calculator::engine::Context ctx;
    ctx.isDegreeMode = false;
    qreal step = (m_xMax - m_xMin) / static_cast<qreal>(m_sampleCount);

    for (const auto& func : m_functions) {
        if (!func.visible || !func.ast)
            continue;

        for (int i = 0; i <= m_sampleCount; ++i) {
            qreal x = m_xMin + i * step;
            ctx.variables["x"] = x;

            try {
                calculator::engine::Complex val = func.ast->evaluate(ctx);
                qreal y = val.real();
                if (!std::isnan(y) && !std::isinf(y) && std::abs(y) < 1e12) {
                    yMin = qMin(yMin, y);
                    yMax = qMax(yMax, y);
                    hasData = true;
                }
            } catch (...) {
                continue;
            }
        }
    }

    if (hasData) {
        // Add 10% padding
        qreal padding = (yMax - yMin) * 0.1;
        if (padding < 1.0) padding = 1.0;
        m_yMin = yMin - padding;
        m_yMax = yMax + padding;
    } else {
        m_yMin = -10.0;
        m_yMax = 10.0;
    }
}

} // namespace calculator::viewmodels