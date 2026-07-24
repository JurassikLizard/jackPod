import QtQuick

Rectangle {
    id: root
    color: "#ffffff"

    ListModel {
        id: aboutModel
        ListElement { key: "Name"; value: "jACK iPod" }
        ListElement { key: "Songs"; value: "1,420" }
        ListElement { key: "Capacity"; value: "160 GB" }
        ListElement { key: "Available"; value: "128 GB" }
        ListElement { key: "Version"; value: "2.0.4 PC" }
        ListElement { key: "Serial Num"; value: "8K041920X" }
        ListElement { key: "Format"; value: "Windows" }
    }

    ListView {
        anchors.fill: parent
        model: aboutModel
        interactive: false

        delegate: Rectangle {
            width: parent.width
            height: 22
            color: index % 2 === 0 ? "#ffffff" : "#f5f7fa"

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: "#eceef2"
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: key
                color: "#000000"
                font.family: "Helvetica, Arial, sans-serif"
                font.pixelSize: 11
                font.bold: true
            }

            Components.StylizedText {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 120
                height: parent.height
                text: value
                color: "#555555"
                font.family: "Helvetica, Arial, sans-serif"
                font.pixelSize: 11
            }
        }
    }
}