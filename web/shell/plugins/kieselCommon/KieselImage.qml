// Bild, das in eine abgerundete Fläche oder eine Material-Form zugeschnitten wird
import QtQuick
import QtQuick.Effects
import qs.Common
import qs.DCommon.Widgets

Item {
    id: img
    property string source: ""
    // rounded | pill | circle | Material-Formname
    property string shape: "rounded"
    property real radius: 20
    property int fillMode: Image.PreserveAspectCrop
    readonly property bool ready: picture.status === Image.Ready

    Image {
        id: picture
        anchors.fill: parent
        source: img.source
        fillMode: img.fillMode
        asynchronous: true
        cache: true
        sourceSize.width: Math.max(64, img.width * 2)
        sourceSize.height: Math.max(64, img.height * 2)
        visible: false
    }

    Item {
        id: maskItem
        anchors.fill: parent
        layer.enabled: true
        visible: false
        Rectangle {
            anchors.fill: parent
            visible: img.shape === "rounded" || img.shape === "pill"
            radius: img.shape === "pill" ? Math.min(width, height) / 2 : img.radius
            color: "black"
        }
        DMaterialShape {
            anchors.fill: parent
            visible: !(img.shape === "rounded" || img.shape === "pill")
            shape: visible ? img.shape : "circle"
            color: "black"
            respectThemeShape: false
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: picture
        maskEnabled: true
        maskSource: maskItem
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
        visible: img.ready
    }
}
