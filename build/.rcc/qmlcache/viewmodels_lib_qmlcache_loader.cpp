#include <QtQml/qqmlprivate.h>
#include <QtCore/qdir.h>
#include <QtCore/qurl.h>
#include <QtCore/qhash.h>
#include <QtCore/qstring.h>

namespace QmlCacheGeneratedCode {
namespace _qt_qml_Calculator_qml_Main_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_Theme_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_panels_CalculatorPanel_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_panels_SolverPanel_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_panels_GraphPanel_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_panels_HistoryPanel_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_components_CalcButton_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_components_ExpressionInput_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_components_ResultDisplay_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_components_FunctionColorPicker_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}
namespace _qt_qml_Calculator_qml_components_ComplexLabel_qml { 
    extern const unsigned char qmlData[];
    extern const QQmlPrivate::AOTCompiledFunction aotBuiltFunctions[];
    const QQmlPrivate::CachedQmlUnit unit = {
        reinterpret_cast<const QV4::CompiledData::Unit*>(&qmlData), &aotBuiltFunctions[0], nullptr
    };
}

}
namespace {
struct Registry {
    Registry();
    ~Registry();
    QHash<QString, const QQmlPrivate::CachedQmlUnit*> resourcePathToCachedUnit;
    static const QQmlPrivate::CachedQmlUnit *lookupCachedUnit(const QUrl &url);
};

Q_GLOBAL_STATIC(Registry, unitRegistry)


Registry::Registry() {
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/Main.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_Main_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/Theme.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_Theme_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/panels/CalculatorPanel.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_panels_CalculatorPanel_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/panels/SolverPanel.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_panels_SolverPanel_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/panels/GraphPanel.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_panels_GraphPanel_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/panels/HistoryPanel.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_panels_HistoryPanel_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/components/CalcButton.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_components_CalcButton_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/components/ExpressionInput.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_components_ExpressionInput_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/components/ResultDisplay.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_components_ResultDisplay_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/components/FunctionColorPicker.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_components_FunctionColorPicker_qml::unit);
    resourcePathToCachedUnit.insert(QStringLiteral("/qt/qml/Calculator/qml/components/ComplexLabel.qml"), &QmlCacheGeneratedCode::_qt_qml_Calculator_qml_components_ComplexLabel_qml::unit);
    QQmlPrivate::RegisterQmlUnitCacheHook registration;
    registration.structVersion = 0;
    registration.lookupCachedQmlUnit = &lookupCachedUnit;
    QQmlPrivate::qmlregister(QQmlPrivate::QmlUnitCacheHookRegistration, &registration);
}

Registry::~Registry() {
    QQmlPrivate::qmlunregister(QQmlPrivate::QmlUnitCacheHookRegistration, quintptr(&lookupCachedUnit));
}

const QQmlPrivate::CachedQmlUnit *Registry::lookupCachedUnit(const QUrl &url) {
    if (url.scheme() != QLatin1String("qrc"))
        return nullptr;
    QString resourcePath = QDir::cleanPath(url.path());
    if (resourcePath.isEmpty())
        return nullptr;
    if (!resourcePath.startsWith(QLatin1Char('/')))
        resourcePath.prepend(QLatin1Char('/'));
    return unitRegistry()->resourcePathToCachedUnit.value(resourcePath, nullptr);
}
}
int QT_MANGLE_NAMESPACE(qInitResources_qmlcache_viewmodels_lib)() {
    ::unitRegistry();
    return 1;
}
Q_CONSTRUCTOR_FUNCTION(QT_MANGLE_NAMESPACE(qInitResources_qmlcache_viewmodels_lib))
int QT_MANGLE_NAMESPACE(qCleanupResources_qmlcache_viewmodels_lib)() {
    return 1;
}
