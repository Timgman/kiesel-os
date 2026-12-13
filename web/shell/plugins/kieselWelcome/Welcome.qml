// Kiesel OS – Willkommen: Einrichtung beim ersten Start und jederzeit über die App „Willkommen“.
//   dms ipc call kiesel-welcome open     Willkommen öffnen
//   dms ipc call kiesel-welcome design   direkt bei den Design-Vorlagen öffnen
//   dms ipc call kiesel-welcome preset pixel|chromeos|kompakt|verspielt
import QtQuick
import QtQuick.Effects
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Widgets
import qs.DCommon.Widgets
import qs.Modules.Plugins
import "Presets.js" as Presets

PluginComponent {
    id: root

    property bool showing: false
    property int page: 0
    readonly property int pageCount: 7
    readonly property string currentPreset: pluginData.design ?? "pixel"

    function open(startPage) {
        page = startPage ?? 0;
        showing = true;
    }

    function finish() {
        pluginService?.savePluginData(pluginId, "done", true);
        showing = false;
    }

    function applyPreset(id) {
        const p = Presets.find(id);
        if (!p)
            return false;
        for (const key in p.settings) {
            if (key === "matugenScheme")
                SettingsData.setMatugenScheme(p.settings[key]);
            else
                SettingsData.set(key, p.settings[key]);
        }
        SettingsData.updateBarConfig("default", p.bar);
        pluginService?.savePluginData(pluginId, "design", id);
        return true;
    }

    function run(cmd) {
        Quickshell.execDetached(cmd);
    }

    // Beim allerersten Start automatisch zeigen (kurz warten, bis die Shell steht)
    Timer {
        interval: 3500
        running: root.pluginService !== null && root.pluginData.done !== true
        onTriggered: if (root.pluginData.done !== true) root.open(0)
    }

    IpcHandler {
        target: "kiesel-welcome"

        function open(): string {
            root.open(0);
            return "OK";
        }
        function design(): string {
            root.open(3);
            return "OK";
        }
        function page(n: int): string {
            root.open(Math.max(0, Math.min(root.pageCount - 1, n)));
            return "OK";
        }
        function close(): string {
            root.showing = false;
            return "OK";
        }
        function preset(id: string): string {
            return root.applyPreset(id) ? "OK" : "UNBEKANNT: " + id;
        }
    }

    // ---------- kleine Bausteine ----------
    component Label: Text {
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeMedium
        color: Theme.surfaceText
        wrapMode: Text.WordWrap
    }
    component Headline: Text {
        font.family: Theme.displayFontFamily
        font.pixelSize: 34
        font.weight: Font.DemiBold
        color: Theme.surfaceText
        wrapMode: Text.WordWrap
    }
    component Btn: Rectangle {
        id: b
        property string text: ""
        property string icon: ""
        property bool filled: true
        signal clicked
        implicitHeight: 48
        implicitWidth: row.implicitWidth + 40
        radius: height / 2
        color: filled ? Theme.primary : Theme.surfaceContainerHighest
        scale: ma.pressed ? 0.96 : 1
        Behavior on scale { NumberAnimation { duration: 110 } }
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 8
            DIcon {
                anchors.verticalCenter: parent.verticalCenter
                visible: b.icon !== ""
                name: b.icon
                size: 20
                color: b.filled ? Theme.onPrimary : Theme.primary
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: b.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeMedium
                font.weight: Font.DemiBold
                color: b.filled ? Theme.onPrimary : Theme.primary
            }
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: b.clicked()
        }
    }
    component Tile: Rectangle {
        id: t
        property string icon: ""
        property string title: ""
        property string text: ""
        property bool selected: false
        property bool clickable: true
        signal clicked
        radius: 24
        color: selected ? Theme.primaryContainer : Theme.surfaceContainerHigh
        border.width: selected ? 2 : 0
        border.color: Theme.primary
        scale: tma.pressed ? 0.97 : 1
        Behavior on scale { NumberAnimation { duration: 110 } }
        Behavior on color { ColorAnimation { duration: 160 } }
        Row {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 14
            DMaterialShape {
                width: 44
                height: 44
                anchors.verticalCenter: parent.verticalCenter
                shape: "cookie9"
                color: t.selected ? Theme.primary : Theme.secondaryContainer
                respectThemeShape: false
                DIcon {
                    anchors.centerIn: parent
                    name: t.icon
                    size: 22
                    filled: true
                    color: t.selected ? Theme.onPrimary : Theme.onSecondaryContainer
                }
            }
            Column {
                width: parent.width - 58
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text {
                    width: parent.width
                    text: t.title
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeMedium
                    font.weight: Font.DemiBold
                    color: t.selected ? Theme.onPrimaryContainer : Theme.surfaceText
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    visible: t.text !== ""
                    text: t.text
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    color: t.selected ? Theme.onPrimaryContainer : Theme.surfaceVariantText
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                }
            }
        }
        MouseArea {
            id: tma
            anchors.fill: parent
            enabled: t.clickable
            cursorShape: t.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: t.clicked()
        }
    }
    // Mini-Vorschau einer Design-Vorlage
    component PresetPreview: Rectangle {
        id: pv
        property var preset
        radius: 14
        clip: true
        color: Theme.surfaceContainerLowest
        Rectangle {   // Fenster
            x: parent.width * 0.16
            y: pv.preset.barTop ? parent.height * 0.26 : parent.height * 0.12
            width: parent.width * 0.68
            height: parent.height * 0.56
            radius: pv.preset.radius * 0.6
            color: Theme.surfaceContainerHigh
            Rectangle {
                x: 8; y: 8
                width: parent.width * 0.4; height: 6; radius: 3
                color: Theme.primary
            }
        }
        Rectangle {   // Leiste
            readonly property real m: pv.preset.floating ? 8 : 0
            x: m
            width: parent.width - 2 * m
            height: pv.preset.barTop ? 12 : 16
            y: pv.preset.barTop ? m : parent.height - height - m
            radius: pv.preset.floating ? height / 2 : 0
            color: Theme.surfaceContainerHighest
            Row {
                anchors.centerIn: parent
                spacing: 4
                Repeater {
                    model: 4
                    Rectangle {
                        width: pv.preset.bigIcons ? 9 : 7
                        height: width
                        radius: width / 2
                        color: index === 0 ? Theme.primary : Theme.outline
                    }
                }
            }
        }
    }


    LazyLoader {
        active: root.showing

        DFloatingWindow {
            id: win
            title: "Willkommen bei Kiesel OS"
            implicitWidth: 920
            implicitHeight: 640
            minimumSize: Qt.size(760, 560)
            surfaceColor: Theme.surfaceContainer
            visible: true
            onVisibleChanged: if (!visible) root.showing = false

            // ---------- Seiten ----------
            Item {
                id: body
                anchors.fill: parent
                anchors.margins: 36
                anchors.bottomMargin: 96

                Loader {
                    id: pageLoader
                    anchors.fill: parent
                    sourceComponent: [pWelcome, pMode, pWallpaper, pDesign, pConnect, pTour, pApps][root.page]
                    onSourceComponentChanged: {
                        opacity = 0;
                        enter.restart();
                    }
                    ParallelAnimation {
                        id: enter
                        NumberAnimation { target: pageLoader; property: "opacity"; from: 0; to: 1; duration: 260; easing.type: Easing.OutCubic }
                        NumberAnimation { target: pageLoader; property: "anchors.leftMargin"; from: 28; to: 0; duration: 320; easing.type: Easing.OutCubic }
                    }
                }
            }

            // Fortschritt und Knöpfe
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 40
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 44
                spacing: 8
                Repeater {
                    model: root.pageCount
                    Rectangle {
                        width: index === root.page ? 28 : 10
                        height: 10
                        radius: 5
                        color: index === root.page ? Theme.primary : Theme.outlineVariant
                        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    }
                }
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 36
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 28
                spacing: 12
                Btn {
                    visible: root.page > 0
                    filled: false
                    text: "Zurück"
                    onClicked: root.page--
                }
                Btn {
                    text: root.page === 0 ? "Los geht’s" : root.page === root.pageCount - 1 ? "Fertig" : "Weiter"
                    icon: root.page === root.pageCount - 1 ? "check" : "arrow_forward"
                    onClicked: root.page === root.pageCount - 1 ? root.finish() : root.page++
                }
            }
            Btn {
                anchors.left: parent.left
                anchors.leftMargin: 28
                anchors.top: parent.top
                anchors.topMargin: 20
                visible: root.page === 0
                filled: false
                text: "Überspringen"
                onClicked: root.finish()
            }

            // 0 – Willkommen
            Component {
                id: pWelcome
                Item {
                    Column {
                        anchors.centerIn: parent
                        width: Math.min(parent.width, 560)
                        spacing: 18
                        DMaterialShape {
                            id: logoShape
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 150
                            height: 150
                            shape: "cookie12"
                            color: Theme.primaryContainer
                            respectThemeShape: false
                            RotationAnimation on rotation { from: 0; to: 360; duration: 40000; loops: Animation.Infinite }
                            Image {
                                anchors.centerIn: parent
                                width: 84
                                height: 84
                                rotation: -logoShape.rotation
                                source: "file:///usr/share/icons/hicolor/scalable/apps/kiesel-logo.svg"
                                sourceSize: Qt.size(168, 168)
                                fillMode: Image.PreserveAspectFit
                                layer.enabled: true
                                layer.effect: MultiEffect {
                                    colorization: 1
                                    colorizationColor: Theme.onPrimaryContainer
                                }
                            }
                        }
                        Headline {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 44
                            text: "Willkommen bei Kiesel OS"
                        }
                        Label {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            color: Theme.surfaceVariantText
                            font.pixelSize: Theme.fontSizeLarge
                            text: "In ein paar Schritten sieht alles so aus, wie du es magst. Alles, was du hier wählst, kannst du später in den Einstellungen ändern."
                        }
                    }
                }
            }

            // 1 – Hell oder dunkel
            Component {
                id: pMode
                Column {
                    spacing: 10
                    Headline { width: parent.width; text: "Hell oder dunkel?" }
                    Label { width: parent.width; color: Theme.surfaceVariantText; text: "Die Farben kommen automatisch aus deinem Hintergrundbild (Material You)." }
                    Item { width: 1; height: 18 }
                    Row {
                        spacing: 24
                        anchors.horizontalCenter: parent.horizontalCenter
                        Repeater {
                            model: [{ light: true, name: "Hell", icon: "light_mode" }, { light: false, name: "Dunkel", icon: "dark_mode" }]
                            Rectangle {
                                id: modeCard
                                required property var modelData
                                readonly property bool sel: SessionData.isLightMode === modelData.light
                                width: 300
                                height: 300
                                radius: 32
                                color: sel ? Theme.primaryContainer : Theme.surfaceContainerHigh
                                border.width: sel ? 3 : 0
                                border.color: Theme.primary
                                Behavior on color { ColorAnimation { duration: 200 } }
                                Rectangle {
                                    x: 24; y: 24
                                    width: parent.width - 48
                                    height: 180
                                    radius: 20
                                    color: modeCard.modelData.light ? "#f4f4ec" : "#1a1c18"
                                    Rectangle { x: 18; y: 18; width: 110; height: 12; radius: 6; color: modeCard.modelData.light ? "#3d6930" : "#a6d394" }
                                    Rectangle { x: 18; y: 42; width: 170; height: 10; radius: 5; color: modeCard.modelData.light ? "#c4c8bb" : "#44483f" }
                                    Rectangle { x: 18; y: 62; width: 140; height: 10; radius: 5; color: modeCard.modelData.light ? "#c4c8bb" : "#44483f" }
                                    Rectangle {
                                        anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 16
                                        width: 56; height: 56; radius: 18
                                        color: modeCard.modelData.light ? "#bcf0ae" : "#3d6930"
                                    }
                                }
                                Row {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 34
                                    spacing: 10
                                    DIcon { name: modeCard.modelData.icon; size: 26; filled: true; color: modeCard.sel ? Theme.onPrimaryContainer : Theme.surfaceText }
                                    Text {
                                        text: modeCard.modelData.name
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeLarge
                                        font.weight: Font.DemiBold
                                        color: modeCard.sel ? Theme.onPrimaryContainer : Theme.surfaceText
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Theme.setLightMode(modeCard.modelData.light, true, true)
                                }
                            }
                        }
                    }
                }
            }

            // 2 – Hintergrund
            Component {
                id: pWallpaper
                Column {
                    spacing: 10
                    Headline { width: parent.width; text: "Dein Hintergrund" }
                    Label { width: parent.width; color: Theme.surfaceVariantText; text: "Tippe auf ein Bild. Farben, Symbole und Widgets passen sich sofort an." }
                    Item { width: 1; height: 8 }
                    FolderListModel {
                        id: walls
                        folder: "file:///usr/share/backgrounds/kiesel"
                        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp"]
                        showDirs: false
                    }
                    GridView {
                        id: grid
                        width: parent.width
                        height: 330
                        cellWidth: width / 3
                        cellHeight: 165
                        clip: true
                        model: walls
                        delegate: Item {
                            required property string filePath
                            width: grid.cellWidth
                            height: grid.cellHeight
                            readonly property bool sel: SessionData.wallpaperPath === filePath
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 8
                                radius: 22
                                color: Theme.primary
                                visible: parent.sel
                            }
                            Image {
                                id: wimg
                                anchors.fill: parent
                                anchors.margins: parent.sel ? 13 : 8
                                source: "file://" + parent.filePath
                                sourceSize: Qt.size(400, 240)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                Behavior on anchors.margins { NumberAnimation { duration: 160 } }
                            }
                            DIcon {
                                visible: parent.sel
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 20
                                name: "check_circle"
                                filled: true
                                size: 28
                                color: Theme.primary
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: SessionData.setWallpaper(parent.filePath)
                            }
                        }
                    }
                    Btn {
                        filled: false
                        icon: "add_photo_alternate"
                        text: "Eigenes Bild wählen"
                        onClicked: root.run(["dms", "ipc", "call", "settings", "openWith", "personalization"])
                    }
                }
            }

            // 3 – Design-Vorlage
            Component {
                id: pDesign
                Column {
                    spacing: 10
                    Headline { width: parent.width; text: "Wähle ein Design" }
                    Label { width: parent.width; color: Theme.surfaceVariantText; text: "Eine Vorlage stellt Leiste, Ecken, Abstände und Farbstil auf einmal ein. Danach kannst du in den Einstellungen alles einzeln ändern." }
                    Item { width: 1; height: 8 }
                    Grid {
                        columns: 2
                        spacing: 16
                        width: parent.width
                        Repeater {
                            model: Presets.LIST
                            Rectangle {
                                id: pc
                                required property var modelData
                                readonly property bool sel: root.currentPreset === modelData.id
                                width: (parent.width - 16) / 2
                                height: 168
                                radius: 26
                                color: sel ? Theme.primaryContainer : Theme.surfaceContainerHigh
                                border.width: sel ? 2 : 0
                                border.color: Theme.primary
                                Behavior on color { ColorAnimation { duration: 180 } }
                                PresetPreview {
                                    x: 16; y: 16
                                    width: 190
                                    height: parent.height - 32
                                    preset: pc.modelData
                                }
                                Column {
                                    x: 222
                                    width: parent.width - 238
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 6
                                    Row {
                                        spacing: 8
                                        Text {
                                            text: pc.modelData.name
                                            font.family: Theme.displayFontFamily
                                            font.pixelSize: Theme.fontSizeXLarge
                                            font.weight: Font.DemiBold
                                            color: pc.sel ? Theme.onPrimaryContainer : Theme.surfaceText
                                        }
                                        DIcon {
                                            visible: pc.sel
                                            anchors.verticalCenter: parent.verticalCenter
                                            name: "check_circle"
                                            filled: true
                                            size: 22
                                            color: Theme.primary
                                        }
                                    }
                                    Text {
                                        width: parent.width
                                        text: pc.modelData.text
                                        wrapMode: Text.WordWrap
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeSmall
                                        color: pc.sel ? Theme.onPrimaryContainer : Theme.surfaceVariantText
                                    }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.applyPreset(pc.modelData.id)
                                }
                            }
                        }
                    }
                }
            }

            // 4 – Verbindungen
            Component {
                id: pConnect
                Column {
                    spacing: 10
                    Headline { width: parent.width; text: "Verbinden" }
                    Label { width: parent.width; color: Theme.surfaceVariantText; text: "Internet, Bluetooth-Geräte und dein Handy. Das geht auch später über die Schnellleisten unten rechts." }
                    Item { width: 1; height: 8 }
                    Tile {
                        width: parent.width; height: 92
                        icon: NetworkService.wifiConnected || NetworkService.currentWifiSSID ? "wifi" : "wifi_off"
                        title: NetworkService.currentWifiSSID ? "WLAN: " + NetworkService.currentWifiSSID : "WLAN einrichten"
                        text: NetworkService.currentWifiSSID ? "Verbunden. Tippen für andere Netze." : "Tippen, um ein Netz auszuwählen."
                        selected: !!NetworkService.currentWifiSSID
                        onClicked: root.run(["dms", "ipc", "call", "settings", "openWith", "network_wifi"])
                    }
                    Tile {
                        width: parent.width; height: 92
                        icon: "bluetooth"
                        title: "Bluetooth"
                        text: "Kopfhörer, Maus oder Lautsprecher koppeln. Ihr Akkustand erscheint danach im Kopfhörer-Widget."
                        selected: BluetoothService.enabled
                        onClicked: root.run(["dms", "ipc", "call", "control-center", "open"])
                    }
                    Tile {
                        width: parent.width; height: 112
                        icon: "smartphone"
                        title: "Dein Handy verbinden"
                        text: "Installiere auf dem Handy die App „KDE Connect“ (Play Store), dann tippe hier. Danach siehst du Benachrichtigungen und den Akku am Laptop, teilst Dateien und die Zwischenablage und kannst das Handy klingeln lassen."
                        onClicked: root.run(["kiesel-handy", "einrichten"])
                    }
                }
            }

            // 5 – Bedienung
            Component {
                id: pTour
                Column {
                    spacing: 10
                    Headline { width: parent.width; text: "So bedienst du Kiesel OS" }
                    Label { width: parent.width; color: Theme.surfaceVariantText; text: "Die wichtigsten Gesten und Tasten. Alle Tastenkürzel zeigt dir jederzeit Strg + Alt + /." }
                    Item { width: 1; height: 6 }
                    Grid {
                        columns: 3
                        spacing: 12
                        width: parent.width
                        Repeater {
                            model: [
                                { i: "swipe_up", t: "3 Finger nach oben", x: "Übersicht aller Fenster" },
                                { i: "swipe", t: "3 Finger zur Seite", x: "Arbeitsfläche wechseln" },
                                { i: "apps", t: "4 Finger nach oben", x: "App-Übersicht (Launcher)" },
                                { i: "keyboard_command_key", t: "Super-Taste", x: "Launcher öffnen und suchen" },
                                { i: "splitscreen_left", t: "Alt + [  /  Alt + ]", x: "Fenster links / rechts andocken" },
                                { i: "fullscreen", t: "Alt + =", x: "Fenster maximieren" },
                                { i: "content_paste", t: "Super + V", x: "Zwischenablage-Verlauf" },
                                { i: "screenshot_region", t: "Strg + Umschalt + F5", x: "Bildschirmfoto (Bereich)" },
                                { i: "tune", t: "Alt + Umschalt + S", x: "Schnelleinstellungen" }
                            ]
                            Tile {
                                required property var modelData
                                width: (parent.width - 24) / 3
                                height: 92
                                clickable: false
                                icon: modelData.i
                                title: modelData.t
                                text: modelData.x
                            }
                        }
                    }
                    Btn {
                        filled: false
                        icon: "keyboard"
                        text: "Alle Tastenkürzel zeigen"
                        onClicked: root.run(["dms", "ipc", "call", "keybinds", "toggle", "hyprland"])
                    }
                }
            }

            // 6 – Apps und Sicherheit
            Component {
                id: pApps
                Column {
                    spacing: 10
                    Headline { width: parent.width; text: "Apps und Sicherheit" }
                    Label { width: parent.width; color: Theme.surfaceVariantText; text: "Alles bereit. Hier findest du die wichtigsten Helfer, sie sind auch im Launcher." }
                    Item { width: 1; height: 6 }
                    Grid {
                        columns: 2
                        spacing: 12
                        width: parent.width
                        Repeater {
                            model: [
                                { i: "shopping_bag", t: "Bazaar", x: "App-Store für Spotify, Discord, GIMP, Steam …", c: ["bazaar"] },
                                { i: "install_desktop", t: "Apps installieren", x: "Alle Arch- und AUR-Programme mit paru", c: ["kiesel-apps"] },
                                { i: "deployed_code", t: "Gear Lever", x: "Heruntergeladene AppImages per Doppelklick", c: ["flatpak", "run", "it.mijorus.gearlever"] },
                                { i: "system_update", t: "Updates", x: "Ein Pfeil in der Leiste zeigt neue Updates an", c: ["dms", "ipc", "call", "systemupdater", "open"] },
                                { i: "history", t: "Zurücksetzen", x: "Vor jedem Update wird der alte Stand gesichert", c: ["kiesel-zuruecksetzen"] },
                                { i: "help", t: "Hilfe", x: "Anleitungen und Antworten auf Deutsch", c: ["kiesel-hilfe"] }
                            ]
                            Tile {
                                required property var modelData
                                width: (parent.width - 12) / 2
                                height: 88
                                icon: modelData.i
                                title: modelData.t
                                text: modelData.x
                                onClicked: root.run(modelData.c)
                            }
                        }
                    }
                }
            }
        }
    }
}
