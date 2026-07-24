import QtQuick

Rectangle {
    id: root
    color: "#ffffff"
    radius: 6
    clip: true

    // Main container for the iPod-style menu experience.
    readonly property bool isSplitScreen: !navigationController.detailViewActive && navigationController.currentMenuTitle === "iPod"
    readonly property real viewSlideOffset: width * 0.06
    property bool menuTransitionActive: false
    property bool hasSeenInitialMenuTitle: false

    function beginMenuTransition() {
        menuTransitionActive = true
        transitionTimer.restart()
    }

    // Return the current highlighted item title for external use.
    function getHighlightedName() {
        if (listView.currentItem && listView.currentItem.itemTitle) {
            return listView.currentItem.itemTitle
        }
        return ""
    }

    // Map each action to its corresponding detail view component.
    function getDetailViewSource(actionId) {
        switch (actionId) {
        // Submenu views — these display the item list for a sub-menu.
        case "action.settings":
        case "action.spotify":
            return "SubmenuView.qml"
        // Leaf views — invoked by clicking an action item.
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

    Timer {
        id: transitionTimer
        interval: 240
        repeat: false
        onTriggered: menuTransitionActive = false
    }

    Connections {
        target: navigationController
        function onCurrentMenuTitleChanged() {
            if (!root.hasSeenInitialMenuTitle) {
                root.hasSeenInitialMenuTitle = true
                return
            }
            if (!navigationController.detailViewActive) {
                root.beginMenuTransition()
            }
        }
    }

    // --- 1. STATUS BAR ---
    // Top status bar with time, title, and playback indicators.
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

    // --- 2. MAIN CONTENT AREA ---
    // The main body containing the menu list and the active detail view.
    Item {
        id: mainArea
        anchors.top: statusBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        // --- A. MENU LIST PANE ---
        // The left-side list of menu items that slides as the detail view opens.
        Item {
            id: listPane
            width: parent.width
            height: parent.height
            x: navigationController.detailViewActive ? -root.viewSlideOffset : (root.menuTransitionActive ? -root.viewSlideOffset : 0)
            opacity: navigationController.detailViewActive || root.menuTransitionActive ? 0.75 : 1.0
            visible: true

            Behavior on x {
                NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
            }

            Behavior on opacity {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }

            // Scrollable menu list driven by the navigation controller model.
            ListView {
                id: listView
                anchors.fill: parent
                anchors.rightMargin: scrollTrack.visible ? 6 : 0
                model: navigationController.currentItems
                currentIndex: navigationController.highlightedIndex
                interactive: false
                clip: true

                // Each row displays a single menu entry and highlights the current selection.
                delegate: Rectangle {
                    id: delegateRow
                    width: listView.width
                    height: 23
                    color: index === navigationController.highlightedIndex ? "transparent" : "#ffffff"

                    // Resolve the display name from either a simple string or an object payload.
                    property string itemTitle: {
                        if (typeof name !== "undefined") return name;
                        if (typeof modelData !== "undefined") {
                            return typeof modelData === "string" ? modelData : (modelData.name || "");
                        }
                        return "";
                    }

                    // Determine whether this item opens a submenu or leaf view.
                    property bool itemSubmenu: {
                        if (typeof hasChildren !== "undefined") return hasChildren;
                        if (typeof modelData !== "undefined" && modelData.hasChildren !== undefined) return modelData.hasChildren;
                        return false;
                    }

                    // Selected row uses a soft blue gradient inspired by the classic iPod UI.
                    Rectangle {
                        anchors.fill: parent
                        visible: index === navigationController.highlightedIndex
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#98d8ff" }
                            GradientStop { position: 0.2; color: "#4fb7ff" }
                            GradientStop { position: 0.5; color: "#3ba0e9" }
                            GradientStop { position: 0.65; color: "#208ce8" }
                            GradientStop { position: 1.0; color: "#2376db" }
                        }

                        Rectangle {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: 1
                            color: "#dff5ff"
                            opacity: 0.85
                        }
                    }

                    // Divider line between rows when the item is not highlighted.
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: "#e2e2e2"
                        visible: index !== navigationController.highlightedIndex
                    }

                    // Menu label and optional marquee effect for the active row.
                    Components.StylizedText {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 24
                        height: parent.height
                        text: delegateRow.itemTitle
                        color: index === navigationController.highlightedIndex ? "#ffffff" : "#000000"
                        font.family: "Helvetica, Arial, sans-serif"
                        font.pixelSize: 11
                        font.bold: true
                        enableMarquee: index === navigationController.highlightedIndex
                    }

                    // Trailing indicator such as submenu arrow or shuffle icon.
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: delegateRow.itemTitle === "Shuffle Songs" ? "🔀" : (delegateRow.itemSubmenu ? "›" : "")
                        color: index === navigationController.highlightedIndex ? "#ffffff" : (delegateRow.itemTitle === "Shuffle Songs" ? "#27ae60" : "#666666")
                        font.pixelSize: delegateRow.itemTitle === "Shuffle Songs" ? 10 : 15
                        font.bold: true
                    }
                }
            }

            // Vertical scrollbar shown when the menu list exceeds the visible height.
            Rectangle {
                id: scrollTrack
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 5
                color: "#e2e8f0"
                visible: listView.count > 0 && (listView.count * 23) > listView.height

                Rectangle {
                    width: parent.width
                    height: Math.max(12, parent.height * (listView.height / Math.max(1, listView.count * 23)))
                    y: (parent.height - height) * (listView.currentIndex / Math.max(1, listView.count - 1))
                    radius: 2.5
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#94a3b8" }
                        GradientStop { position: 1.0; color: "#64748b" }
                    }
                }
            }
        }

        // --- B. DYNAMIC DETAIL VIEW LOADER ---
        // Loads the appropriate leaf or detail component based on the current action.
        Loader {
            id: detailLoader
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width
            x: navigationController.detailViewActive ? 0 : parent.width
            opacity: navigationController.detailViewActive ? 1.0 : 0.0
            visible: x < parent.width + 1 || navigationController.detailViewActive
            source: navigationController.detailViewActive ? root.getDetailViewSource(navigationController.currentActionId) : ""

            Behavior on x {
                NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
            }

            Behavior on opacity {
                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
            }
        }
    }
}