#include "viewmodels/HistoryViewModel.h"
#include <QAbstractListModel>
#include <QAbstractItemModel>
#include "database/DatabaseManager.h"

#include <QDebug>

namespace calculator::viewmodels {

HistoryViewModel::HistoryViewModel(QObject* parent)
    : QAbstractListModel(parent)
{
    initializeDatabase();
}

void HistoryViewModel::initializeDatabase(const QString& dbPath)
{
    if (m_db)
        return;

    m_db = new database::DatabaseManager(this);
    if (!m_db->initialize(dbPath)) {
        qWarning() << "HistoryViewModel: database initialization failed";
    }
    refresh();
}

// ── QAbstractListModel interface ─────────────────────────────

int HistoryViewModel::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid())
        return 0;
    return m_entries.size();
}

QVariant HistoryViewModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_entries.size())
        return {};

    const auto& entry = m_entries.at(index.row());

    switch (role) {
    case ExpressionRole:
    case Qt::DisplayRole:
        return entry.expression;
    case ResultRole:
        return entry.result;
    case TimestampRole:
        return entry.timestamp.toString(QStringLiteral("yyyy-MM-dd hh:mm:ss"));
    default:
        return {};
    }
}

QHash<int, QByteArray> HistoryViewModel::roleNames() const
{
    return {
        {ExpressionRole, "expression"},
        {ResultRole,     "result"},
        {TimestampRole,  "timestamp"},
    };
}

// ── Operations ─────────────────────────────────────────────────

void HistoryViewModel::clearHistory()
{
    if (!m_db)
        return;

    beginResetModel();
    m_db->clearHistory();
    m_entries.clear();
    endResetModel();
}

void HistoryViewModel::deleteEntry(int row)
{
    if (!m_db || row < 0 || row >= m_entries.size())
        return;

    qint64 id = m_entries.at(row).id;
    beginRemoveRows(QModelIndex(), row, row);
    m_db->deleteEntry(id);
    m_entries.removeAt(row);
    endRemoveRows();
}

void HistoryViewModel::refresh()
{
    if (!m_db)
        return;

    beginResetModel();
    m_entries = m_db->recentEntries(100);
    endResetModel();
}

void HistoryViewModel::addEntry(const QString& expression, const QString& result)
{
    if (!m_db)
        return;

    qint64 id = m_db->addEntry(expression, result);
    if (id < 0)
        return;

    // Prepend to the list (newest first)
    database::HistoryEntry entry;
    entry.id = id;
    entry.expression = expression;
    entry.result = result;
    entry.timestamp = QDateTime::currentDateTime();

    beginInsertRows(QModelIndex(), 0, 0);
    m_entries.prepend(entry);
    endInsertRows();
}

QString HistoryViewModel::expressionAt(int row) const
{
    if (row < 0 || row >= m_entries.size())
        return {};
    return m_entries.at(row).expression;
}

} // namespace calculator::viewmodels