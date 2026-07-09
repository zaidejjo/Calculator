#include <QtTest/QtTest>
#include <QTemporaryDir>
#include <QDir>

#include "database/DatabaseManager.h"
#include "viewmodels/HistoryViewModel.h"

using namespace calculator::database;
using namespace calculator::viewmodels;

class TestHistory : public QObject {
    Q_OBJECT

private slots:
    void initTestCase();
    void cleanupTestCase();

    void testDatabaseInitialization();
    void testAddEntry();
    void testAllEntries();
    void testDeleteEntry();
    void testClearHistory();
    void testViewModelAddEntry();
    void testViewModelDeleteEntry();
    void testViewModelClearHistory();
    void testViewModelExpressionAt();

private:
    QTemporaryDir* m_tempDir = nullptr;
    DatabaseManager* m_db = nullptr;
    HistoryViewModel* m_vm = nullptr;
    QString m_dbPath;
};

void TestHistory::initTestCase()
{
    m_tempDir = new QTemporaryDir();
    QVERIFY(m_tempDir->isValid());
    m_dbPath = m_tempDir->filePath("test_history.db");

    m_db = new DatabaseManager(this);
    m_vm = new HistoryViewModel(this);
}

void TestHistory::cleanupTestCase()
{
    delete m_tempDir;
}

void TestHistory::testDatabaseInitialization()
{
    QVERIFY(m_db->initialize(m_dbPath));
    // Second call should return true (already open)
    QVERIFY(m_db->initialize(m_dbPath));
}

void TestHistory::testAddEntry()
{
    qint64 id1 = m_db->addEntry("2+2", "4");
    QVERIFY(id1 > 0);

    qint64 id2 = m_db->addEntry("sin(0)", "0");
    QVERIFY(id2 > 0);
    QVERIFY(id2 != id1);
}

void TestHistory::testAllEntries()
{
    auto entries = m_db->allEntries();
    QCOMPARE(entries.size(), 2);

    // Both entries exist (order may vary since same timestamp)
    bool foundFirst = (entries[0].expression == "2+2" && entries[0].result == "4")
                   || (entries[1].expression == "2+2" && entries[1].result == "4");
    QVERIFY(foundFirst);

    bool foundSecond = (entries[0].expression == "sin(0)" && entries[0].result == "0")
                    || (entries[1].expression == "sin(0)" && entries[1].result == "0");
    QVERIFY(foundSecond);
}

void TestHistory::testDeleteEntry()
{
    auto entries = m_db->allEntries();
    int beforeCount = entries.size();

    // Delete the first entry
    qint64 idToDelete = entries[0].id;
    QVERIFY(m_db->deleteEntry(idToDelete));

    entries = m_db->allEntries();
    QCOMPARE(entries.size(), beforeCount - 1);
}

void TestHistory::testClearHistory()
{
    QVERIFY(m_db->clearHistory());
    auto entries = m_db->allEntries();
    QCOMPARE(entries.size(), 0);
}

void TestHistory::testViewModelAddEntry()
{
    // Initialize the ViewModel's database with a separate path
    QString vmDbPath = m_tempDir->filePath("test_vm_history.db");
    m_vm->initializeDatabase(vmDbPath);

    m_vm->addEntry("3*4", "12");
    m_vm->addEntry("10/2", "5");

    QCOMPARE(m_vm->rowCount(), 2);
    QCOMPARE(m_vm->expressionAt(0), QStringLiteral("10/2"));
    QCOMPARE(m_vm->expressionAt(1), QStringLiteral("3*4"));
}

void TestHistory::testViewModelDeleteEntry()
{
    int beforeCount = m_vm->rowCount();
    m_vm->deleteEntry(0); // delete newest
    QCOMPARE(m_vm->rowCount(), beforeCount - 1);
    QCOMPARE(m_vm->expressionAt(0), QStringLiteral("3*4"));
}

void TestHistory::testViewModelClearHistory()
{
    m_vm->clearHistory();
    QCOMPARE(m_vm->rowCount(), 0);
}

void TestHistory::testViewModelExpressionAt()
{
    // Out of bounds
    QCOMPARE(m_vm->expressionAt(-1), QString());
    QCOMPARE(m_vm->expressionAt(0), QString());

    // Add one and verify
    m_vm->addEntry("test", "42");
    QCOMPARE(m_vm->expressionAt(0), QStringLiteral("test"));
}

QTEST_MAIN(TestHistory)
#include "test_history.moc"