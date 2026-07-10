#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QScreen>
#include <QQuickWindow>
#include <QCoreApplication>

// تضمين كافة الـ ViewModels لضمان تسجيلها
#include "viewmodels/AppInfo.h"
#include "viewmodels/CalculatorViewModel.h"
#include "viewmodels/HistoryViewModel.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // 1. جلب نسخة الـ Singleton الخاصة بـ AppInfo وتهيئتها بناءً على أبعاد الشاشة
    auto* appInfo = calculator::viewmodels::AppInfo::instance();
    if (auto* screen = QGuiApplication::primaryScreen()) {
        qreal dp = screen->size().width() / 360.0;
        appInfo->setDp(qMax(1.0, dp));
    }

    QQmlApplicationEngine engine;

    // إعداد مسارات الـ Import لـ Qt 6
    engine.addImportPath(QStringLiteral("qrc:/qt/qml/"));
    engine.addImportPath(QCoreApplication::applicationDirPath());

    // ─── [التسجيل اليدوي الصريح لحل مشكلة التداخل والأخطاء] ───
    
    // أ) تسجيل كائن AppInfo كـ Singleton Instance
    qmlRegisterSingletonInstance("Calculator", 1, 0, "AppInfo", calculator::viewmodels::AppInfo::instance());

    // ب) تسجيل كلاس CalculatorViewModel كـ Type عادي ليتم إنشاؤه داخل الـ QML
    qmlRegisterType<calculator::viewmodels::CalculatorViewModel>("Calculator", 1, 0, "CalculatorViewModel");

    // ج) تسجيل HistoryViewModel كـ Singleton لتتم مشاركته (تأكد من وجود دالة instance() له)
    // إذا لم تكن دالة instance معرفة بعد في الـ cpp الخاص به، يمكنك استخدام qmlRegisterType أيضاً أو تهيئة كائن ثابت.
    qmlRegisterSingletonInstance("Calculator", 1, 0, "HistoryViewModel", calculator::viewmodels::HistoryViewModel::instance());


    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [&](QObject* obj, const QUrl&) {
        if (auto* window = qobject_cast<QQuickWindow*>(obj)) {
            if (auto* screen = window->screen()) {
                qreal dp = screen->size().width() / 360.0;
                calculator::viewmodels::AppInfo::instance()->setDp(qMax(1.0, dp));
            }
        }
    });

    // تحميل الموديول الرئيسي
    engine.loadFromModule("Calculator", "Main");

    if (engine.rootObjects().isEmpty()) {
        return -1;
    }

    return app.exec();
}
