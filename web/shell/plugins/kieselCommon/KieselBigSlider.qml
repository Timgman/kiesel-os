// Dicker Pixel-Schieberegler mit Symbol im gefüllten Teil
import QtQuick
import qs.Common
import qs.DCommon.Widgets

Item {
    id: s
    property real value: 0      // 0 … 1
    property string icon: ""
    property color fill: Theme.primary
    property color onFill: Theme.onPrimary
    property color track: Theme.surfaceContainerHigh
    property bool enabledState: true
    signal moved(real v)

    implicitHeight: 52
    opacity: enabledState ? 1 : 0.45

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: s.track
    }
    Rectangle {
        height: parent.height
        width: Math.max(height, parent.width * Math.max(0, Math.min(1, s.value)))
        radius: height / 2
        color: s.fill
        Behavior on width {
            enabled: !drag.pressed
            NumberAnimation { duration: Theme.shortDuration; easing.type: Easing.OutCubic }
        }
    }
    DIcon {
        x: s.height / 2 - width / 2
        anchors.verticalCenter: parent.verticalCenter
        name: s.icon
        size: s.height * 0.45
        filled: true
        color: s.onFill
    }
    MouseArea {
        id: drag
        anchors.fill: parent
        enabled: s.enabledState
        cursorShape: Qt.PointingHandCursor
        function apply(mx) {
            s.moved(Math.max(0, Math.min(1, mx / width)));
        }
        onPressed: mouse => apply(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                apply(mouse.x);
        }
        onWheel: wheel => s.moved(Math.max(0, Math.min(1, s.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
