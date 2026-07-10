/****************************************************************************
** Meta object code from reading C++ file 'GraphViewModel.h'
**
** Created by: The Qt Meta Object Compiler version 69 (Qt 6.11.1)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "../../../src/viewmodels/include/viewmodels/GraphViewModel.h"
#include <QtCore/qmetatype.h>

#include <QtCore/qtmochelpers.h>

#include <memory>


#include <QtCore/qxptype_traits.h>
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'GraphViewModel.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 69
#error "This file was generated using the moc from 6.11.1. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

#ifndef Q_CONSTINIT
#define Q_CONSTINIT
#endif

QT_WARNING_PUSH
QT_WARNING_DISABLE_DEPRECATED
QT_WARNING_DISABLE_GCC("-Wuseless-cast")
namespace {
struct qt_meta_tag_ZN10calculator10viewmodels14GraphViewModelE_t {};
} // unnamed namespace

template <> constexpr inline auto calculator::viewmodels::GraphViewModel::qt_create_metaobjectdata<qt_meta_tag_ZN10calculator10viewmodels14GraphViewModelE_t>()
{
    namespace QMC = QtMocConstants;
    QtMocHelpers::StringRefStorage qt_stringData {
        "calculator::viewmodels::GraphViewModel",
        "QML.Element",
        "auto",
        "QML.Singleton",
        "true",
        "functionsChanged",
        "",
        "sampledDataChanged",
        "viewportChanged",
        "sampleCountChanged",
        "addFunction",
        "expression",
        "removeFunction",
        "index",
        "toggleFunction",
        "setFunctionColor",
        "QColor",
        "color",
        "updateFunction",
        "zoomIn",
        "zoomOut",
        "pan",
        "dx",
        "dy",
        "resetView",
        "resample",
        "functions",
        "QVariantList",
        "sampledData",
        "xMin",
        "xMax",
        "yMin",
        "yMax",
        "sampleCount"
    };

    QtMocHelpers::UintData qt_methods {
        // Signal 'functionsChanged'
        QtMocHelpers::SignalData<void()>(5, 6, QMC::AccessPublic, QMetaType::Void),
        // Signal 'sampledDataChanged'
        QtMocHelpers::SignalData<void()>(7, 6, QMC::AccessPublic, QMetaType::Void),
        // Signal 'viewportChanged'
        QtMocHelpers::SignalData<void()>(8, 6, QMC::AccessPublic, QMetaType::Void),
        // Signal 'sampleCountChanged'
        QtMocHelpers::SignalData<void()>(9, 6, QMC::AccessPublic, QMetaType::Void),
        // Method 'addFunction'
        QtMocHelpers::MethodData<int(const QString &)>(10, 6, QMC::AccessPublic, QMetaType::Int, {{
            { QMetaType::QString, 11 },
        }}),
        // Method 'removeFunction'
        QtMocHelpers::MethodData<void(int)>(12, 6, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 13 },
        }}),
        // Method 'toggleFunction'
        QtMocHelpers::MethodData<void(int)>(14, 6, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 13 },
        }}),
        // Method 'setFunctionColor'
        QtMocHelpers::MethodData<void(int, const QColor &)>(15, 6, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 13 }, { 0x80000000 | 16, 17 },
        }}),
        // Method 'updateFunction'
        QtMocHelpers::MethodData<void(int, const QString &)>(18, 6, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 13 }, { QMetaType::QString, 11 },
        }}),
        // Method 'zoomIn'
        QtMocHelpers::MethodData<void()>(19, 6, QMC::AccessPublic, QMetaType::Void),
        // Method 'zoomOut'
        QtMocHelpers::MethodData<void()>(20, 6, QMC::AccessPublic, QMetaType::Void),
        // Method 'pan'
        QtMocHelpers::MethodData<void(qreal, qreal)>(21, 6, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QReal, 22 }, { QMetaType::QReal, 23 },
        }}),
        // Method 'resetView'
        QtMocHelpers::MethodData<void()>(24, 6, QMC::AccessPublic, QMetaType::Void),
        // Method 'resample'
        QtMocHelpers::MethodData<void()>(25, 6, QMC::AccessPublic, QMetaType::Void),
    };
    QtMocHelpers::UintData qt_properties {
        // property 'functions'
        QtMocHelpers::PropertyData<QVariantList>(26, 0x80000000 | 27, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'sampledData'
        QtMocHelpers::PropertyData<QVariantList>(28, 0x80000000 | 27, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 1),
        // property 'xMin'
        QtMocHelpers::PropertyData<qreal>(29, QMetaType::QReal, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 2),
        // property 'xMax'
        QtMocHelpers::PropertyData<qreal>(30, QMetaType::QReal, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 2),
        // property 'yMin'
        QtMocHelpers::PropertyData<qreal>(31, QMetaType::QReal, QMC::DefaultPropertyFlags, 2),
        // property 'yMax'
        QtMocHelpers::PropertyData<qreal>(32, QMetaType::QReal, QMC::DefaultPropertyFlags, 2),
        // property 'sampleCount'
        QtMocHelpers::PropertyData<int>(33, QMetaType::Int, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 3),
    };
    QtMocHelpers::UintData qt_enums {
    };
    QtMocHelpers::UintData qt_constructors {};
    QtMocHelpers::ClassInfos qt_classinfo({
            {    1,    2 },
            {    3,    4 },
    });
    return QtMocHelpers::metaObjectData<GraphViewModel, void>(QMC::MetaObjectFlag{}, qt_stringData,
            qt_methods, qt_properties, qt_enums, qt_constructors, qt_classinfo);
}
Q_CONSTINIT const QMetaObject calculator::viewmodels::GraphViewModel::staticMetaObject = { {
    QMetaObject::SuperData::link<QObject::staticMetaObject>(),
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN10calculator10viewmodels14GraphViewModelE_t>.stringdata,
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN10calculator10viewmodels14GraphViewModelE_t>.data,
    qt_static_metacall,
    nullptr,
    qt_staticMetaObjectRelocatingContent<qt_meta_tag_ZN10calculator10viewmodels14GraphViewModelE_t>.metaTypes,
    nullptr
} };

void calculator::viewmodels::GraphViewModel::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    auto *_t = static_cast<GraphViewModel *>(_o);
    if (_c == QMetaObject::InvokeMetaMethod) {
        switch (_id) {
        case 0: _t->functionsChanged(); break;
        case 1: _t->sampledDataChanged(); break;
        case 2: _t->viewportChanged(); break;
        case 3: _t->sampleCountChanged(); break;
        case 4: { int _r = _t->addFunction((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])));
            if (_a[0]) *reinterpret_cast<int*>(_a[0]) = std::move(_r); }  break;
        case 5: _t->removeFunction((*reinterpret_cast<std::add_pointer_t<int>>(_a[1]))); break;
        case 6: _t->toggleFunction((*reinterpret_cast<std::add_pointer_t<int>>(_a[1]))); break;
        case 7: _t->setFunctionColor((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QColor>>(_a[2]))); break;
        case 8: _t->updateFunction((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2]))); break;
        case 9: _t->zoomIn(); break;
        case 10: _t->zoomOut(); break;
        case 11: _t->pan((*reinterpret_cast<std::add_pointer_t<qreal>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<qreal>>(_a[2]))); break;
        case 12: _t->resetView(); break;
        case 13: _t->resample(); break;
        default: ;
        }
    }
    if (_c == QMetaObject::IndexOfMethod) {
        if (QtMocHelpers::indexOfMethod<void (GraphViewModel::*)()>(_a, &GraphViewModel::functionsChanged, 0))
            return;
        if (QtMocHelpers::indexOfMethod<void (GraphViewModel::*)()>(_a, &GraphViewModel::sampledDataChanged, 1))
            return;
        if (QtMocHelpers::indexOfMethod<void (GraphViewModel::*)()>(_a, &GraphViewModel::viewportChanged, 2))
            return;
        if (QtMocHelpers::indexOfMethod<void (GraphViewModel::*)()>(_a, &GraphViewModel::sampleCountChanged, 3))
            return;
    }
    if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast<QVariantList*>(_v) = _t->functionsV(); break;
        case 1: *reinterpret_cast<QVariantList*>(_v) = _t->sampledData(); break;
        case 2: *reinterpret_cast<qreal*>(_v) = _t->xMin(); break;
        case 3: *reinterpret_cast<qreal*>(_v) = _t->xMax(); break;
        case 4: *reinterpret_cast<qreal*>(_v) = _t->yMin(); break;
        case 5: *reinterpret_cast<qreal*>(_v) = _t->yMax(); break;
        case 6: *reinterpret_cast<int*>(_v) = _t->sampleCount(); break;
        default: break;
        }
    }
    if (_c == QMetaObject::WriteProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 2: _t->setXMin(*reinterpret_cast<qreal*>(_v)); break;
        case 3: _t->setXMax(*reinterpret_cast<qreal*>(_v)); break;
        case 6: _t->setSampleCount(*reinterpret_cast<int*>(_v)); break;
        default: break;
        }
    }
}

const QMetaObject *calculator::viewmodels::GraphViewModel::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->dynamicMetaObject() : &staticMetaObject;
}

void *calculator::viewmodels::GraphViewModel::qt_metacast(const char *_clname)
{
    if (!_clname) return nullptr;
    if (!strcmp(_clname, qt_staticMetaObjectStaticContent<qt_meta_tag_ZN10calculator10viewmodels14GraphViewModelE_t>.strings))
        return static_cast<void*>(this);
    return QObject::qt_metacast(_clname);
}

int calculator::viewmodels::GraphViewModel::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 14)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 14;
    }
    if (_c == QMetaObject::RegisterMethodArgumentMetaType) {
        if (_id < 14)
            *reinterpret_cast<QMetaType *>(_a[0]) = QMetaType();
        _id -= 14;
    }
    if (_c == QMetaObject::ReadProperty || _c == QMetaObject::WriteProperty
            || _c == QMetaObject::ResetProperty || _c == QMetaObject::BindableProperty
            || _c == QMetaObject::RegisterPropertyMetaType) {
        qt_static_metacall(this, _c, _id, _a);
        _id -= 7;
    }
    return _id;
}

// SIGNAL 0
void calculator::viewmodels::GraphViewModel::functionsChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 0, nullptr);
}

// SIGNAL 1
void calculator::viewmodels::GraphViewModel::sampledDataChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 1, nullptr);
}

// SIGNAL 2
void calculator::viewmodels::GraphViewModel::viewportChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 2, nullptr);
}

// SIGNAL 3
void calculator::viewmodels::GraphViewModel::sampleCountChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 3, nullptr);
}
QT_WARNING_POP
