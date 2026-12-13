// Kiesel OS – Timer und Stoppuhr mit Fortschrittsring
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 180
    minHeight: 180
    property real defaultWidth: 240
    property real defaultHeight: 260

    // timer | stopwatch
    readonly property string mode: pluginData.mode ?? "timer"
    readonly property var presets: String(pluginData.presets ?? "1,5,10,25").split(",").map(s => parseInt(s)).filter(n => n > 0).slice(0, 4)

    property int totalMs: (presets[1] ?? 5) * 60000
    property int remainingMs: totalMs
    property int elapsedMs: 0
    property bool running: false
    property real lastTick: 0

    function fmt(ms) {
        const s = Math.max(0, Math.round(ms / 1000));
        const h = Math.floor(s / 3600);
        const m = Math.floor((s % 3600) / 60);
        const sec = s % 60;
        const pad = n => (n < 10 ? "0" : "") + n;
        return (h > 0 ? h + ":" + pad(m) : m) + ":" + pad(sec);
    }
    function start() {
        lastTick = Date.now();
        running = true;
    }
    function reset() {
        running = false;
        remainingMs = totalMs;
        elapsedMs = 0;
    }
    function choose(min) {
        totalMs = min * 60000;
        reset();
    }

    Timer {
        interval: 200
        repeat: true
        running: root.running
        onTriggered: {
            const now = Date.now();
            const dt = now - root.lastTick;
            root.lastTick = now;
            if (root.mode === "stopwatch") {
                root.elapsedMs += dt;
                return;
            }
            root.remainingMs -= dt;
            if (root.remainingMs <= 0) {
                root.remainingMs = 0;
                root.running = false;
                done.running = true;
            }
        }
    }

    // Hinweis, wenn der Timer abgelaufen ist
    Process {
        id: done
        command: ["notify-send", "-a", "Timer", "-i", "alarm", "Timer abgelaufen", root.fmt(root.totalMs) + " sind um."]
    }

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "primary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    Item {
        id: dial
        readonly property real d: Math.min(root.width - 36, root.height - 110)
        width: d
        height: d
        anchors.horizontalCenter: parent.horizontalCenter
        y: 16

        DRingGauge {
            anchors.fill: parent
            value: root.mode === "stopwatch" ? (root.elapsedMs % 60000) / 60000 : (root.totalMs > 0 ? root.remainingMs / root.totalMs : 0)
            animated: false
            strokeWidth: Math.max(6, dial.d * 0.07)
            ringColor: surf.accent
            trackColor: surf.track
        }
        KieselText {
            anchors.centerIn: parent
            display: true
            text: root.fmt(root.mode === "stopwatch" ? root.elapsedMs : root.remainingMs)
            color: surf.fg
            font.pixelSize: dial.d * 0.22
            font.weight: Font.Bold
        }
    }

    Row {
        id: presetsRow
        visible: root.mode === "timer"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: dial.bottom
        anchors.topMargin: 8
        spacing: 6
        Repeater {
            model: root.presets
            Rectangle {
                required property var modelData
                readonly property bool active: root.totalMs === modelData * 60000
                width: 44
                height: 28
                radius: 14
                color: active ? surf.accent : surf.chip
                KieselText {
                    anchors.centerIn: parent
                    text: modelData + "′"
                    color: parent.active ? surf.onAccent : surf.fg
                    font.pixelSize: Theme.fontSizeSmall
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.choose(modelData)
                }
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        spacing: 8
        KieselPillButton {
            width: 48
            height: 44
            icon: "restart_alt"
            fg: surf.fg
            color: surf.chip
            onClicked: root.reset()
        }
        KieselPillButton {
            width: 80
            height: 44
            icon: root.running ? "pause" : "play_arrow"
            fg: surf.onAccent
            color: surf.accent
            enabledState: root.mode === "stopwatch" || root.remainingMs > 0
            onClicked: root.running ? (root.running = false) : root.start()
        }
    }
}
