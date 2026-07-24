import QtQuick

Item {
    id: libraryRoot

    // --- 1. STYLIZED TEXT (WITH OPTIONAL MARQUEE) ---
    component StylizedText: Item {
        id: textRoot
        clip: true

        property string text: ""
        property color color: "#000000"
        property font font
        property bool enableMarquee: false
        property int horizontalAlignment: Text.AlignLeft

        Text {
            id: internalText
            text: textRoot.text
            color: textRoot.color
            font: textRoot.font
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: textRoot.horizontalAlignment
            width: textRoot.enableMarquee ? implicitWidth : parent.width
            elide: textRoot.enableMarquee ? Text.ElideNone : Text.ElideRight

            // Marquee animation for long text items
            SequentialAnimation on x {
                running: textRoot.enableMarquee && internalText.implicitWidth > textRoot.width
                loops: Animation.Infinite
                alwaysRunToEnd: false

                PauseAnimation { duration: 1200 }
                NumberAnimation {
                    to: -(internalText.implicitWidth - textRoot.width)
                    duration: Math.max(1000, (internalText.implicitWidth - textRoot.width) * 30)
                    easing.type: Easing.Linear
                }
                PauseAnimation { duration: 1200 }
                NumberAnimation {
                    to: 0
                    duration: 800
                    easing.type: Easing.InOutQuad
                }
            }

            onTextChanged: { x = 0 }
        }
    }

    // --- 2. DATE / TIME HIGHLIGHT SEGMENT ---
    component DateSegment: Rectangle {
        id: segmentRoot
        property string textValue: "00"
        property bool isSelected: false

        implicitWidth: segText.implicitWidth + 14
        implicitHeight: 24
        radius: 4
        color: isSelected ? "#2f8cf5" : "transparent"

        // iPod blue highlight gradient
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: segmentRoot.isSelected
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#5bb2ff" }
                GradientStop { position: 0.15; color: "#2f8cf5" }
                GradientStop { position: 0.85; color: "#1160ce" }
                GradientStop { position: 1.0; color: "#0a4bad" }
            }
        }

        Text {
            id: segText
            anchors.centerIn: parent
            text: segmentRoot.textValue
            color: segmentRoot.isSelected ? "#ffffff" : "#0f172a"
            font.family: "Helvetica, Arial, sans-serif"
            font.pixelSize: 12
            font.bold: true
        }
    }

    // --- 3. STANDARD UI DIVIDER ---
    component Divider: Rectangle {
        width: parent.width
        height: 1
        color: "#e2e8f0"
    }

    // --- 4. REUSABLE SETTINGS HEADER ---
    component SettingHeader: Column {
        property string icon: "⚙️"
        property string title: "Settings"

        width: parent.width
        spacing: 8

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: icon
            font.pixelSize: 32
        }

        StylizedText {
            width: parent.width
            height: 20
            text: title
            color: "#0f172a"
            font.family: "Helvetica, Arial, sans-serif"
            font.pixelSize: 13
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }

        Divider {}
    }
}