import QtQuick

Rectangle {
    id: root
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#ffffff" }
        GradientStop { position: 1.0; color: "#eef2f7" }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Row {
            width: parent.width
            height: 110
            spacing: 12

            Rectangle {
                width: 100
                height: 100
                radius: 2
                color: "#1e293b"
                border.color: "#cbd5e1"
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "🎵"
                    font.pixelSize: 40
                }
            }

            Column {
                width: parent.width - 112
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Components.StylizedText {
                    width: parent.width
                    height: 18
                    text: "Classic Track - Extended Master Recording"
                    color: "#000000"
                    font.family: "Helvetica, Arial, sans-serif"
                    font.pixelSize: 13
                    font.bold: true
                }

                Components.StylizedText {
                    width: parent.width
                    height: 16
                    text: "jACK Audio System"
                    color: "#475569"
                    font.family: "Helvetica, Arial, sans-serif"
                    font.pixelSize: 11
                }

                Components.StylizedText {
                    width: parent.width
                    height: 14
                    text: "iPod Retro Experience Special Edition"
                    color: "#64748b"
                    font.family: "Helvetica, Arial, sans-serif"
                    font.pixelSize: 10
                }
            }
        }

        // Progress Bar and Timestamps
        Column {
            width: parent.width
            spacing: 4

            // Outer Track Frame (Rounded Capsule)
            Rectangle {
                id: barTrack
                width: parent.width
                height: 10
                radius: 5
                border.color: "#8a99ad"
                border.width: 1

                // Smooth Light Silver Channel
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#b8c4d1" }
                    GradientStop { position: 0.25; color: "#f0f4f8" }
                    GradientStop { position: 0.50; color: "#ffffff" }
                    GradientStop { position: 0.75; color: "#e2e8f0" }
                    GradientStop { position: 1.0; color: "#aebbc9" }
                }

                // Active Blue Progress Fill (Independent Capsule)
                Rectangle {
                    id: progressFill
                    width: Math.max(10, parent.width * 0.65) // Ensure minimum capsule width
                    height: parent.height
                    radius: 5 // Naturally rounds both left and right edges
                    border.color: "#124a91"
                    border.width: 1

                    // Light & Vibrant Aqua Blue Gradient
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#3fa0ff" }
                        GradientStop { position: 0.22; color: "#1d82f5" }
                        GradientStop { position: 0.50; color: "#b0dcff" } // Soft central specular sheen
                        GradientStop { position: 0.78; color: "#1870d6" }
                        GradientStop { position: 1.0; color: "#0e3a80" }
                    }

                    // Micro-Texture Overlay (Confined to flat region so square edges never bleed)
                    Item {
                        anchors.fill: parent
                        anchors.leftMargin: 4
                        anchors.rightMargin: 4
                        clip: true

                        Row {
                            anchors.fill: parent
                            spacing: 0

                            Repeater {
                                model: Math.max(0, Math.ceil(parent.width / 8))
                                Rectangle {
                                    width: 8
                                    height: parent.height

                                    gradient: Gradient {
                                        orientation: Gradient.Horizontal
                                        GradientStop { position: 0.0; color: "#1affffff" }
                                        GradientStop { position: 0.5; color: "#00ffffff" }
                                        GradientStop { position: 1.0; color: "#063791ab" }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Timestamps
            Item {
                width: parent.width
                height: 14

                Text {
                    anchors.left: parent.left
                    text: "2:07"
                    color: "#1e293b"
                    font.family: "Helvetica, Arial, sans-serif"
                    font.pixelSize: 10
                    font.bold: true
                }

                Text {
                    anchors.right: parent.right
                    text: "-1:26"
                    color: "#1e293b"
                    font.family: "Helvetica, Arial, sans-serif"
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }
    }
}