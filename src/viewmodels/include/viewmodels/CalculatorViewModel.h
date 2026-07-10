#ifndef CALCULATOR_CALCULATORVIEWMODEL_H
#define CALCULATOR_CALCULATORVIEWMODEL_H
 
#include <QAbstractItemModel>
#include <QAbstractListModel>
#include <QtQml/qqmlregistration.h>
#include <QObject>
#include <QString>
#include <QtQml/QQmlEngine>
#include "viewmodels/HistoryViewModel.h"

namespace calculator::viewmodels {

/**
 * @brief ViewModel for the main calculator panel.
 *
 * Exposes expression/result/errorMessage to QML and provides
 * Q_INVOKABLE slots for button interactions. Uses the engine
 * library (Lexer → Parser → AST → evaluate) to compute results.
 */
class CalculatorViewModel : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString expression READ expression NOTIFY expressionChanged)
    Q_PROPERTY(QString result READ result NOTIFY resultChanged)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)

public:
    explicit CalculatorViewModel(QObject* parent = nullptr);

    QString expression() const noexcept { return m_expression; }
    QString result() const noexcept { return m_result; }
    QString errorMessage() const noexcept { return m_errorMessage; }

    Q_INVOKABLE void appendChar(const QString& ch);
    Q_INVOKABLE void clear();
    Q_INVOKABLE void backspace();
    Q_INVOKABLE void evaluate();

    /// Set the HistoryViewModel to record successful evaluations.
    Q_INVOKABLE void setHistoryViewModel(HistoryViewModel* history);

signals:
    void expressionChanged();
    void resultChanged();
    void errorMessageChanged();

private:
    void setExpression(const QString& expr);
    void setResult(const QString& res);
    void setErrorMessage(const QString& msg);

    QString m_expression;
    QString m_result{QStringLiteral("0")};
    QString m_errorMessage;
    HistoryViewModel* m_history = nullptr;
};

} // namespace calculator::viewmodels

#endif // CALCULATOR_CALCULATORVIEWMODEL_H
