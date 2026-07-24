#pragma once
#include <QObject>

// Abstract input surface. Keyboard calls these trigger*() slots today;
// the click wheel driver will call the exact same slots later, so
// Navigation/UI never need to know which input source is active.
class InputController : public QObject {
    Q_OBJECT
public:
    explicit InputController(QObject* parent = nullptr);

public slots:
    void triggerRotateClockwise();
    void triggerRotateCounterClockwise();
    void triggerMenuButton();
    void triggerForwardButton();
    void triggerBackwardButton();
    void triggerPlayPauseButton();
    void triggerSelect();

signals:
    void rotateClockwise();
    void rotateCounterClockwise();
    void menuButton();
    void forwardButton();
    void backwardButton();
    void playPauseButton();
    void select();

    
};