import QtQuick

Item {
    id: root
    property string text: ""
    property color color: "#000000"
    property font font
    property bool enableMarquee: true

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight
    clip: true

    Text {
        id: label
        text: root.text
        color: root.color
        font: root.font
        anchors.verticalCenter: parent.verticalCenter
        x: 0

        SequentialAnimation on x {
            running: root.enableMarquee && (label.implicitWidth > root.width) && root.width > 0
            loops: Animation.Infinite

            PauseAnimation { duration: 1200 }
            NumberAnimation {
                to: -(label.implicitWidth - root.width + 12)
                duration: Math.max(1000, (label.implicitWidth - root.width) * 30)
                easing.type: Easing.Linear
            }
            PauseAnimation { duration: 1200 }
            NumberAnimation {
                to: 0
                duration: 400
                easing.type: Easing.OutCubic
            }
        }
    }
}