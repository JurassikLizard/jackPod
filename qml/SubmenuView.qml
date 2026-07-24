import QtQuick

// Full-width menu list displayed when the user navigates into a submenu.
// Loaded by MenuView's detailLoader, sliding in from the right just like
// any other detail view (NowPlaying, Settings, etc.). The user navigates
// the list via the clickwheel — the C++ NavigationController handles all
// input and exposes currentItems/highlightedIndex as data properties.
Rectangle {
    id: root
    color: "#ffffff"

    ListView {
        id: listView
        anchors.fill: parent
        anchors.rightMargin: scrollTrack.visible ? 6 : 0
        model: navigationController.currentItems
        currentIndex: navigationController.highlightedIndex
        interactive: false
        clip: true

        delegate: Rectangle {
            id: delegateRow
            width: listView.width
            height: 23
            color: index === navigationController.highlightedIndex ? "transparent" : "#ffffff"

            property string itemTitle: {
                if (typeof name !== "undefined") return name;
                if (typeof modelData !== "undefined") {
                    return typeof modelData === "string" ? modelData : (modelData.name || "");
                }
                return "";
            }

            property bool itemSubmenu: {
                if (typeof hasChildren !== "undefined") return hasChildren;
                if (typeof modelData !== "undefined" && modelData.hasChildren !== undefined) return modelData.hasChildren;
                return false;
            }

            // iPod-style blue gradient highlight for the selected row.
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

            // Row divider.
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: "#e2e2e2"
                visible: index !== navigationController.highlightedIndex
            }

            // Menu label with automatic marquee for long names.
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

            // Trailing submenu arrow indicator.
            Text {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: delegateRow.itemSubmenu ? "›" : ""
                color: index === navigationController.highlightedIndex ? "#ffffff" : "#666666"
                font.pixelSize: 15
                font.bold: true
            }
        }
    }

    // Vertical scrollbar for long menus.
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