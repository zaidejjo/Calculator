/****************************************************************************
** Generated QML type registration code
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include <QtQml/qqml.h>
#include <QtQml/qqmlmoduleregistration.h>

#if __has_include(<AppInfo.h>)
#  include <AppInfo.h>
#endif
#if __has_include(<CalculatorViewModel.h>)
#  include <CalculatorViewModel.h>
#endif
#if __has_include(<GraphViewModel.h>)
#  include <GraphViewModel.h>
#endif
#if __has_include(<HistoryViewModel.h>)
#  include <HistoryViewModel.h>
#endif


#if !defined(QT_STATIC)
#define Q_QMLTYPE_EXPORT Q_DECL_EXPORT
#else
#define Q_QMLTYPE_EXPORT
#endif
Q_QMLTYPE_EXPORT void qml_register_types_Calculator()
{
    QT_WARNING_PUSH QT_WARNING_DISABLE_DEPRECATED
    QMetaType::fromType<QAbstractItemModel *>().id();
    qmlRegisterEnum<QAbstractItemModel::LayoutChangeHint>("QAbstractItemModel::LayoutChangeHint");
    qmlRegisterEnum<QAbstractItemModel::CheckIndexOption>("QAbstractItemModel::CheckIndexOption");
    QMetaType::fromType<QAbstractListModel *>().id();
    qmlRegisterTypesAndRevisions<calculator::viewmodels::AppInfo>("Calculator", 1);
    qmlRegisterTypesAndRevisions<calculator::viewmodels::CalculatorViewModel>("Calculator", 1);
    qmlRegisterTypesAndRevisions<calculator::viewmodels::GraphViewModel>("Calculator", 1);
    qmlRegisterTypesAndRevisions<calculator::viewmodels::HistoryViewModel>("Calculator", 1);
    QT_WARNING_POP
    qmlRegisterModule("Calculator", 1, 0);
}

static const QQmlModuleRegistration calculatorRegistration("Calculator", qml_register_types_Calculator);
