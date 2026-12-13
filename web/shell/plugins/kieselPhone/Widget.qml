// Kiesel OS – Handy: Akkustand des gekoppelten Handys (KDE Connect), klingeln lassen, Dateien senden
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 170
    minHeight: 150
    property real defaultWidth: 320
    property real defaultHeight: 170

    property string deviceId: ""
    property string deviceName: ""
    property int battery: -1
    property bool charging: false
    property bool reachable: false
    readonly property bool paired: deviceId !== ""
    readonly property bool wide: width > height * 1.4

    function refresh() {
        if (!statusProc.running)
            statusProc.running = true;
    }

    Process {
        id: statusProc
        command: ["kiesel-handy", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split("\t");
                if (f.length < 5) {
                    root.deviceId = "";
                    root.deviceName = "";
                    root.battery = -1;
                    root.reachable = false;
                    return;
                }
                root.deviceId = f[0];
                root.deviceName = f[1];
                root.battery = parseInt(f[2]);
                root.charging = f[3] === "1";
                root.reachable = f[4] === "1";
            }
        }
    }
    Timer {
        interval: 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "primary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    Item {
        id: ringBox
        readonly property real d: root.wide ? Math.min(root.height - 36, root.width * 0.3) : Math.min(root.width - 36, root.height - 120)
        width: d
        height: d
        x: root.wide ? 18 : (root.width - d) / 2
        y: root.wide ? (root.height - d) / 2 : 16

        DRingGauge {
            anchors.fill: parent
            value: root.battery >= 0 ? root.battery / 100 : 0
            strokeWidth: Math.max(6, ringBox.d * 0.08)
            ringColor: root.battery >= 0 && root.battery < 20 && !root.charging ? Theme.error : surf.accent
            trackColor: surf.track
        }
        DIcon {
            anchors.centerIn: parent
            name: !root.paired ? "add_to_home_screen" : root.charging ? "mobile_charge" : "smartphone"
            size: ringBox.d * 0.4
            filled: true
            color: surf.fg
            opacity: root.reachable || !root.paired ? 1 : 0.5
        }
    }

    Column {
        id: info
        x: root.wide ? ringBox.x + ringBox.width + 16 : 14
        y: root.wide ? (root.height - height) / 2 : ringBox.y + ringBox.height + 8
        width: root.width - x - 14
        spacing: 2

        KieselText {
            width: parent.width
            horizontalAlignment: root.wide ? Text.AlignLeft : Text.AlignHCenter
            display: true
            text: !root.paired ? "Handy verbinden" : root.battery >= 0 ? root.battery + " %" : "–"
            color: surf.fg
            font.pixelSize: root.paired && root.battery >= 0 ? Theme.fontSizeXXLarge : Theme.fontSizeLarge
            font.weight: Font.Bold
            elide: Text.ElideRight
        }
        KieselText {
            width: parent.width
            horizontalAlignment: root.wide ? Text.AlignLeft : Text.AlignHCenter
            text: !root.paired ? "Mit der App „KDE Connect“" : root.reachable ? root.deviceName + (root.charging ? " · lädt" : "") : root.deviceName + " · nicht in der Nähe"
            color: surf.subtle
            font.pixelSize: Theme.fontSizeSmall
            elide: Text.ElideRight
        }

        Item { width: 1; height: 8 }

        Row {
            anchors.horizontalCenter: root.wide ? undefined : parent.horizontalCenter
            spacing: 8
            KieselPillButton {
                visible: root.paired
                height: 40
                icon: "ring_volume"
                color: surf.chip
                fg: surf.fg
                enabledState: root.reachable
                onClicked: Quickshell.execDetached(["kiesel-handy", "ring"])
            }
            KieselPillButton {
                visible: root.paired
                height: 40
                icon: "upload_file"
                color: surf.chip
                fg: surf.fg
                enabledState: root.reachable
                onClicked: Quickshell.execDetached(["kiesel-handy", "senden"])
            }
            KieselPillButton {
                height: 40
                icon: root.paired ? "settings" : "link"
                label: root.paired || info.width < 190 ? "" : "Einrichten"
                color: root.paired ? surf.chip : surf.accent
                fg: root.paired ? surf.fg : surf.onAccent
                onClicked: Quickshell.execDetached(["kiesel-handy", "einrichten"])
            }
        }
    }
}
