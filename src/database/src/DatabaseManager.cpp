#include "database/DatabaseManager.h"

#include <QCoreApplication>
#include <QDir>
#include <QSqlError>
#include <QSqlQuery>
#include <QStandardPaths>
#include <QUuid>
#include <QDebug>

namespace calculator::database {

DatabaseManager::DatabaseManager(QObject* parent)
    : QObject(parent)
{
}

DatabaseManager::~DatabaseManager()
{
    if (m_db.isOpen()) {
        m_db.close();
    }
}

bool DatabaseManager::initialize(const QString& dbPath)
{
    if (m_open)
        return true;

    QString path = dbPath;
    if (path.isEmpty()) {
        // Default: <app data dir>/calculator_suite.db
        QString dataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
        QDir().mkpath(dataDir);
        path = dataDir + QStringLiteral("/calculator_suite.db");
    }

    QString connName = QStringLiteral("calculator_db_") + QUuid::createUuid().toString(QUuid::Id128);
    m_db = QSqlDatabase::addDatabase(QStringLiteral("QSQLITE"), connName);
    m_db.setDatabaseName(path);

    if (!m_db.open()) {
        qWarning() << "DatabaseManager: failed to open database:" << m_db.lastError().text();
        return false;
    }

    // Enable WAL mode for better concurrent read performance
    QSqlQuery walQuery(m_db);
    walQuery.exec(QStringLiteral("PRAGMA journal_mode=WAL"));

    createSchema();
    m_open = true;
    return true;
}

void DatabaseManager::createSchema()
{
    QSqlQuery query(m_db);
    query.exec(QStringLiteral(
        "CREATE TABLE IF NOT EXISTS calculation_history ("
        "  id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  expression TEXT NOT NULL,"
        "  result TEXT NOT NULL,"
        "  timestamp TEXT NOT NULL DEFAULT (datetime('now'))"
        ")"
    ));

    // Index on timestamp for efficient ordering
    query.exec(QStringLiteral(
        "CREATE INDEX IF NOT EXISTS idx_history_timestamp "
        "ON calculation_history(timestamp DESC)"
    ));
}

qint64 DatabaseManager::addEntry(const QString& expression, const QString& result)
{
    QSqlQuery query(m_db);
    query.prepare(QStringLiteral(
        "INSERT INTO calculation_history (expression, result, timestamp) "
        "VALUES (:expr, :res, datetime('now'))"
    ));
    query.bindValue(QStringLiteral(":expr"), expression);
    query.bindValue(QStringLiteral(":res"), result);

    if (!query.exec()) {
        qWarning() << "DatabaseManager: failed to add entry:" << query.lastError().text();
        return -1;
    }

    return query.lastInsertId().toLongLong();
}

bool DatabaseManager::deleteEntry(qint64 id)
{
    QSqlQuery query(m_db);
    query.prepare(QStringLiteral("DELETE FROM calculation_history WHERE id = :id"));
    query.bindValue(QStringLiteral(":id"), id);

    if (!query.exec()) {
        qWarning() << "DatabaseManager::deleteEntry failed:" << query.lastError().text();
        return false;
    }
    return true;
}

bool DatabaseManager::clearHistory()
{
    QSqlQuery query(m_db);
    if (!query.exec(QStringLiteral("DELETE FROM calculation_history"))) {
        qWarning() << "DatabaseManager::clearHistory failed:" << query.lastError().text();
        return false;
    }
    return true;
}

QVector<HistoryEntry> DatabaseManager::allEntries() const
{
    return recentEntries(-1); // no limit
}

QVector<HistoryEntry> DatabaseManager::recentEntries(int limit) const
{
    QVector<HistoryEntry> entries;

    QString sql = QStringLiteral(
        "SELECT id, expression, result, timestamp "
        "FROM calculation_history ORDER BY timestamp DESC"
    );

    if (limit > 0) {
        sql += QStringLiteral(" LIMIT :limit");
    }

    QSqlQuery query(m_db);
    query.prepare(sql);
    if (limit > 0) {
        query.bindValue(QStringLiteral(":limit"), limit);
    }

    if (!query.exec()) {
        qWarning() << "DatabaseManager::recentEntries failed:" << query.lastError().text();
        return entries;
    }

    while (query.next()) {
        HistoryEntry entry;
        entry.id = query.value(0).toLongLong();
        entry.expression = query.value(1).toString();
        entry.result = query.value(2).toString();
        entry.timestamp = QDateTime::fromString(query.value(3).toString(), Qt::ISODate);
        entries.append(entry);
    }

    return entries;
}

} // namespace calculator::database