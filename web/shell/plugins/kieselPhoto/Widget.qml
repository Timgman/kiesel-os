// Kiesel OS – Foto-Widget: zeigt Bilder aus einem Ordner in einer Material-Form
import QtQuick
import QtCore
import Qt.labs.folderlistmodel
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 120
    minHeight: 120
    property real defaultWidth: 240
    property real defaultHeight: 240

    readonly property string folder: {
        const f = (pluginData.folder ?? "").trim();
        if (f.length)
            return f.replace(/^~/, Quickshell.env("HOME"));
        return StandardPaths.writableLocation(StandardPaths.PicturesLocation).toString().replace(/^file:\/\//, "");
    }
    readonly property string photoShape: pluginData.photoShape ?? "cookie12"
    readonly property int intervalMin: pluginData.intervalMin ?? 10
    property int index: 0

    FolderListModel {
        id: files
        folder: "file://" + root.folder
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.JPG", "*.JPEG", "*.PNG", "*.WEBP"]
        showDirs: false
        sortField: FolderListModel.Name
        onCountChanged: root.index = count > 0 ? Math.floor(Math.random() * count) : 0
    }

    Timer {
        interval: Math.max(1, root.intervalMin) * 60000
        repeat: true
        running: files.count > 1
        onTriggered: root.index = (root.index + 1) % files.count
    }

    readonly property string current: files.count > 0 ? "file://" + files.get(index % files.count, "filePath") : ""

    DMaterialShape {
        anchors.fill: parent
        visible: !pic.ready
        shape: root.photoShape === "rounded" ? "square" : root.photoShape
        color: Theme.surfaceContainerHigh
        respectThemeShape: false
        Column {
            anchors.centerIn: parent
            spacing: 6
            DIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "photo_library"
                size: 36
                color: Theme.surfaceText
            }
            KieselText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Bilder-Ordner leer"
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }

    KieselImage {
        id: pic
        anchors.fill: parent
        source: root.current
        shape: root.photoShape
        radius: 28
        opacity: ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.mediumDuration } }
    }

    MouseArea {
        anchors.fill: parent
        enabled: files.count > 1
        cursorShape: Qt.PointingHandCursor
        onClicked: root.index = (root.index + 1) % files.count
    }
}
