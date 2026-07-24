#include "ActionStub.h"
#include <QDebug>

void ConsoleActionStub::invoke(const QString& actionId)
{
    qDebug() << "[ActionStub] invoke:" << actionId;
}