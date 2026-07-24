#pragma once

#include <QObject>
#include <QString>

class PlatformService : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString currentTimeText READ currentTimeText NOTIFY currentTimeTextChanged)
    Q_PROPERTY(QString currentDateText READ currentDateText NOTIFY currentDateTextChanged)

public:
    explicit PlatformService(QObject* parent = nullptr)
        : QObject(parent)
    {
    }

    virtual ~PlatformService() = default;

    virtual QString currentTimeText() const = 0;
    virtual QString currentDateText() const = 0;

signals:
    void currentTimeTextChanged();
    void currentDateTextChanged();
};
