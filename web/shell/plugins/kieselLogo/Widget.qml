// Kiesel OS – Logo-Widget: eigenes Logo oder Bild mit Text (Desktop und Sperrbildschirm)
import QtQuick
import QtQuick.Effects
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 80
    minHeight: 80
    property real defaultWidth: 200
    property real defaultHeight: 220

    readonly property string image: {
        const p = (pluginData.image ?? "").trim();
        if (!p.length)
            return "file:///usr/share/icons/hicolor/scalable/apps/kiesel-logo.svg";
        return p.startsWith("/") || p.startsWith("~") ? "file://" + p.replace(/^~/, Quickshell.env("HOME")) : p;
    }
    readonly property string caption: pluginData.caption ?? "Kiesel OS"
    readonly property string logoShape: pluginData.logoShape ?? "none"
    readonly property bool tint: pluginData.tint ?? true

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "primary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 0) / 100
    }
    readonly property color fg: surf.backgroundOpacity < 0.3 ? Theme.primary : surf.fg

    Column {
        anchors.centerIn: parent
        spacing: 8
        Item {
            id: logoBox
            readonly property real d: Math.min(root.width - 24, root.height - (root.caption ? 60 : 24))
            width: d
            height: d
            anchors.horizontalCenter: parent.horizontalCenter
            DMaterialShape {
                anchors.fill: parent
                visible: root.logoShape !== "none"
                shape: visible ? root.logoShape : "circle"
                color: surf.backgroundOpacity < 0.3 ? Theme.primaryContainer : surf.chip
                respectThemeShape: false
            }
            Image {
                id: logo
                anchors.centerIn: parent
                width: parent.width * (root.logoShape !== "none" ? 0.62 : 1)
                height: width
                source: root.image
                fillMode: Image.PreserveAspectFit
                sourceSize.width: width * 2
                sourceSize.height: height * 2
                smooth: true
                visible: !root.tint
                layer.enabled: root.tint
            }
            // Einfärben in der Akzentfarbe (wie die Pixel-Themensymbole)
            MultiEffect {
                anchors.fill: logo
                visible: root.tint
                source: logo
                brightness: 1.0
                colorization: 1.0
                colorizationColor: root.logoShape !== "none" && surf.backgroundOpacity < 0.3 ? Theme.onPrimaryContainer : root.fg
            }
        }
        KieselText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.caption !== ""
            display: true
            text: root.caption
            color: root.fg
            font.pixelSize: Math.max(14, logoBox.d * 0.16)
            font.weight: Font.Bold
        }
    }
}
