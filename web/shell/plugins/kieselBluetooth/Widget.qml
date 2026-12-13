// Kiesel OS – Bluetooth-Widget: Geräte antippen zum Verbinden/Trennen
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 220
    minHeight: 150
    property real defaultWidth: 340
    property real defaultHeight: 220

    readonly property int maxDevices: pluginData.maxDevices ?? 4
    readonly property bool showBattery: pluginData.showBattery ?? true
    readonly property var devices: {
        const list = (BluetoothService.pairedDevices || []).slice();
        list.sort((a, b) => (b.connected ? 1 : 0) - (a.connected ? 1 : 0));
        return list.slice(0, maxDevices);
    }

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "primary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    Column {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        Row {
            width: parent.width
            spacing: 10
            Rectangle {
                width: 40
                height: 40
                radius: 20
                color: BluetoothService.enabled ? surf.accent : surf.chip
                DIcon {
                    anchors.centerIn: parent
                    name: BluetoothService.enabled ? "bluetooth" : "bluetooth_disabled"
                    size: 22
                    filled: true
                    color: BluetoothService.enabled ? surf.onAccent : surf.fg
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: BluetoothService.toggleBluetooth()
                }
            }
            KieselText {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 50
                display: true
                text: "Bluetooth"
                color: surf.fg
                font.pixelSize: Theme.fontSizeXLarge
                font.weight: Font.DemiBold
            }
        }

        KieselText {
            visible: !BluetoothService.available || !BluetoothService.enabled || root.devices.length === 0
            width: parent.width
            wrapMode: Text.WordWrap
            color: surf.subtle
            text: !BluetoothService.available ? "Kein Bluetooth-Adapter gefunden"
                : !BluetoothService.enabled ? "Bluetooth ist aus – oben antippen zum Einschalten"
                : "Noch keine Geräte gekoppelt. Koppeln geht in den Schnelleinstellungen."
        }

        Flow {
            width: parent.width
            spacing: 8
            visible: BluetoothService.enabled
            Repeater {
                model: root.devices
                delegate: Rectangle {
                    id: chip
                    required property var modelData
                    readonly property bool busy: BluetoothService.isDeviceBusy(modelData)
                    width: Math.min(parent.width, row.implicitWidth + 28)
                    height: 44
                    radius: 22
                    color: modelData.connected ? surf.accent : surf.chip
                    Behavior on color { ColorAnimation { duration: Theme.shortDuration } }
                    Row {
                        id: row
                        anchors.verticalCenter: parent.verticalCenter
                        x: 14
                        spacing: 8
                        DIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: BluetoothService.getDeviceIcon(chip.modelData)
                            size: 20
                            filled: true
                            color: chip.modelData.connected ? surf.onAccent : surf.fg
                        }
                        KieselText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: chip.modelData.name || chip.modelData.deviceName || "Gerät"
                            width: Math.min(implicitWidth, root.width - 140)
                            color: chip.modelData.connected ? surf.onAccent : surf.fg
                            font.weight: Font.Medium
                        }
                        KieselText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.showBattery && chip.modelData.connected && chip.modelData.batteryAvailable && chip.modelData.battery > 0
                            text: Math.round(chip.modelData.battery * 100) + " %"
                            color: chip.modelData.connected ? surf.onAccent : surf.subtle
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                    opacity: busy ? 0.6 : 1
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        enabled: !chip.busy
                        onClicked: {
                            if (chip.modelData.connected)
                                chip.modelData.disconnect();
                            else
                                BluetoothService.connectDeviceWithTrust(chip.modelData);
                        }
                    }
                }
            }
        }
    }
}
