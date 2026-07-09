#ifndef CALCULATOR_DATABASEMANAGER_H
#define CALCULATOR_DATABASEMANAGER_H

#include <QObject>
#include <QSqlDatabase>
#include <QString>
#include <QVector>
#include <QDateTime>

namespace calculator::database {

/**
 * @brief Manages the SQLite database connection and schema.
 *
 * Provides CRUD operations for the calculation_history table.
 * Thread-safe for single-threaded Qt Quick usage.
 */
struct HistoryEntry {
    qint64 id = 0;
    QString expression;
    QString result;
    QDateTime timestamp;
};

class DatabaseManager : public QObject
{
    Q_OBJECT

public:
    explicit DatabaseManager(QObject* parent = nullptr);
    ~DatabaseManager() override;

    /// Open (or create) the database. Returns true on success.
    bool initialize(const QString& dbPath = QString());

    /// Insert a calculation into history. Returns the new row id.
    qint64 addEntry(const QString& expression, const QString& result);

    /// Delete a single entry by id.
    bool deleteEntry(qint64 id);

    /// Clear all history entries.
    bool clearHistory();

    /// Fetch all entries, newest first.
    QVector<HistoryEntry> allEntries() const;

    /// Fetch the most recent N entries.
    QVector<HistoryEntry> recentEntries(int limit = 50) const;

private:
    void createSchema();

    QSqlDatabase m_db;
    bool m_open = false;
};

} // namespace calculator::database

#endif // CALCULATOR_DATABASEMANAGER_H