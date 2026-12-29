import QtQuick 2.15

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#1c1a19"

    readonly property string fontName: "DejaVu Sans Mono"
    readonly property color cPanel: "#e4e0d8"
    readonly property color cStripe: "#d9d5cd"
    readonly property color cText: "#2e2e2e"
    readonly property color cMuted: "#6b6860"
    readonly property color cAccent: "#7788a4"
    readonly property color cSelText: "#f4f2ee"

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string message: ""

    function sessionName(i) { return sessionModel.data(sessionModel.index(i, 0), 0x0104) }
    readonly property int sessionCount: sessionModel.rowCount()
    function nextSession(step) {
        var n = sessionModel.rowCount()
        if (n > 0) sessionIndex = (sessionIndex + step + n) % n
    }
    function doLogin() {
        message = ""
        sddm.login(userField.text, passField.text, sessionIndex)
    }

    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.message = "Login failed, try again"
            passField.text = ""
            passField.forceActiveFocus()
        }
    }


    // ---------- LEFT "boot:" panel, now live: reflects the chosen session ----------
    Rectangle {
        id: bootPanel
        x: 110
        width: 760
        height: 64 + 46 * Math.max(root.sessionCount, 1) + 12
        anchors.verticalCenter: parent.verticalCenter
        color: root.cPanel

        Text {
            id: bootPrompt
            x: 16; y: 16
            text: "boot:"
            font.family: root.fontName; font.pixelSize: 26
            color: root.cText
        }
        Text {
            anchors.left: bootPrompt.right
            anchors.leftMargin: 8
            y: 16
            text: "Type to filter"
            font.family: root.fontName; font.pixelSize: 26
            color: root.cMuted
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 18
            text: root.sessionCount + "/" + root.sessionCount
            font.family: root.fontName; font.pixelSize: 24
            color: root.cMuted
        }
        Row {
            x: 10; y: 56
            spacing: 4
            Repeater {
                model: 90
                Rectangle { width: 4; height: 1; color: root.cMuted }
            }
        }
        Repeater {
            model: root.sessionCount
            Rectangle {
                x: 8; y: 64 + 46 * index
                width: bootPanel.width - 16; height: 46
                color: index === root.sessionIndex ? root.cAccent : (index % 2 === 0 ? root.cPanel : root.cStripe)
                Text {
                    x: 8; anchors.verticalCenter: parent.verticalCenter
                    text: root.sessionName(index)
                    font.family: root.fontName; font.pixelSize: 26
                    color: index === root.sessionIndex ? root.cSelText : root.cText
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.sessionIndex = index
                }
            }
        }
    }

    // bottom bar text (the strip itself is in background.png)
    Text {
        x: 20
        y: root.height - 34
        text: "archlinux  (" + root.sessionName(root.sessionIndex) + ")"
        font.family: root.fontName; font.pixelSize: 18; font.italic: true
        color: root.cText
    }

    // ---------- the "rofi window" on the RIGHT ----------
    Rectangle {
        id: panel
        width: 540
        height: 64 + 46 * 4 + 12
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 110
        color: root.cPanel

        Text {
            id: prompt
            x: 16; y: 16
            text: "login:"
            font.family: root.fontName; font.pixelSize: 24
            color: root.cText
        }
        Text {
            id: clock
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 18
            font.family: root.fontName; font.pixelSize: 20
            color: root.cMuted
            text: Qt.formatDateTime(new Date(), "ddd dd MMM  hh:mm")
            Timer {
                interval: 1000; running: true; repeat: true
                onTriggered: clock.text = Qt.formatDateTime(new Date(), "ddd dd MMM  hh:mm")
            }
        }

        // dashed separator, like rofi's
        Row {
            x: 10; y: 56
            spacing: 4
            Repeater {
                model: 65
                Rectangle { width: 4; height: 1; color: root.cMuted }
            }
        }

        // row 1: user
        Rectangle {
            x: 8; y: 64; width: parent.width - 16; height: 46
            color: userField.activeFocus ? root.cAccent : root.cPanel
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: "user:"
                font.family: root.fontName; font.pixelSize: 22
                color: userField.activeFocus ? root.cSelText : root.cMuted
            }
            TextInput {
                id: userField
                x: 140; width: parent.width - 150
                anchors.verticalCenter: parent.verticalCenter
                text: userModel.lastUser
                font.family: root.fontName; font.pixelSize: 22
                color: activeFocus ? root.cSelText : root.cText
                selectionColor: root.cText
                clip: true
                KeyNavigation.tab: passField
                Keys.onReturnPressed: passField.forceActiveFocus()
            }
        }

        // row 2: password
        Rectangle {
            x: 8; y: 64 + 46; width: parent.width - 16; height: 46
            color: passField.activeFocus ? root.cAccent : root.cStripe
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: "password:"
                font.family: root.fontName; font.pixelSize: 22
                color: passField.activeFocus ? root.cSelText : root.cMuted
            }
            TextInput {
                id: passField
                x: 140; width: parent.width - 150
                anchors.verticalCenter: parent.verticalCenter
                echoMode: TextInput.Password
                passwordCharacter: "*"
                font.family: root.fontName; font.pixelSize: 22
                color: activeFocus ? root.cSelText : root.cText
                clip: true
                KeyNavigation.tab: sessionRow
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
            }
        }

        // row 3: session (click, Space, Left/Right to change)
        Rectangle {
            id: sessionRow
            x: 8; y: 64 + 46 * 2; width: parent.width - 16; height: 46
            color: activeFocus ? root.cAccent : root.cPanel
            activeFocusOnTab: true
            KeyNavigation.tab: userField
            Keys.onPressed: {
                if (event.key === Qt.Key_Right || event.key === Qt.Key_Space) { root.nextSession(1); event.accepted = true }
                else if (event.key === Qt.Key_Left) { root.nextSession(-1); event.accepted = true }
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { root.doLogin(); event.accepted = true }
            }
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                text: "session:"
                font.family: root.fontName; font.pixelSize: 22
                color: sessionRow.activeFocus ? root.cSelText : root.cMuted
            }
            Text {
                x: 140; width: parent.width - 150
                anchors.verticalCenter: parent.verticalCenter
                text: root.sessionName(root.sessionIndex)
                elide: Text.ElideRight
                font.family: root.fontName; font.pixelSize: 22
                color: sessionRow.activeFocus ? root.cSelText : root.cText
            }
            MouseArea {
                anchors.fill: parent
                onClicked: { sessionRow.forceActiveFocus(); root.nextSession(1) }
            }
        }

        // row 4: message on the left, buttons on the right
        Rectangle {
            x: 8; y: 64 + 46 * 3; width: parent.width - 16; height: 46
            color: root.cStripe
            Text {
                x: 8; anchors.verticalCenter: parent.verticalCenter
                width: 150
                text: root.message
                elide: Text.ElideRight
                font.family: root.fontName; font.pixelSize: 16; font.italic: true
                color: root.cMuted
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                Repeater {
                    model: ["reboot", "poweroff", "login"]
                    Rectangle {
                        width: label.width + 20; height: 46
                        color: ma.containsMouse ? root.cAccent : "transparent"
                        Text {
                            id: label
                            anchors.centerIn: parent
                            text: modelData
                            font.family: root.fontName; font.pixelSize: 18; font.italic: true
                            color: ma.containsMouse ? root.cSelText : root.cText
                        }
                        MouseArea {
                            id: ma
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (modelData === "reboot") sddm.reboot()
                                else if (modelData === "poweroff") sddm.powerOff()
                                else root.doLogin()
                            }
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        if (userField.text === "") userField.forceActiveFocus()
        else passField.forceActiveFocus()
    }
}
