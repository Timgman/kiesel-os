// Runder bzw. Pillen-Knopf mit Symbol (und optional Text), Material-3-Stil
import QtQuick
import qs.Common
import qs.DCommon.Widgets

Rectangle {
    id: b
    property string icon: ""
    property string label: ""
    property color fg: Theme.onPrimary
    property real iconSize: Math.min(height * 0.48, 28)
    property bool enabledState: true
    signal clicked

    radius: height / 2
    implicitHeight: 48
    implicitWidth: label ? row.implicitWidth + 32 : height
    opacity: enabledState ? 1 : 0.45

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        DIcon {
            anchors.verticalCenter: parent.verticalCenter
            name: b.icon
            size: b.iconSize
            color: b.fg
            filled: true
            visible: b.icon !== ""
        }
        KieselText {
            anchors.verticalCenter: parent.verticalCenter
            text: b.label
            color: b.fg
            font.weight: Font.DemiBold
            visible: b.label !== ""
        }
    }

    scale: area.pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: b.enabledState
        cursorShape: Qt.PointingHandCursor
        onClicked: b.clicked()
    }
}
