// Kiesel OS – Akku-Widget wie beim Pixel: Laptop und verbundene Geräte
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 160
    minHeight: 130
    property real defaultWidth: 360
    property real defaultHeight: 170

    readonly property bool showDevices: pluginData.showDevices ?? true
    readonly property var entries: {
        const out = [];
        if (BatteryService.batteryAvailable)
            out.push({
                icon: BatteryService.isCharging ? "battery_charging_full" : "laptop_chromebook",
                level: BatteryService.batteryLevel / 100,
                name: "Laptop",
                charging: BatteryService.isCharging
            });
        if (showDevices) {
            for (const d of (BluetoothService.allDevicesWithBattery || [])) {
                if (!d.connected)
                    continue;
                out.push({
                    icon: BluetoothService.getDeviceIcon(d),
                    level: d.battery,
                    name: d.name || d.deviceName || "Gerät",
                    charging: false
                });
            }
        }
        return out.slice(0, 4);
    }

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "surface"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    KieselText {
        anchors.centerIn: parent
        visible: root.entries.length === 0
        text: "Kein Akku gefunden"
        color: surf.subtle
    }

    Row {
        id: row
        anchors.centerIn: parent
        readonly property int n: Math.max(1, root.entries.length)
        readonly property real slot: Math.min((root.width - 24) / n, root.height - 24)
        spacing: 0

        Repeater {
            model: root.entries
            Item {
                id: entry
                required property var modelData
                width: row.slot
                height: row.slot
                readonly property real d: Math.min(width, height - 26) * 0.86

                DRingGauge {
                    id: ring
                    width: entry.d
                    height: entry.d
                    anchors.horizontalCenter: parent.horizontalCenter
                    value: entry.modelData.level
                    strokeWidth: Math.max(5, entry.d * 0.09)
                    ringColor: entry.modelData.level < 0.15 && !entry.modelData.charging ? Theme.error : surf.accent
                    trackColor: surf.track
                }
                DIcon {
                    anchors.centerIn: ring
                    name: entry.modelData.icon
                    size: entry.d * 0.38
                    filled: true
                    color: surf.fg
                }
                KieselText {
                    anchors.top: ring.bottom
                    anchors.topMargin: 4
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Math.round(entry.modelData.level * 100) + " %"
                    color: surf.fg
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
