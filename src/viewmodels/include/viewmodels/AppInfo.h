#ifndef CALCULATOR_APPINFO_H
#define CALCULATOR_APPINFO_H

#include <QObject>
#include <QString>
#include <QtQml/qqmlregistration.h>

namespace calculator::viewmodels {

/**
 * @brief Singleton exposing platform info to QML.
 *
 * Properties:
 *   - isMobile: true on Android/iOS
 *   - dp:       density-independent pixel ratio (Screen.width / 360)
 *   - platform: "android", "ios", "linux", "windows", "macos", "unknown"
 *
 * Register with:
 *   qmlRegisterSingletonInstance<AppInfo>("Calculator", 1, 0, "AppInfo", AppInfo::instance());
 */
class AppInfo : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool isMobile READ isMobile CONSTANT)
    Q_PROPERTY(qreal dp READ dp NOTIFY dpChanged)
    Q_PROPERTY(QString platform READ platform CONSTANT)

public:
    static AppInfo* instance();

    bool isMobile() const noexcept;
    qreal dp() const noexcept;
    QString platform() const noexcept;

    /// Called from main.cpp after QGuiApplication is created
    void setDp(qreal dp);

signals:
    void dpChanged();

private:
    explicit AppInfo(QObject* parent = nullptr);
    static AppInfo* s_instance;

    qreal m_dp = 1.0;
    QString m_platform;
    bool m_isMobile = false;
};

} // namespace calculator::viewmodels

#endif // CALCULATOR_APPINFO_H