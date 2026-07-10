#ifndef CALCULATOR_HISTORYVIEWMODEL_H
#define CALCULATOR_HISTORYVIEWMODEL_H
 
#include <QAbstractItemModel>
#include <QAbstractListModel>
#include <QtQml/qqmlregistration.h>
#include <QDateTime>
#include <QString>
#include <QVector>
#include <QtQml/QQmlEngine>

#include "database/DatabaseManager.h"

namespace calculator::viewmodels {

/**
 * @brief ViewModel for the calculation history panel.
 *
 * Exposes history entries as a QAbstractListModel with roles:
 *   - expression (string)
 *   - result     (string)
 *   - timestamp  (string, formatted)
 *
 * Provides Q_INVOKABLE methods for clear/delete/refresh.
 */
class HistoryViewModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

public:

public:
    enum Roles {
        ExpressionRole = Qt::UserRole + 1,
        ResultRole,
        TimestampRole,
    };

    explicit HistoryViewModel(QObject* parent = nullptr);

    // ── QAbstractListModel interface ─────────────────────────
    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role = Qt::DisplayRole) const override;
    QHash<int, QByteArray> roleNames() const override;

    // ── Q_INVOKABLE operations ───────────────────────────────
    Q_INVOKABLE void clearHistory();
    Q_INVOKABLE void deleteEntry(int row);
    Q_INVOKABLE void refresh();

    /// Add a new entry (called from CalculatorViewModel).
    Q_INVOKABLE void addEntry(const QString& expression, const QString& result);

    /// Get the expression at a given row (for tap-to-restore).
    Q_INVOKABLE QString expressionAt(int row) const;

    /// Initialize the database connection. Optionally specify a db path.
    void initializeDatabase(const QString& dbPath = QString());

private:
    database::DatabaseManager* m_db = nullptr;
    QVector<database::HistoryEntry> m_entries;
};

} // namespace calculator::viewmodels

#endif // CALCULATOR_HISTORYVIEWMODEL_H