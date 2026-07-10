#ifndef CALCULATOR_APPINFO_H
#define CALCULATOR_APPINFO_H

#include <QObject>
#include <QString>
#include <QQmlEngine>
#include <QJSEngine>
#include <QtQml/qqmlregistration.h>

namespace calculator::viewmodels {

class AppInfo : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool isMobile READ isMobile CONSTANT)
    Q_PROPERTY(qreal dp READ dp NOTIFY dpChanged)
    Q_PROPERTY(QString platform READ platform CONSTANT)

public:
    // انقل الـ Constructor إلى الـ public واجعله يمتلك قيمة افتراضية ليتوافق مع نظام التسجيل
    explicit AppInfo(QObject* parent = nullptr);

    static AppInfo* instance();
    static AppInfo* create(QQmlEngine *qmlEngine, QJSEngine *jsEngine) { return instance(); }

    bool isMobile() const noexcept;
    qreal dp() const noexcept;
    QString platform() const noexcept;

    void setDp(qreal dp);

signals:
    void dpChanged();

private:
    static AppInfo* s_instance;

    qreal m_dp = 1.0;
    QString m_platform;
    bool m_isMobile = false;
};

} // namespace calculator::viewmodels

#endif // CALCULATOR_APPINFO_H
