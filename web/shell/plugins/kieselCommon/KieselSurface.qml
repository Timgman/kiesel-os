// Kiesel OS – gemeinsamer Hintergrund für alle Kiesel-Widgets.
// Farbvariante und Form kommen aus den Widget-Einstellungen.
import QtQuick
import qs.Common
import qs.DCommon.Widgets

Item {
    id: s

    // primary | secondary | tertiary | surface | strong
    property string variant: "primary"
    // rounded | pill | oder eine Material-Form (cookie12, flower, sunny, clover4, …)
    property string shape: "rounded"
    property real backgroundOpacity: 1

    readonly property color bg: variant === "secondary" ? Theme.secondaryContainer
        : variant === "tertiary" ? Theme.tertiaryContainer
        : variant === "surface" ? Theme.surfaceContainerHigh
        : variant === "strong" ? Theme.primary
        : Theme.primaryContainer
    readonly property color fg: variant === "secondary" ? Theme.onSecondaryContainer
        : variant === "tertiary" ? Theme.onTertiaryContainer
        : variant === "surface" ? Theme.surfaceText
        : variant === "strong" ? Theme.onPrimary
        : Theme.onPrimaryContainer
    readonly property color subtle: Qt.rgba(fg.r, fg.g, fg.b, 0.72)
    readonly property color accent: variant === "strong" ? Theme.primaryContainer : Theme.primary
    readonly property color onAccent: variant === "strong" ? Theme.onPrimaryContainer : Theme.onPrimary
    readonly property color track: Qt.rgba(fg.r, fg.g, fg.b, 0.14)
    readonly property color chip: Qt.rgba(fg.r, fg.g, fg.b, 0.10)
    readonly property bool materialShape: shape !== "rounded" && shape !== "pill"
    readonly property real cornerRadius: shape === "pill" ? Math.min(width, height) / 2 : Math.min(32, Math.min(width, height) * 0.2)

    Rectangle {
        anchors.fill: parent
        visible: !s.materialShape
        color: s.bg
        opacity: s.backgroundOpacity
        radius: s.cornerRadius
    }

    DMaterialShape {
        anchors.fill: parent
        visible: s.materialShape
        shape: s.materialShape ? s.shape : "circle"
        color: s.bg
        opacity: s.backgroundOpacity
        respectThemeShape: false
    }
}
