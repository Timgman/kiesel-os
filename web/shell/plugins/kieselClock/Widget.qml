// Kiesel OS – Uhr-Widget mit Pixel-Stilen: gestapelt, digital, analog, in Form
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 140
    minHeight: 140
    property real defaultWidth: 260
    property real defaultHeight: 260

    // stacked | digital | analog | shape
    readonly property string clockStyle: pluginData.clockStyle ?? "stacked"
    readonly property bool showDate: pluginData.showDate ?? true
    readonly property bool showSeconds: pluginData.showSeconds ?? false
    readonly property bool use24h: pluginData.use24h ?? true
    readonly property string faceShape: pluginData.faceShape ?? "cookie12"

    SystemClock {
        id: clock
        precision: root.showSeconds || root.clockStyle === "analog" ? SystemClock.Seconds : SystemClock.Minutes
    }

    readonly property date now: clock.date ?? new Date()
    readonly property string hh: {
        let h = now.getHours();
        if (!use24h)
            h = h % 12 === 0 ? 12 : h % 12;
        return (h < 10 ? "0" : "") + h;
    }
    readonly property string mm: (now.getMinutes() < 10 ? "0" : "") + now.getMinutes()
    readonly property string ss: (now.getSeconds() < 10 ? "0" : "") + now.getSeconds()
    readonly property string dateText: Qt.locale().toString(now, "ddd, d. MMMM")

    KieselSurface {
        id: surf
        anchors.fill: parent
        visible: root.clockStyle !== "shape"
        variant: root.pluginData.variant ?? "primary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 0) / 100
    }

    // Farben folgen der Variante, auch wenn der Hintergrund ausgeblendet ist
    readonly property color fg: surf.backgroundOpacity < 0.3 ? Theme.primary : surf.fg
    readonly property color fg2: surf.backgroundOpacity < 0.3 ? Theme.tertiary : surf.accent

    // ---------- gestapelt (wie der Pixel-Sperrbildschirm) ----------
    Column {
        visible: root.clockStyle === "stacked"
        anchors.centerIn: parent
        spacing: -root.height * 0.06
        KieselText {
            anchors.horizontalCenter: parent.horizontalCenter
            display: true
            text: root.hh
            color: root.fg
            font.pixelSize: root.height * (root.showDate ? 0.36 : 0.42)
            font.weight: Font.Black
        }
        KieselText {
            anchors.horizontalCenter: parent.horizontalCenter
            display: true
            text: root.mm
            color: root.fg2
            font.pixelSize: root.height * (root.showDate ? 0.36 : 0.42)
            font.weight: Font.Black
        }
        Item {
            width: 1
            height: root.height * 0.08
            visible: root.showDate
        }
        KieselText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.showDate
            text: root.dateText
            color: root.fg
            font.pixelSize: Math.max(12, root.height * 0.07)
            font.weight: Font.Medium
        }
    }

    // ---------- digital ----------
    Column {
        visible: root.clockStyle === "digital"
        anchors.centerIn: parent
        spacing: 4
        KieselText {
            anchors.horizontalCenter: parent.horizontalCenter
            display: true
            text: root.hh + ":" + root.mm + (root.showSeconds ? ":" + root.ss : "")
            color: root.fg
            font.pixelSize: Math.min(root.height * 0.42, root.width / (root.showSeconds ? 4.6 : 3.2))
            font.weight: Font.Bold
        }
        KieselText {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.showDate
            text: root.dateText
            color: root.fg
            opacity: 0.8
            font.pixelSize: Math.max(12, root.height * 0.09)
        }
    }

    // ---------- analog / in Form ----------
    Item {
        id: face
        visible: root.clockStyle === "analog" || root.clockStyle === "shape"
        readonly property real d: Math.min(root.width, root.height) - 16
        width: d
        height: d
        anchors.centerIn: parent

        DMaterialShape {
            anchors.fill: parent
            shape: root.faceShape
            color: root.clockStyle === "shape" ? surf.bg : surf.chip
            opacity: root.clockStyle === "shape" ? Math.max(0.15, (root.pluginData.backgroundOpacity ?? 100) / 100) : 1
            respectThemeShape: false
        }

        // Zeiger (analog)
        Item {
            anchors.fill: parent
            visible: root.clockStyle === "analog"
            Rectangle {
                x: face.d / 2 - width / 2
                y: face.d / 2 - height + width / 2
                width: face.d * 0.07
                height: face.d * 0.27
                radius: width / 2
                color: surf.accent
                antialiasing: true
                transformOrigin: Item.Bottom
                rotation: (root.now.getHours() % 12 + root.now.getMinutes() / 60) * 30
            }
            Rectangle {
                x: face.d / 2 - width / 2
                y: face.d / 2 - height + width / 2
                width: face.d * 0.045
                height: face.d * 0.38
                radius: width / 2
                color: surf.fg
                antialiasing: true
                transformOrigin: Item.Bottom
                rotation: (root.now.getMinutes() + root.now.getSeconds() / 60) * 6
            }
            Rectangle {
                visible: root.showSeconds
                x: face.d / 2 - width / 2
                y: face.d / 2 - height
                width: 2
                height: face.d * 0.42
                color: Theme.tertiary
                antialiasing: true
                transformOrigin: Item.Bottom
                rotation: root.now.getSeconds() * 6
            }
            Rectangle {
                anchors.centerIn: parent
                width: face.d * 0.08
                height: width
                radius: width / 2
                color: surf.accent
            }
        }

        // Uhrzeit in der Form
        Column {
            anchors.centerIn: parent
            visible: root.clockStyle === "shape"
            spacing: -face.d * 0.05
            KieselText {
                anchors.horizontalCenter: parent.horizontalCenter
                display: true
                text: root.hh
                color: surf.fg
                font.pixelSize: face.d * 0.3
                font.weight: Font.Black
            }
            KieselText {
                anchors.horizontalCenter: parent.horizontalCenter
                display: true
                text: root.mm
                color: surf.accent
                font.pixelSize: face.d * 0.3
                font.weight: Font.Black
            }
        }
    }
}
