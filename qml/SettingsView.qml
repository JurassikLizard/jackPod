import QtQuick

Rectangle {
    id: root
    color: "#f8fafc"

    // Detect action state or current menu title
    readonly property string currentAction: (typeof navigationController !== "undefined" && navigationController.currentActionId) 
                                            ? navigationController.currentActionId 
                                            : "action.settings.datetime"

    // --- KEY NAVIGATION SCOPE ---
    FocusScope {
        id: keyScope
        anchors.fill: parent
        focus: true

        Keys.onUpPressed: {
            if (loader.item && loader.item.adjustValue) loader.item.adjustValue(1)
        }
        Keys.onDownPressed: {
            if (loader.item && loader.item.adjustValue) loader.item.adjustValue(-1)
        }
        Keys.onRightPressed: {
            if (loader.item && loader.item.nextField) loader.item.nextField()
        }
        Keys.onLeftPressed: {
            if (loader.item && loader.item.previousField) loader.item.previousField()
        }
        Keys.onReturnPressed: {
            if (loader.item && loader.item.nextField) loader.item.nextField()
        }
    }

    // --- DYNAMIC CONTENT LOADER ---
    Loader {
        id: loader
        anchors.fill: parent
        anchors.margins: 16
        sourceComponent: {
            switch (root.currentAction) {
            case "action.settings.datetime":
            case "action.settings.date":
                return dateTimeView
            case "action.settings.display":
                return displayView
            case "action.settings.sound":
                return soundView
            case "action.settings.battery":
                return batteryView
            case "action.settings.storage":
                return storageView
            default:
                return genericSettingsView
            }
        }
    }

    // =========================================================================
    // 1. DATE & TIME PICKER SUB-VIEW
    // =========================================================================
    Component {
        id: dateTimeView

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 12

            // Active segment field state: 0: Year, 1: Month, 2: Day, 3: Hour, 4: Minute, 5: AM/PM
            property int activeFieldIndex: 0
            property int year: 2026
            property int month: 7
            property int day: 24
            property int hour: 4
            property int minute: 8
            property bool isPm: true

            function daysInMonth(m, y) {
                return new Date(y, m, 0).getDate()
            }

            function adjustValue(delta) {
                switch (activeFieldIndex) {
                case 0: year = Math.max(2000, Math.min(2099, year + delta)); break
                case 1: 
                    month = ((month - 1 + delta + 12) % 12) + 1
                    day = Math.min(day, daysInMonth(month, year))
                    break
                case 2: 
                    let maxD = daysInMonth(month, year)
                    day = ((day - 1 + delta + maxD) % maxD) + 1
                    break
                case 3: hour = ((hour - 1 + delta + 12) % 12) + 1; break
                case 4: minute = (minute + delta + 60) % 60; break
                case 5: isPm = !isPm; break
                }
            }

            function nextField() { activeFieldIndex = (activeFieldIndex + 1) % 6 }
            function previousField() { activeFieldIndex = (activeFieldIndex - 1 + 6) % 6 }

            Components.SettingHeader {
                icon: "🕒"
                title: "Date & Time"
            }

            // Date Selection Row
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4

                Components.DateSegment {
                    textValue: year.toString()
                    isSelected: activeFieldIndex === 0
                }
                Text { text: "-"; color: "#64748b"; font.bold: true; anchors.verticalCenter: parent.verticalCenter }

                Components.DateSegment {
                    textValue: month < 10 ? "0" + month : month.toString()
                    isSelected: activeFieldIndex === 1
                }
                Text { text: "-"; color: "#64748b"; font.bold: true; anchors.verticalCenter: parent.verticalCenter }

                Components.DateSegment {
                    textValue: day < 10 ? "0" + day : day.toString()
                    isSelected: activeFieldIndex === 2
                }
            }

            // Time Selection Row
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4

                Components.DateSegment {
                    textValue: hour < 10 ? "0" + hour : hour.toString()
                    isSelected: activeFieldIndex === 3
                }
                Text { text: ":"; color: "#64748b"; font.bold: true; anchors.verticalCenter: parent.verticalCenter }

                Components.DateSegment {
                    textValue: minute < 10 ? "0" + minute : minute.toString()
                    isSelected: activeFieldIndex === 4
                }

                Item { width: 4; height: 1 }

                Components.DateSegment {
                    textValue: isPm ? "PM" : "AM"
                    isSelected: activeFieldIndex === 5
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Use Up/Down to adjust value, Left/Right to switch fields."
                color: "#64748b"
                font.family: "Helvetica, Arial, sans-serif"
                font.pixelSize: 9
                wrapMode: Text.WordWrap
            }
        }
    }

    // =========================================================================
    // 2. DISPLAY SETTINGS SUB-VIEW
    // =========================================================================
    Component {
        id: displayView

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 12

            Components.SettingHeader {
                icon: "☀️"
                title: "Display Settings"
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Backlight Timer: 10 Seconds\nBrightness: 80%"
                color: "#475569"
                font.pixelSize: 11
                lineHeight: 1.4
            }
        }
    }

    // =========================================================================
    // 3. SOUND SETTINGS SUB-VIEW
    // =========================================================================
    Component {
        id: soundView

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 12

            Components.SettingHeader {
                icon: "🔊"
                title: "Sound & EQ"
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Equalizer: Off\nClicker: Speaker\nVolume Limit: Unlocked"
                color: "#475569"
                font.pixelSize: 11
                lineHeight: 1.4
            }
        }
    }

    // =========================================================================
    // 4. BATTERY SETTINGS SUB-VIEW
    // =========================================================================
    Component {
        id: batteryView

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 12

            Components.SettingHeader {
                icon: "🔋"
                title: "Battery & Power"
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Status: Charging (85%)\nPower Saver: Enabled"
                color: "#475569"
                font.pixelSize: 11
                lineHeight: 1.4
            }
        }
    }

    // =========================================================================
    // 5. STORAGE SETTINGS SUB-VIEW
    // =========================================================================
    Component {
        id: storageView

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 12

            Components.SettingHeader {
                icon: "💾"
                title: "Storage Overview"
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Capacity: 160 GB\nFree Space: 118.4 GB"
                color: "#475569"
                font.pixelSize: 11
                lineHeight: 1.4
            }
        }
    }

    // =========================================================================
    // 6. GENERIC / FALLBACK SETTINGS SUB-VIEW
    // =========================================================================
    Component {
        id: genericSettingsView

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 12

            Components.SettingHeader {
                icon: "⚙️"
                title: navigationController.currentMenuTitle || "Settings"
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Adjust settings using your wheel controls or linked options."
                color: "#64748b"
                font.family: "Helvetica, Arial, sans-serif"
                font.pixelSize: 10
                wrapMode: Text.WordWrap
            }
        }
    }
}