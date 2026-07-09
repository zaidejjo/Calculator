#include <QtTest/QtTest>
#include "viewmodels/CalculatorViewModel.h"

using namespace calculator::viewmodels;

class TestCalculatorViewModel : public QObject {
    Q_OBJECT

private slots:
    void initTestCase();
    void testInitialState();
    void testAppendChar();
    void testClear();
    void testBackspace();
    void testEvaluateSimple();
    void testEvaluateComplex();
    void testEvaluateError();
    void testEvaluateEmpty();
    void testAppendAfterResult();
    void cleanupTestCase();

private:
    CalculatorViewModel* vm = nullptr;
};

void TestCalculatorViewModel::initTestCase()
{
    vm = new CalculatorViewModel(this);
}

void TestCalculatorViewModel::testInitialState()
{
    QCOMPARE(vm->expression(), QString());
    QCOMPARE(vm->result(), QStringLiteral("0"));
    QCOMPARE(vm->errorMessage(), QString());
}

void TestCalculatorViewModel::testAppendChar()
{
    vm->clear();
    vm->appendChar("1");
    QCOMPARE(vm->expression(), QStringLiteral("1"));
    vm->appendChar("+");
    QCOMPARE(vm->expression(), QStringLiteral("1+"));
    vm->appendChar("2");
    QCOMPARE(vm->expression(), QStringLiteral("1+2"));
}

void TestCalculatorViewModel::testClear()
{
    vm->appendChar("5");
    vm->appendChar("+");
    vm->appendChar("3");
    vm->clear();
    QCOMPARE(vm->expression(), QString());
    QCOMPARE(vm->result(), QStringLiteral("0"));
    QCOMPARE(vm->errorMessage(), QString());
}

void TestCalculatorViewModel::testBackspace()
{
    vm->clear();
    vm->appendChar("123");
    vm->backspace();
    QCOMPARE(vm->expression(), QStringLiteral("12"));
    vm->backspace();
    QCOMPARE(vm->expression(), QStringLiteral("1"));
    vm->backspace();
    QCOMPARE(vm->expression(), QString());
    // Backspace on empty does nothing
    vm->backspace();
    QCOMPARE(vm->expression(), QString());
}

void TestCalculatorViewModel::testEvaluateSimple()
{
    vm->clear();
    vm->appendChar("3");
    vm->appendChar("+");
    vm->appendChar("5");
    vm->evaluate();
    QCOMPARE(vm->result(), QStringLiteral("8"));
    QCOMPARE(vm->errorMessage(), QString());
}

void TestCalculatorViewModel::testEvaluateComplex()
{
    vm->clear();
    vm->appendChar("2");
    vm->appendChar("*");
    vm->appendChar("(");
    vm->appendChar("3");
    vm->appendChar("+");
    vm->appendChar("4");
    vm->appendChar(")");
    vm->appendChar("^");
    vm->appendChar("2");
    vm->evaluate();
    QCOMPARE(vm->result(), QStringLiteral("98"));
    QCOMPARE(vm->errorMessage(), QString());
}

void TestCalculatorViewModel::testEvaluateError()
{
    vm->clear();
    vm->appendChar("5");
    vm->appendChar("/");
    vm->appendChar("0");
    vm->evaluate();
    // Division by zero returns inf, not an error
    QCOMPARE(vm->result(), QStringLiteral("Infinity"));
    QCOMPARE(vm->errorMessage(), QString());
}

void TestCalculatorViewModel::testEvaluateEmpty()
{
    vm->clear();
    vm->evaluate();
    QCOMPARE(vm->result(), QStringLiteral("0"));
    QCOMPARE(vm->errorMessage(), QString());
}

void TestCalculatorViewModel::testAppendAfterResult()
{
    vm->clear();
    vm->appendChar("2+2");
    vm->evaluate();
    QCOMPARE(vm->result(), QStringLiteral("4"));

    // Appending more chars should continue the expression
    vm->appendChar("+");
    QCOMPARE(vm->expression(), QStringLiteral("2+2+"));
    vm->appendChar("1");
    vm->evaluate();
    QCOMPARE(vm->result(), QStringLiteral("5"));
}

void TestCalculatorViewModel::cleanupTestCase()
{
    // Nothing to clean up
}

QTEST_MAIN(TestCalculatorViewModel)
#include "test_calculatorviewmodel.moc"