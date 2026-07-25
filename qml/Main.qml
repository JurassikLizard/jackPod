import QtQuick
import QtQuick.Window

Window {
    id: root
    visible: true
    width: 360
    height: 270
    minimumWidth: width
    maximumWidth: width
    minimumHeight: height
    maximumHeight: height
    title: "iPod Classic"

    FocusScope {
        anchors.fill: parent
        focus: true

        Keys.onUpPressed: inputController.triggerMenuButton()
        Keys.onDownPressed: inputController.triggerPlayPauseButton()
        Keys.onLeftPressed: inputController.triggerBackwardButton()
        Keys.onRightPressed: inputController.triggerForwardButton()
        Keys.onEscapePressed: inputController.triggerMenuButton()
        Keys.onSpacePressed: inputController.triggerSelect()
        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                inputController.triggerRotateClockwise();
                event.accepted = true;
            } else if (event.key === Qt.Key_Shift) {
                inputController.triggerRotateCounterClockwise();
                event.accepted = true;
            }
        }

        ModelViewController {
            anchors.fill: parent
        }
    }
}