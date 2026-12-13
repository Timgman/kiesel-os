// Kiesel OS – Medien-Widget: Titel, Cover, Fortschritt und Steuerung (MPRIS)
import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 260
    minHeight: 130
    property real defaultWidth: 380
    property real defaultHeight: 180

    readonly property var player: MprisController.activePlayer
    readonly property bool hasPlayer: player !== null
    readonly property bool playing: hasPlayer && player.isPlaying
    readonly property string artShape: pluginData.artShape ?? "cookie9"
    readonly property bool showProgress: pluginData.showProgress ?? true
    property real progress: 0

    Timer {
        interval: 1000
        repeat: true
        running: root.hasPlayer && root.showProgress
        triggeredOnStart: true
        onTriggered: {
            const p = root.player;
            if (!p || !p.length || p.length <= 0) {
                root.progress = 0;
                return;
            }
            root.progress = Math.max(0, Math.min(1, p.position / p.length));
        }
    }

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "tertiary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    Item {
        id: art
        readonly property real d: Math.min(root.height - 36, root.width * 0.38)
        width: d
        height: d
        x: 18
        anchors.verticalCenter: parent.verticalCenter

        DMaterialShape {
            anchors.fill: parent
            shape: root.artShape === "rounded" ? "square" : root.artShape
            color: surf.chip
            respectThemeShape: false
        }
        DIcon {
            anchors.centerIn: parent
            name: "music_note"
            size: art.d * 0.4
            color: surf.fg
            visible: !cover.ready
        }
        KieselImage {
            id: cover
            anchors.fill: parent
            source: root.player?.trackArtUrl ?? ""
            shape: root.artShape
            radius: 24
        }
        RotationAnimation on rotation {
            // langsames Drehen der Keksform beim Abspielen, wie beim Pixel
            running: root.playing && root.artShape !== "rounded" && root.artShape !== "circle" && (root.pluginData.spinArt ?? true)
            from: 0
            to: 360
            duration: 24000
            loops: Animation.Infinite
        }
    }

    Column {
        anchors.left: art.right
        anchors.leftMargin: 18
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        KieselText {
            width: parent.width
            display: true
            text: root.hasPlayer ? (root.player.trackTitle || "Unbekannter Titel") : "Keine Wiedergabe"
            color: surf.fg
            font.pixelSize: Theme.fontSizeXLarge
            font.weight: Font.Bold
        }
        KieselText {
            width: parent.width
            text: root.hasPlayer ? (root.player.trackArtist || root.player.identity || "") : "Starte Musik oder ein Video"
            color: surf.subtle
        }

        M3WaveProgress {
            visible: root.hasPlayer && root.showProgress
            width: parent.width
            height: 16
            value: root.progress
            isPlaying: root.playing
            lineWidth: 3
            fillColor: surf.accent
            playheadColor: surf.accent
            trackColor: surf.track
        }

        Row {
            spacing: 8
            KieselPillButton {
                width: 44
                height: 44
                icon: "skip_previous"
                fg: surf.fg
                color: surf.chip
                enabledState: root.hasPlayer && root.player.canGoPrevious
                onClicked: root.player.previous()
            }
            KieselPillButton {
                width: 72
                height: 44
                icon: root.playing ? "pause" : "play_arrow"
                fg: surf.onAccent
                color: surf.accent
                enabledState: root.hasPlayer && root.player.canTogglePlaying
                onClicked: root.player.togglePlaying()
            }
            KieselPillButton {
                width: 44
                height: 44
                icon: "skip_next"
                fg: surf.fg
                color: surf.chip
                enabledState: root.hasPlayer && root.player.canGoNext
                onClicked: root.player.next()
            }
        }
    }
}
