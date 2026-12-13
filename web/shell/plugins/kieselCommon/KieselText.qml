import QtQuick
import qs.Common

Text {
    property bool display: false
    font.family: display ? Theme.displayFontFamily : Theme.fontFamily
    font.pixelSize: Theme.fontSizeMedium
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
