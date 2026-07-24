#pragma once

#include "platform/PlatformService.h"

#include <QDateTime>
#include <QTimer>

class LinuxPlatformService : public PlatformService
{
    Q_OBJECT

public:
    explicit LinuxPlatformService(QObject* parent = nullptr)
        : PlatformService(parent)
        , m_timer(new QTimer(this))
    {
        connect(m_timer, &QTimer::timeout, this, &LinuxPlatformService::refresh);
        m_timer->start(1000);
        refresh();
    }

    QString currentTimeText() const override { return m_currentTimeText; }
    QString currentDateText() const override { return m_currentDateText; }

private slots:
    void refresh()
    {
        const QDateTime now = QDateTime::currentDateTime();
        const QString timeText = now.toString(QStringLiteral("hh:mm"));
        const QString dateText = now.toString(QStringLiteral("ddd dd MMM"));

        if (m_currentTimeText != timeText) {
            m_currentTimeText = timeText;
            emit currentTimeTextChanged();
        }

        if (m_currentDateText != dateText) {
            m_currentDateText = dateText;
            emit currentDateTextChanged();
        }
    }

private:
    QTimer* m_timer;
    QString m_currentTimeText;
    QString m_currentDateText;
};
