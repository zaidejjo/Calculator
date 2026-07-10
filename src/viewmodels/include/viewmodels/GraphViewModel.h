#ifndef CALCULATOR_GRAPHVIEWMODEL_H
#define CALCULATOR_GRAPHVIEWMODEL_H
 
#include <QAbstractItemModel>
#include <QAbstractListModel>
#include <QtQml/qqmlregistration.h>
#include <QObject>
#include <QString>
#include <QVector>
#include <QVariantList>
#include <QColor>
#include <memory>
#include <QtQml/QQmlEngine>

namespace calculator::engine {
class ASTNode;
}

namespace calculator::viewmodels {

/**
 * @brief Represents a single plotted function.
 */
struct GraphFunction {
    QString expression;
    QColor color;
    bool visible = true;
    std::shared_ptr<calculator::engine::ASTNode> ast; // cached AST for fast re-evaluation
};

/**
 * @brief ViewModel for the interactive graphing panel.
 *
 * Manages a list of functions, viewport bounds, and point sampling.
 * Exposes data to QML via properties and Q_INVOKABLE methods.
 */
class GraphViewModel : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariantList functions READ functionsV NOTIFY functionsChanged)
    Q_PROPERTY(QVariantList sampledData READ sampledData NOTIFY sampledDataChanged)
    Q_PROPERTY(qreal xMin READ xMin WRITE setXMin NOTIFY viewportChanged)
    Q_PROPERTY(qreal xMax READ xMax WRITE setXMax NOTIFY viewportChanged)
    Q_PROPERTY(qreal yMin READ yMin NOTIFY viewportChanged)
    Q_PROPERTY(qreal yMax READ yMax NOTIFY viewportChanged)
    Q_PROPERTY(int sampleCount READ sampleCount WRITE setSampleCount NOTIFY sampleCountChanged)

public:
    explicit GraphViewModel(QObject* parent = nullptr);

    // ── Function management ──────────────────────────────────
    Q_INVOKABLE int addFunction(const QString& expression);
    Q_INVOKABLE void removeFunction(int index);
    Q_INVOKABLE void toggleFunction(int index);
    Q_INVOKABLE void setFunctionColor(int index, const QColor& color);
    Q_INVOKABLE void updateFunction(int index, const QString& expression);

    // ── Viewport control ─────────────────────────────────────
    Q_INVOKABLE void zoomIn();
    Q_INVOKABLE void zoomOut();
    Q_INVOKABLE void pan(qreal dx, qreal dy);
    Q_INVOKABLE void resetView();

    // ── Sampling ─────────────────────────────────────────────
    Q_INVOKABLE void resample();

    // ── Property accessors ───────────────────────────────────
    QVariantList functionsV() const;
    QVariantList sampledData() const;

    qreal xMin() const noexcept { return m_xMin; }
    qreal xMax() const noexcept { return m_xMax; }
    qreal yMin() const noexcept { return m_yMin; }
    qreal yMax() const noexcept { return m_yMax; }
    int sampleCount() const noexcept { return m_sampleCount; }
    int functionCount() const noexcept { return m_functions.size(); }

    void setXMin(qreal v);
    void setXMax(qreal v);
    void setSampleCount(int n);

signals:
    void functionsChanged();
    void sampledDataChanged();
    void viewportChanged();
    void sampleCountChanged();

private:
    void updateYBounds();
    QVariantList sampleFunction(const GraphFunction& func) const;

    QVector<GraphFunction> m_functions;
    qreal m_xMin = -10.0;
    qreal m_xMax = 10.0;
    qreal m_yMin = -10.0;
    qreal m_yMax = 10.0;
    int m_sampleCount = 500;
};

} // namespace calculator::viewmodels

#endif // CALCULATOR_GRAPHVIEWMODEL_H