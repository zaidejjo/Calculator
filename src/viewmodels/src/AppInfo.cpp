#include "viewmodels/AppInfo.h"

namespace calculator::viewmodels {

AppInfo* AppInfo::s_instance = nullptr;

AppInfo* AppInfo::instance()
{
    if (!s_instance) {
        s_instance = new AppInfo();
    }
    return s_instance;
}

AppInfo::AppInfo(QObject* parent)
    : QObject(parent)
{
#if defined(Q_OS_ANDROID) || defined(Q_OS_IOS)
    m_isMobile = true;
#endif

#if defined(Q_OS_ANDROID)
    m_platform = QStringLiteral("android");
#elif defined(Q_OS_IOS)
    m_platform = QStringLiteral("ios");
#elif defined(Q_OS_LINUX)
    m_platform = QStringLiteral("linux");
#elif defined(Q_OS_WINDOWS)
    m_platform = QStringLiteral("windows");
#elif defined(Q_OS_MACOS)
    m_platform = QStringLiteral("macos");
#else
    m_platform = QStringLiteral("unknown");
#endif
}

bool AppInfo::isMobile() const noexcept
{
    return m_isMobile;
}

qreal AppInfo::dp() const noexcept
{
    return m_dp;
}

QString AppInfo::platform() const noexcept
{
    return m_platform;
}

void AppInfo::setDp(qreal dp)
{
    if (qFuzzyCompare(m_dp, dp))
        return;
    m_dp = dp;
    emit dpChanged();
}

} // namespace calculator::viewmodels