#pragma once
#include <QString>

// Interface every leaf menu action invokes through. Swap the console
// implementation out for real Spotify/Settings logic later — nothing
// above this layer needs to change.
class ActionStub {
public:
    virtual ~ActionStub() = default;
    virtual void invoke(const QString& actionId) = 0;
};

class ConsoleActionStub : public ActionStub {
public:
    void invoke(const QString& actionId) override;
};