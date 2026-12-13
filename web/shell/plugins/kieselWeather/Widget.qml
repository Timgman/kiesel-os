// Kiesel OS – Wetter-Widget (Open-Meteo über den Wetterdienst der Shell)
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 160
    minHeight: 140
    property real defaultWidth: 340
    property real defaultHeight: 200

    readonly property var w: WeatherService.weather
    readonly property bool ok: w && w.available
    readonly property bool fahrenheit: SettingsData.useFahrenheit
    readonly property bool showForecast: (pluginData.showForecast ?? true) && height >= 190 && width >= 280
    readonly property string iconShape: pluginData.iconShape ?? "sunny"

    function t(c, f) {
        return (fahrenheit ? f : c) + "°";
    }

    Component.onCompleted: WeatherService.addRef()
    Component.onDestruction: WeatherService.removeRef()

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "secondary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    KieselText {
        anchors.centerIn: parent
        visible: !root.ok
        width: parent.width - 32
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: surf.subtle
        text: root.w && root.w.loading ? "Wetter wird geladen …" : "Kein Wetter verfügbar. Standort unter Einstellungen → Wetter festlegen."
    }

    Item {
        id: top
        visible: root.ok
        x: 18
        y: 16
        width: root.width - 36
        height: root.showForecast ? root.height * 0.55 : root.height - 32

        Item {
            id: iconBox
            readonly property real d: Math.min(top.height, top.width * 0.42)
            width: d
            height: d
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            DMaterialShape {
                anchors.fill: parent
                shape: root.iconShape
                color: surf.accent
                respectThemeShape: false
            }
            DIcon {
                anchors.centerIn: parent
                name: WeatherService.getWeatherIcon(root.w.wCode, root.w.isDay)
                size: iconBox.d * 0.5
                filled: true
                color: surf.onAccent
            }
        }

        Column {
            anchors.left: parent.left
            anchors.right: iconBox.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0
            KieselText {
                width: parent.width
                display: true
                text: root.ok ? root.t(root.w.temp, root.w.tempF) : ""
                color: surf.fg
                font.pixelSize: Math.min(top.height * 0.5, 64)
                font.weight: Font.Bold
            }
            KieselText {
                width: parent.width
                text: root.ok ? WeatherService.getWeatherCondition(root.w.wCode) : ""
                color: surf.fg
                font.weight: Font.Medium
            }
            KieselText {
                width: parent.width
                text: {
                    if (!root.ok)
                        return "";
                    const today = (root.w.forecast || [])[0];
                    const range = today ? " · " + root.t(today.tempMax, today.tempMaxF) + " / " + root.t(today.tempMin, today.tempMinF) : "";
                    return (root.w.city || "") + range;
                }
                color: surf.subtle
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }

    Row {
        visible: root.ok && root.showForecast
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        x: 14
        width: root.width - 28
        readonly property var days: (root.w?.forecast || []).slice(1, 6)
        Repeater {
            model: parent.days
            Column {
                required property var modelData
                width: (root.width - 28) / Math.max(1, parent.days.length)
                spacing: 2
                KieselText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: modelData.day
                    color: surf.subtle
                    font.pixelSize: Theme.fontSizeSmall
                }
                DIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: WeatherService.getWeatherIcon(modelData.wCode, true)
                    size: 22
                    filled: true
                    color: surf.fg
                }
                KieselText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.t(modelData.tempMax, modelData.tempMaxF)
                    color: surf.fg
                    font.pixelSize: Theme.fontSizeSmall
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
