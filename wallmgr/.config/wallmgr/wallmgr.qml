import QtQuick
import QtQuick.Window
import QtCore
import Qt.labs.folderlistmodel

Window {
    id: win
    title: "wallmgr"
    readonly property int winW: 1240
    readonly property int winH: 540
    width: winW
    height: winH
    minimumWidth: winW
    maximumWidth: winW
    minimumHeight: winH
    maximumHeight: winH
    visible: true
    color: "#778ca4"

    readonly property color paper: "#e4e0d8"
    readonly property color alt: "#d9d5cd"
    readonly property color ink: "#2e2e2e"
    readonly property color dim: "#6b6860"
    readonly property color accent: "#7788a4"
    readonly property color accentText: "#f4f2ee"
    readonly property string mono: "DejaVu Sans Mono"
    readonly property int rowH: 46

    property int total: 0
    property string curUrl: ""
    property string curName: ""
    property string curPath: ""

    component Dashes: Canvas {
        onPaint: {
            var c = getContext("2d")
            c.clearRect(0, 0, width, height)
            c.strokeStyle = "#6b6860"
            c.lineWidth = 1
            c.setLineDash([4, 3])
            c.beginPath()
            c.moveTo(0, 1)
            c.lineTo(width, 1)
            c.stroke()
        }
    }

    // blue background stripes
    Column {
        anchors.fill: parent
        Repeater {
            model: Math.ceil(win.winH / 60)
            Rectangle {
                width: win.winW
                height: 60
                color: index % 2 === 0 ? "#778ca4" : "#6f809c"
            }
        }
    }

    FolderListModel {
        id: folder
        folder: StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/Pictures/Wallpapers"
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
        showDirs: false
        sortField: FolderListModel.Name
        onCountChanged: win.rebuild()
        onStatusChanged: win.rebuild()
    }

    ListModel { id: shown }

    function sync() {
        var i = list.currentIndex
        if (i >= 0 && i < shown.count) {
            var it = shown.get(i)
            curUrl = it.furl
            curName = it.name
            curPath = it.path
        } else {
            curUrl = ""
            curName = ""
            curPath = ""
        }
    }

    function rebuild() {
        var q = input.text.toLowerCase()
        shown.clear()
        total = folder.count
        for (var i = 0; i < folder.count; i++) {
            var n = folder.get(i, "fileName")
            var b = folder.get(i, "fileBaseName")
            if (q === "" || b.toLowerCase().indexOf(q) >= 0) {
                shown.append({
                    name: n,
                    base: b,
                    path: folder.get(i, "filePath"),
                    furl: folder.get(i, "fileUrl").toString()
                })
            }
        }
        list.currentIndex = shown.count > 0 ? 0 : -1
        sync()
    }

    function apply() {
        if (curPath !== "") {
            console.log("WALLMGR_PICK:" + curPath)
            Qt.quit()
        }
    }

    // ===== left box: names =====
    Rectangle {
        id: left
        x: 24
        y: 24
        width: 460
        height: win.winH - 48
        color: win.paper

        Text {
            x: 16
            y: 14
            text: "wall:"
            font.family: win.mono
            font.pixelSize: 26
            color: win.ink
        }
        Text {
            x: 100
            y: 14
            visible: input.text === ""
            text: "Type to filter"
            font.family: win.mono
            font.pixelSize: 26
            color: win.dim
        }
        TextInput {
            id: input
            x: 100
            y: 14
            width: 250
            focus: true
            font.family: win.mono
            font.pixelSize: 26
            color: win.ink
            onTextChanged: win.rebuild()
            Keys.onPressed: function (e) {
                var ctrl = (e.modifiers & Qt.ControlModifier) !== 0
                if (e.key === Qt.Key_Down || (ctrl && e.key === Qt.Key_N)) {
                    list.incrementCurrentIndex()
                    e.accepted = true
                } else if (e.key === Qt.Key_Up || (ctrl && e.key === Qt.Key_P)) {
                    list.decrementCurrentIndex()
                    e.accepted = true
                } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                    win.apply()
                    e.accepted = true
                } else if (e.key === Qt.Key_Escape) {
                    Qt.quit()
                    e.accepted = true
                }
            }
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 17
            text: shown.count + "/" + win.total
            font.family: win.mono
            font.pixelSize: 24
            color: win.dim
        }
        Dashes { x: 8; y: 62; width: parent.width - 16; height: 2 }

        ListView {
            id: list
            x: 8
            y: 72
            width: parent.width - 16
            height: parent.height - 80
            clip: true
            model: shown
            keyNavigationWraps: true
            highlightMoveDuration: 0
            onCurrentIndexChanged: win.sync()
            delegate: Rectangle {
                id: row
                property bool sel: ListView.isCurrentItem
                width: list.width
                height: win.rowH
                color: sel ? win.accent : (index % 2 === 0 ? win.paper : win.alt)
                Text {
                    x: 10
                    width: parent.width - 20
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: base
                    font.family: win.mono
                    font.pixelSize: 26
                    color: row.sel ? win.accentText : win.ink
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: list.currentIndex = index
                    onDoubleClicked: { list.currentIndex = index; win.apply() }
                }
            }
        }
        Text {
            visible: shown.count === 0
            x: 18
            y: 90
            width: parent.width - 36
            wrapMode: Text.Wrap
            text: win.total === 0 ? "no images in ~/Pictures/Wallpapers" : "no match"
            font.family: win.mono
            font.pixelSize: 20
            color: win.dim
        }
    }

    // ===== right box: preview =====
    Rectangle {
        id: right
        x: 508
        y: 24
        width: win.winW - 508 - 24
        height: win.winH - 48
        color: win.paper

        Text {
            x: 16
            y: 14
            text: "preview:"
            font.family: win.mono
            font.pixelSize: 26
            color: win.ink
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 20
            width: 380
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideLeft
            text: win.curName
            font.family: win.mono
            font.pixelSize: 20
            font.italic: true
            color: win.dim
        }
        Dashes { x: 8; y: 62; width: parent.width - 16; height: 2 }

        Rectangle {
            x: 18
            y: 82
            width: parent.width - 36
            height: width * 9 / 16
            color: win.alt
            clip: true
            Image {
                anchors.fill: parent
                source: win.curUrl
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 1344
            }
        }
    }

    Component.onCompleted: input.forceActiveFocus()
}
