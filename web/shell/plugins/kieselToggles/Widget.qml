// Kiesel OS – Schnellschalter wie in den Pixel-Schnelleinstellungen
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 200
    minHeight: 120
    property real defaultWidth: 360
    property real defaultHeight: 220

    readonly property bool saver: PowerProfiles.profile === PowerProfile.PowerSaver

    readonly property var tiles: [
        {
            key: "wifi",
            icon: NetworkService.wifiEnabled ? "wifi" : "wifi_off",
            label: "WLAN",
            sub: NetworkService.wifiEnabled ? (NetworkService.currentWifiSSID || "An") : "Aus",
            on: NetworkService.wifiEnabled
        },
        {
            key: "bt",
            icon: BluetoothService.enabled ? "bluetooth" : "bluetooth_disabled",
            label: "Bluetooth",
            sub: BluetoothService.connected ? "Verbunden" : (BluetoothService.enabled ? "An" : "Aus"),
            on: BluetoothService.enabled
        },
        {
            key: "dnd",
            icon: SessionData.doNotDisturb ? "do_not_disturb_on" : "do_not_disturb_off",
            label: "Bitte nicht stören",
            sub: SessionData.doNotDisturb ? "An" : "Aus",
            on: SessionData.doNotDisturb
        },
        {
            key: "dark",
            icon: "dark_mode",
            label: "Dunkles Design",
            sub: SessionData.isLightMode ? "Aus" : "An",
            on: !SessionData.isLightMode
        },
        {
            key: "saver",
            icon: "battery_saver",
            label: "Energiesparen",
            sub: root.saver ? "An" : "Aus",
            on: root.saver
        },
        {
            key: "mute",
            icon: AudioService.sink?.audio?.muted ? "volume_off" : "volume_up",
            label: "Ton",
            sub: AudioService.sink?.audio?.muted ? "Stumm" : "An",
            on: !(AudioService.sink?.audio?.muted ?? false)
        }
    ]

    function activate(key) {
        switch (key) {
        case "wifi":
            NetworkService.toggleWifiRadio();
            break;
        case "bt":
            BluetoothService.toggleBluetooth();
            break;
        case "dnd":
            SessionData.setDoNotDisturb(!SessionData.doNotDisturb);
            break;
        case "dark":
            Theme.toggleLightMode();
            break;
        case "saver":
            PowerProfiles.profile = root.saver ? PowerProfile.Balanced : PowerProfile.PowerSaver;
            break;
        case "mute":
            AudioService.toggleMute();
            break;
        }
    }

    readonly property var shown: {
        const keys = (pluginData.tiles ?? "wifi,bt,dnd,dark").split(",").map(s => s.trim()).filter(s => s);
        return keys.map(k => tiles.find(t => t.key === k)).filter(t => t);
    }

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "surface"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    Grid {
        id: grid
        anchors.fill: parent
        anchors.margins: 14
        columns: root.width > 300 ? 2 : 1
        spacing: 8
        readonly property int rowsNeeded: Math.ceil(root.shown.length / columns)
        readonly property real tileW: (width - spacing * (columns - 1)) / columns
        readonly property real tileH: Math.min(72, (height - spacing * (rowsNeeded - 1)) / Math.max(1, rowsNeeded))

        Repeater {
            model: root.shown
            Rectangle {
                id: tile
                required property var modelData
                width: grid.tileW
                height: grid.tileH
                // Pixel: aktive Kacheln werden zur Pille mit Akzentfarbe
                radius: modelData.on ? height / 2 : Math.min(20, height / 3)
                color: modelData.on ? surf.accent : surf.chip
                Behavior on radius { NumberAnimation { duration: Theme.mediumDuration; easing.type: Easing.OutBack } }
                Behavior on color { ColorAnimation { duration: Theme.shortDuration } }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 16
                    spacing: 12
                    DIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: tile.modelData.icon
                        size: 24
                        filled: tile.modelData.on
                        color: tile.modelData.on ? surf.onAccent : surf.fg
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: tile.width - 68
                        KieselText {
                            width: parent.width
                            text: tile.modelData.label
                            color: tile.modelData.on ? surf.onAccent : surf.fg
                            font.weight: Font.DemiBold
                        }
                        KieselText {
                            width: parent.width
                            visible: tile.height >= 56
                            text: tile.modelData.sub
                            color: tile.modelData.on ? surf.onAccent : surf.subtle
                            opacity: 0.85
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                }
                scale: tap.pressed ? 0.96 : 1
                Behavior on scale { NumberAnimation { duration: 100 } }
                MouseArea {
                    id: tap
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.activate(tile.modelData.key)
                }
            }
        }
    }
}
