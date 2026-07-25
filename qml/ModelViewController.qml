import QtQuick

// Active instance + incoming loader pattern for smooth nested menu transitions.
// Two Loaders ping-pong between active and incoming roles on each navigation event.
Rectangle {
    id: root
    color: "#ffffff"
    radius: 6
    clip: true

    property int __activeIndex: 0

    function getDetailViewSource(actionId) {
        switch (actionId) {
        case "action.settings":
        case "action.spotify":
        case "action.settings.abc":
            return "MenuView.qml"
        case "action.nowPlaying":
            return "NowPlayingView.qml"
        case "action.about":
            return "AboutView.qml"
        case "action.settings.display":
        case "action.settings.sound":
        case "action.settings.storage":
        case "action.settings.datetime":
            return "SettingsView.qml"
        default:
            return "GenericDetailView.qml"
        }
    }

    Rectangle {
        id: statusBar
        width: parent.width
        height: 24
        z: 10

        gradient: Gradient {
            GradientStop { position: 0.0; color: "#eef2f7" }
            GradientStop { position: 0.45; color: "#d8dee7" }
            GradientStop { position: 0.50; color: "#c0c7d3" }
            GradientStop { position: 1.0; color: "#b3bac6" }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: "#7e8896"
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: (typeof platformService !== "undefined" && platformService.currentTimeText) ? platformService.currentTimeText : ""
            color: "#222222"
            font.family: "Helvetica, Arial, sans-serif"
            font.pixelSize: 10
            font.bold: true
        }

        Text {
            anchors.centerIn: parent
            text: navigationController.currentMenuTitle || "iPod"
            color: "#111111"
            font.family: "Helvetica, Arial, sans-serif"
            font.pixelSize: 12
            font.bold: true
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Text {
                text: "▶"
                color: "#1663cc"
                font.pixelSize: 9
                anchors.verticalCenter: parent.verticalCenter
            }

            Rectangle {
                width: 18
                height: 9
                radius: 1.5
                color: "transparent"
                border.color: "#4a525d"
                border.width: 1
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 1
                    width: parent.width * 0.75
                    color: "#27ae60"
                    radius: 1
                }

                Rectangle {
                    anchors.left: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 2
                    height: 4
                    color: "#4a525d"
                }
            }
        }
    }

    Item {
        id: contentArea
        anchors.top: statusBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        // --- Active / incoming loaders (ping-pong) ---
        Loader {
            id: loaderA
            width: parent.width
            height: parent.height
            source: "MenuView.qml"
            visible: true
            x: 0

            property bool _anim: false
            Behavior on x {
                enabled: loaderA._anim
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }
        }

        Loader {
            id: loaderB
            width: parent.width
            height: parent.height
            visible: false
            x: 0

            property bool _anim: false
            Behavior on x {
                enabled: loaderB._anim
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }
        }
    }

    // Deferred animation start — separates the off-screen position setup
    // (no animation) from the slide-in/slide-out (triggers Behavior).
    Timer {
        id: animTimer
        interval: 0
        repeat: false
        property Item outItem
        property Item inItem
        property int dir

        onTriggered: {
            outItem._anim = true
            inItem._anim = true
            outItem.x = dir === 1 ? -contentArea.width : contentArea.width
            inItem.x = 0
            swapTimer.start()
        }
    }

    // Swap roles after the animation finishes.
    Timer {
        id: swapTimer
        interval: 260
        repeat: false
        onTriggered: {
            var oldActive = __activeIndex === 0 ? loaderA : loaderB
            var newActive = __activeIndex === 0 ? loaderB : loaderA
            oldActive.visible = false
            oldActive.x = 0
            oldActive.source = ""
            newActive._anim = false
            __activeIndex = __activeIndex === 0 ? 1 : 0
        }
    }

    // Kick off the transition when the navigation action changes.
    function startTransition(targetActionId, direction) {
        var incoming = __activeIndex === 0 ? loaderB : loaderA
        var active = __activeIndex === 0 ? loaderA : loaderB

        // Set up incoming off-screen (no animation — _anim is false).
        incoming._anim = false
        incoming.x = direction === 1 ? contentArea.width : -contentArea.width
        incoming.source = targetActionId ? getDetailViewSource(targetActionId) : "MenuView.qml"
        incoming.visible = true

        // Schedule the animation on the next frame.
        animTimer.outItem = active
        animTimer.inItem = incoming
        animTimer.dir = direction
        animTimer.start()
    }

    Connections {
        target: navigationController

        function onCurrentActionIdChanged() {
            if (navigationController.currentActionId) {
                startTransition(navigationController.currentActionId, navigationController.navigationDirection)
            }
        }

        function onDetailViewActiveChanged() {
            if (!navigationController.detailViewActive && !navigationController.currentActionId) {
                startTransition("", -1)
            }
        }
    }
}