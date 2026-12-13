// Kiesel OS – System-Widget: Prozessor, Arbeitsspeicher, Speicherplatz
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 200
    minHeight: 120
    property real defaultWidth: 340
    property real defaultHeight: 160

    readonly property var rootMount: (DgopService.diskMounts ?? []).find(m => m.mount === "/") ?? null
    readonly property var entries: [
        { icon: "memory", label: "CPU", value: (DgopService.cpuUsage ?? 0) / 100 },
        { icon: "memory_alt", label: "RAM", value: (DgopService.memoryUsage ?? 0) / 100 },
        { icon: "hard_drive", label: "Speicher", value: root.rootMount ? parseFloat(String(root.rootMount.percent).replace("%", "")) / 100 : 0 }
    ]

    Component.onCompleted: DgopService.addRef(["cpu", "memory", "diskmounts"])
    Component.onDestruction: DgopService.removeRef(["cpu", "memory", "diskmounts"])

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "surface"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    Row {
        id: row
        anchors.centerIn: parent
        readonly property real slot: Math.min((root.width - 24) / 3, root.height - 24)
        Repeater {
            model: root.entries
            Item {
                id: e
                required property var modelData
                width: row.slot
                height: row.slot
                readonly property real d: Math.min(width, height - 24) * 0.84
                DRingGauge {
                    id: ring
                    width: e.d
                    height: e.d
                    anchors.horizontalCenter: parent.horizontalCenter
                    value: Math.max(0, Math.min(1, e.modelData.value || 0))
                    strokeWidth: Math.max(5, e.d * 0.09)
                    ringColor: e.modelData.value > 0.9 ? Theme.error : surf.accent
                    trackColor: surf.track
                }
                KieselText {
                    anchors.centerIn: ring
                    display: true
                    text: Math.round((e.modelData.value || 0) * 100) + "%"
                    color: surf.fg
                    font.pixelSize: e.d * 0.24
                    font.weight: Font.Bold
                }
                KieselText {
                    anchors.top: ring.bottom
                    anchors.topMargin: 4
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: e.modelData.label
                    color: surf.subtle
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }
    }
}
