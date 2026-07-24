import QtQuick

Rectangle {
    id: root
    color: "#ffffff"

    Column {
        anchors.centerIn: parent
        width: parent.width - 32
        spacing: 10

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "🎧"
            font.pixelSize: 36
        }

        Components.StylizedText {
            width: parent.width
            height: 20
            text: navigationController.currentMenuTitle || "Detail View"
            color: "#1e293b"
            font.family: "Helvetica, Arial, sans-serif"
            font.pixelSize: 13
            font.bold: true
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "This feature screen is ready for integration."
            color: "#64748b"
            font.family: "Helvetica, Arial, sans-serif"
            font.pixelSize: 10
            wrapMode: Text.WordWrap
        }
    }
}