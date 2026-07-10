#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QScreen>
#include <QQuickWindow>
#include <QCoreApplication>

#include "viewmodels/AppInfo.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Let the QML module handle type registration. 
    // We only initialize the instance logic if needed, but DO NOT call manual qmlRegister functions.
    auto* appInfo = calculator::viewmodels::AppInfo::instance();
    if (auto* screen = QGuiApplication::primaryScreen()) {
        qreal dp = screen->size().width() / 360.0;
        appInfo->setDp(qMax(1.0, dp));
    }

    QQmlApplicationEngine engine;

    // Clean import paths for modern Qt 6 static plugins
    engine.addImportPath(QStringLiteral("qrc:/qt/qml/"));
    engine.addImportPath(QCoreApplication::applicationDirPath());

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [&](QObject* obj, const QUrl&) {
        if (auto* window = qobject_cast<QQuickWindow*>(obj)) {
            if (auto* screen = window->screen()) {
                qreal dp = screen->size().width() / 360.0;
                calculator::viewmodels::AppInfo::instance()->setDp(qMax(1.0, dp));
            }
        }
    });

    // Load natively from the built-in module
    engine.loadFromModule("Calculator", "Main");

    if (engine.rootObjects().isEmpty()) {
        return -1;
    }

    return app.exec();
}
