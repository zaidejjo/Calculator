#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QScreen>
#include <QQuickWindow>

#include "viewmodels/AppInfo.h"
#include "viewmodels/CalculatorViewModel.h"
#include "viewmodels/HistoryViewModel.h"
#include "viewmodels/GraphViewModel.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // ── Register HistoryViewModel* as a known meta-type ─────────
    // Required so QML can pass HistoryViewModel* as a parameter
    // to CalculatorViewModel::setHistoryViewModel(HistoryViewModel*).
    qRegisterMetaType<calculator::viewmodels::HistoryViewModel*>("HistoryViewModel*");

    // ── Register AppInfo singleton ──────────────────────────────
    auto* appInfo = calculator::viewmodels::AppInfo::instance();
    qmlRegisterSingletonInstance("Calculator", 1, 0, "AppInfo", appInfo);

    // ── Create and register HistoryViewModel singleton ──────────────
    auto* historyVM = new calculator::viewmodels::HistoryViewModel();
    historyVM->initializeDatabase();
    qmlRegisterSingletonInstance("Calculator", 1, 0, "HistoryViewModel", historyVM);

    // ── Create and register GraphViewModel singleton ────────────
    auto* graphVM = new calculator::viewmodels::GraphViewModel();
    qmlRegisterSingletonInstance("Calculator", 1, 0, "GraphViewModel", graphVM);

    // ── Register CalculatorViewModel (creatable from QML) ───────
    qmlRegisterType<calculator::viewmodels::CalculatorViewModel>(
        "Calculator", 1, 0, "CalculatorViewModel");

    // ── Set initial dp from primary screen before engine loads ──
    // This ensures AppInfo.dp is correct from the very first frame,
    // preventing layout from rendering at 1.0 scale momentarily.
    if (auto* screen = QGuiApplication::primaryScreen()) {
        qreal dp = screen->size().width() / 360.0;
        appInfo->setDp(dp);
    }

    QQmlApplicationEngine engine;

    // ── Update dp when the first window is created (handles
    //     multi-screen / dynamic screen changes) ─────────────────
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [&](QObject* obj, const QUrl&) {
        if (auto* window = qobject_cast<QQuickWindow*>(obj)) {
            if (auto* screen = window->screen()) {
                qreal dp = screen->size().width() / 360.0;
                appInfo->setDp(dp);
            }
        }
    });

    engine.loadFromModule("Calculator", "Main");

    return app.exec();
}