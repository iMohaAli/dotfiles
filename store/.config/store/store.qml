import QtQuick
import QtQuick.Window

Window {
    id: win
    title: "store"
    width: 900
    height: 640
    minimumWidth: 900
    maximumWidth: 900
    minimumHeight: 640
    maximumHeight: 640
    visible: true
    color: "#778ca4"

    readonly property color paper: "#e4e0d8"
    readonly property color alt: "#d9d5cd"
    readonly property color ink: "#2e2e2e"
    readonly property color accent: "#7788a4"
    readonly property color accentText: "#f4f2ee"
    readonly property string mono: "DejaVu Sans Mono"
    property var apps: []

    ListModel { id: shown }

    function rebuild(keep) {
        var q = input.text.toLowerCase()
        var at = 0
        shown.clear()
        for (var i = 0; i < apps.length; i++) {
            var a = apps[i]
            if (a.name.toLowerCase().indexOf(q) < 0)
                continue
            if (a.id === keep)
                at = shown.count
            shown.append({ appId: a.id, name: a.name, icon: a.icon, installed: a.installed })
        }
        grid.currentIndex = shown.count > 0 ? at : -1
    }

    function act(i) {
        if (i < 0 || i >= shown.count)
            return
        var it = shown.get(i)
        console.log("STORE_ACT:" + (it.installed ? "remove" : "install") + ":" + it.appId)
        Qt.quit()
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 20
        color: win.paper

        Text {
            x: 16; y: 14
            text: "apps:"
            font.family: win.mono; font.pixelSize: 24; color: win.ink
        }
        Text {
            x: 110; y: 14
            visible: input.text === ""
            text: "Type to filter"
            font.family: win.mono; font.pixelSize: 24; color: "#6b6860"
        }
        TextInput {
            id: input
            x: 110; y: 14
            width: parent.width - 130
            focus: true
            font.family: win.mono; font.pixelSize: 24; color: win.ink
            onTextChanged: win.rebuild("")
            Keys.onPressed: function (e) {
                if (e.key === Qt.Key_Left) grid.moveCurrentIndexLeft()
                else if (e.key === Qt.Key_Right) grid.moveCurrentIndexRight()
                else if (e.key === Qt.Key_Up) grid.moveCurrentIndexUp()
                else if (e.key === Qt.Key_Down) grid.moveCurrentIndexDown()
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.act(grid.currentIndex)
                else if (e.key === Qt.Key_Escape) Qt.quit()
                else return
                e.accepted = true
            }
        }
        Rectangle { x: 8; y: 56; width: parent.width - 16; height: 1; color: "#6b6860" }

        GridView {
            id: grid
            x: 10; y: 68
            width: 840
            height: parent.height - 78
            cellWidth: 210
            cellHeight: 176
            clip: true
            model: shown
            delegate: Item {
                width: grid.cellWidth
                height: grid.cellHeight
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    color: win.alt
                    border.width: parent.GridView.isCurrentItem ? 3 : 0
                    border.color: win.accent

                    Image {
                        id: pic
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 14
                        width: 64; height: 64
                        source: icon
                        sourceSize.width: 128; sourceSize.height: 128
                        fillMode: Image.PreserveAspectFit
                    }
                    Text {
                        anchors.centerIn: pic
                        visible: pic.status !== Image.Ready
                        text: name.charAt(0)
                        font.family: win.mono; font.pixelSize: 40; color: win.ink
                    }
                    Text {
                        x: 6; y: 88
                        width: parent.width - 12
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: name
                        font.family: win.mono; font.pixelSize: 16; color: win.ink
                    }
                    Rectangle {
                        x: 14; y: 120
                        width: parent.width - 28
                        height: 36
                        color: installed ? win.paper : win.accent
                        border.width: installed ? 1 : 0
                        border.color: win.ink
                        Text {
                            anchors.centerIn: parent
                            text: installed ? "Remove" : "Install"
                            font.family: win.mono; font.pixelSize: 16
                            color: installed ? win.ink : win.accentText
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: win.act(index)
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        var args = Qt.application.arguments
        var i = args.indexOf("--")
        win.apps = JSON.parse(args[i + 1])
        win.rebuild(args[i + 2])
        input.forceActiveFocus()
    }
}
