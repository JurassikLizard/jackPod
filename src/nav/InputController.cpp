#include "InputController.h"

InputController::InputController(QObject* parent) : QObject(parent) {}

void InputController::triggerRotateClockwise()       { emit rotateClockwise(); }
void InputController::triggerRotateCounterClockwise() { emit rotateCounterClockwise(); }
void InputController::triggerMenuButton()             { emit menuButton(); }
void InputController::triggerForwardButton()          { emit forwardButton(); }
void InputController::triggerBackwardButton()         { emit backwardButton(); }
void InputController::triggerPlayPauseButton()        { emit playPauseButton(); }
void InputController::triggerSelect()                 { emit select(); }

// Legacy aliases removed.