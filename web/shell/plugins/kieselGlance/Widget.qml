// Kiesel OS – „Auf einen Blick“ wie beim Pixel: Datum, Wetter, nächster Termin
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 240
    minHeight: 80
    property real defaultWidth: 460
    property real defaultHeight: 110

    readonly property bool showWeather: pluginData.showWeather ?? true
    readonly property bool showEvent: pluginData.showEvent ?? true
    readonly property var w: WeatherService.weather
    property int rev: 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    readonly property date now: clock.date ?? new Date()

    readonly property var nextEvent: {
        rev;
        if (!showEvent || !CalendarService.calendarAvailable)
            return null;
        for (let i = 0; i < 2; i++) {
            const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() + i, 12);
            const evs = CalendarService.getEventsForDate(d).filter(e => e.allDay || !e.end || new Date(e.end) > now);
            if (evs.length)
                return { ev: evs[0], tomorrow: i === 1 };
        }
        return null;
    }

    Component.onCompleted: {
        WeatherService.addRef();
        if (CalendarService.calendarAvailable)
            CalendarService.loadEvents(new Date(now.getFullYear(), now.getMonth(), now.getDate() - 1), new Date(now.getFullYear(), now.getMonth(), now.getDate() + 3));
    }
    Component.onDestruction: WeatherService.removeRef()
    Connections {
        target: CalendarService
        function onEventsByDateChanged() {
            root.rev++;
        }
    }

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "surface"
        shape: root.pluginData.shape ?? "pill"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 0) / 100
    }
    readonly property color fg: surf.backgroundOpacity < 0.3 ? "white" : surf.fg
    readonly property real k: Math.min(1.4, root.height / 110)

    Column {
        anchors.verticalCenter: parent.verticalCenter
        x: 24
        width: root.width - 48
        spacing: 6 * root.k

        KieselText {
            width: parent.width
            display: true
            text: root.nextEvent ? root.nextEvent.ev.title : Qt.locale().toString(root.now, "dddd, d. MMMM")
            color: root.fg
            style: Text.Raised
            styleColor: Qt.rgba(0, 0, 0, surf.backgroundOpacity < 0.3 ? 0.25 : 0)
            font.pixelSize: Theme.fontSizeXXLarge * root.k
            font.weight: Font.Medium
        }
        Row {
            spacing: 14
            Row {
                spacing: 6
                visible: root.nextEvent !== null
                DIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "event"
                    size: 20 * root.k
                    color: root.fg
                }
                KieselText {
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.fg
                    font.pixelSize: Theme.fontSizeLarge * root.k
                    text: {
                        const n = root.nextEvent;
                        if (!n)
                            return "";
                        const day = n.tomorrow ? "Morgen" : "Heute";
                        return n.ev.allDay || !n.ev.start ? day : day + ", " + Qt.locale().toString(new Date(n.ev.start), "HH:mm");
                    }
                }
            }
            Row {
                spacing: 6
                visible: root.showWeather && root.w && root.w.available
                DIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: WeatherService.getWeatherIcon(root.w.wCode, root.w.isDay)
                    size: 22 * root.k
                    filled: true
                    color: root.fg
                }
                KieselText {
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.fg
                    font.pixelSize: Theme.fontSizeLarge * root.k
                    text: (SettingsData.useFahrenheit ? root.w.tempF : root.w.temp) + "°"
                }
            }
            KieselText {
                visible: root.nextEvent !== null
                color: root.fg
                opacity: 0.85
                font.pixelSize: Theme.fontSizeLarge * root.k
                text: Qt.locale().toString(root.now, "ddd, d. MMM")
            }
        }
    }
}
