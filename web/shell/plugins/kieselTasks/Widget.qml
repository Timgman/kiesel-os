// Kiesel OS – Aufgaben-Widget: kleine To-do-Liste direkt auf dem Desktop
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 220
    minHeight: 180
    property real defaultWidth: 320
    property real defaultHeight: 300
    property bool acceptsKeyboardFocus: true

    readonly property string title: pluginData.title ?? "Aufgaben"
    readonly property bool hideDone: pluginData.hideDone ?? false
    property var items: []

    function load() {
        const v = getData("items", []);
        // Kann als JS-Array oder als Qt-Liste ankommen: in ein echtes Array umwandeln
        try {
            items = v && v.length !== undefined ? JSON.parse(JSON.stringify(v)) : [];
        } catch (e) {
            items = [];
        }
    }
    function save(list) {
        items = list;
        setData("items", list);
    }
    function add(text) {
        const t = text.trim();
        if (!t)
            return;
        save(items.concat([{ text: t, done: false }]));
    }
    function toggle(i) {
        const list = JSON.parse(JSON.stringify(items));
        list[i].done = !list[i].done;
        save(list);
    }
    function remove(i) {
        const list = items.slice();
        list.splice(i, 1);
        save(list);
    }

    onPluginServiceChanged: load()
    onInstanceDataChanged: load()
    Component.onCompleted: load()

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "tertiary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    KieselText {
        id: heading
        x: 20
        y: 14
        width: root.width - 40
        height: 36
        display: true
        text: root.title
        color: surf.fg
        font.pixelSize: Theme.fontSizeXLarge
        font.weight: Font.Bold
    }

    ListView {
        id: list
        x: 12
        anchors.top: heading.bottom
        anchors.topMargin: 4
        anchors.bottom: input.top
        anchors.bottomMargin: 8
        width: root.width - 24
        clip: true
        spacing: 2
        model: root.items.length
        delegate: Item {
            id: row
            required property int index
            readonly property var entry: root.items[index] ?? { text: "", done: false }
            width: list.width
            height: visible ? 40 : 0
            visible: !(root.hideDone && entry.done)

            Rectangle {
                id: check
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 24
                height: 24
                radius: row.entry.done ? 12 : 7
                color: row.entry.done ? surf.accent : "transparent"
                border.width: row.entry.done ? 0 : 2
                border.color: surf.fg
                Behavior on radius { NumberAnimation { duration: Theme.shortDuration } }
                DIcon {
                    anchors.centerIn: parent
                    visible: row.entry.done
                    name: "check"
                    size: 18
                    color: surf.onAccent
                }
            }
            KieselText {
                anchors.left: check.right
                anchors.leftMargin: 12
                anchors.right: del.left
                anchors.verticalCenter: parent.verticalCenter
                text: row.entry.text
                color: surf.fg
                opacity: row.entry.done ? 0.55 : 1
                font.strikeout: row.entry.done
            }
            MouseArea {
                anchors.fill: parent
                anchors.rightMargin: 36
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggle(row.index)
            }
            DIcon {
                id: del
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                name: "close"
                size: 18
                color: surf.subtle
                opacity: delArea.containsMouse ? 1 : 0.5
                MouseArea {
                    id: delArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.remove(row.index)
                }
            }
        }
    }

    Rectangle {
        id: input
        x: 12
        width: root.width - 24
        height: 44
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        radius: 22
        color: surf.chip
        DIcon {
            id: plus
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            name: "add"
            size: 22
            color: surf.fg
        }
        TextInput {
            id: field
            anchors.left: plus.right
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            color: surf.fg
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeMedium
            selectionColor: surf.accent
            selectedTextColor: surf.onAccent
            clip: true
            onAccepted: {
                root.add(text);
                text = "";
            }
            KieselText {
                anchors.fill: parent
                visible: field.text === "" && !field.activeFocus
                text: "Aufgabe hinzufügen"
                color: surf.subtle
            }
        }
        MouseArea {
            anchors.fill: parent
            visible: !field.activeFocus
            cursorShape: Qt.IBeamCursor
            onClicked: field.forceActiveFocus()
        }
    }
}
