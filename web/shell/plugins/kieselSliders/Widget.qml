// Kiesel OS – Lautstärke und Helligkeit als große Pixel-Schieberegler
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 200
    minHeight: 100
    property real defaultWidth: 340
    property real defaultHeight: 150

    readonly property bool showBrightness: (pluginData.showBrightness ?? true) && BrightnessService.brightnessAvailable
    readonly property real volume: AudioService.sink?.audio?.volume ?? 0
    readonly property bool muted: AudioService.sink?.audio?.muted ?? false

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "surface"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    Column {
        anchors.centerIn: parent
        width: root.width - 32
        spacing: 12
        readonly property real h: Math.min(56, (root.height - 32 - (root.showBrightness ? 12 : 0)) / (root.showBrightness ? 2 : 1))

        KieselBigSlider {
            width: parent.width
            height: parent.h
            value: root.muted ? 0 : root.volume
            icon: root.muted || root.volume === 0 ? "volume_off" : (root.volume < 0.5 ? "volume_down" : "volume_up")
            fill: surf.accent
            onFill: surf.onAccent
            track: surf.chip
            enabledState: AudioService.sink !== null
            onMoved: v => AudioService.setVolume(Math.round(v * 100))
        }
        KieselBigSlider {
            visible: root.showBrightness
            width: parent.width
            height: parent.h
            value: BrightnessService.brightnessLevel / 100
            icon: "brightness_6"
            fill: surf.accent
            onFill: surf.onAccent
            track: surf.chip
            onMoved: v => BrightnessService.setBrightness(Math.max(1, Math.round(v * 100)), "", true)
        }
    }
}
