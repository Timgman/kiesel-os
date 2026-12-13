// Kiesel OS – Kopfhörer-Akku: zeigt den Akkustand verbundener Bluetooth-Audiogeräte
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 150
    minHeight: 150
    property real defaultWidth: 200
    property real defaultHeight: 200

    readonly property var audioDevices: (BluetoothService.pairedDevices || []).filter(d => d && d.connected && BluetoothService.isAudioDevice(d))
    readonly property var device: audioDevices.find(d => d.batteryAvailable && d.battery > 0) ?? audioDevices[0] ?? null
    readonly property bool hasBattery: device !== null && device.batteryAvailable && device.battery > 0
    readonly property real level: hasBattery ? device.battery : 0
    readonly property bool wide: width > height * 1.4

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "secondary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    Item {
        id: ringBox
        readonly property real d: Math.min(root.wide ? root.height - 36 : root.width - 36, root.height - 70)
        width: d
        height: d
        x: root.wide ? 18 : (root.width - d) / 2
        y: root.wide ? (root.height - d) / 2 : 18

        DRingGauge {
            anchors.fill: parent
            value: root.level
            strokeWidth: Math.max(6, ringBox.d * 0.08)
            ringColor: root.level < 0.2 && root.hasBattery ? Theme.error : surf.accent
            trackColor: surf.track
        }
        DIcon {
            anchors.centerIn: parent
            name: root.device ? BluetoothService.getDeviceIcon(root.device) : "headphones"
            size: ringBox.d * 0.4
            filled: true
            color: surf.fg
        }
    }

    Column {
        anchors.left: root.wide ? ringBox.right : parent.left
        anchors.leftMargin: root.wide ? 16 : 14
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.bottom: root.wide ? undefined : parent.bottom
        anchors.bottomMargin: 14
        anchors.verticalCenter: root.wide ? parent.verticalCenter : undefined
        spacing: 2

        KieselText {
            width: parent.width
            horizontalAlignment: root.wide ? Text.AlignLeft : Text.AlignHCenter
            display: true
            text: root.hasBattery ? Math.round(root.level * 100) + " %" : (root.device ? "–" : "Nicht verbunden")
            color: surf.fg
            font.pixelSize: root.hasBattery ? Theme.fontSizeXXLarge : Theme.fontSizeLarge
            font.weight: Font.Bold
        }
        KieselText {
            width: parent.width
            horizontalAlignment: root.wide ? Text.AlignLeft : Text.AlignHCenter
            text: root.device ? (root.device.name || root.device.deviceName) : "Kopfhörer"
            color: surf.subtle
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
