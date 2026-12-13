// Kiesel OS – Kalender-Widget: Monatsansicht oder Terminliste
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

DesktopPluginComponent {
    id: root

    minWidth: 220
    minHeight: 200
    property real defaultWidth: 320
    property real defaultHeight: 320

    // month | agenda
    readonly property string mode: pluginData.mode ?? "month"
    readonly property int firstDay: (pluginData.firstDay ?? "monday") === "sunday" ? 0 : 1
    property date shownMonth: new Date()
    property int eventsRevision: 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property date today: clock.date ?? new Date()

    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }

    function eventsFor(d) {
        eventsRevision;
        if (!CalendarService.calendarAvailable)
            return [];
        return CalendarService.getEventsForDate(d);
    }

    readonly property var upcoming: {
        eventsRevision;
        const out = [];
        for (let i = 0; i < 14 && out.length < 6; i++) {
            const d = new Date(today.getFullYear(), today.getMonth(), today.getDate() + i, 12);
            for (const ev of eventsFor(d)) {
                out.push({ day: d, title: ev.title || "Termin", allDay: ev.allDay, start: ev.start, color: ev.color });
                if (out.length >= 6)
                    break;
            }
        }
        return out;
    }

    function reload() {
        if (!CalendarService.calendarAvailable)
            return;
        const y = shownMonth.getFullYear();
        const m = shownMonth.getMonth();
        CalendarService.loadEvents(new Date(y, m - 1, 20), new Date(y, m + 1, 14));
    }

    Component.onCompleted: reload()
    onShownMonthChanged: reload()

    Connections {
        target: CalendarService
        function onEventsByDateChanged() {
            root.eventsRevision++;
        }
    }

    KieselSurface {
        id: surf
        anchors.fill: parent
        variant: root.pluginData.variant ?? "primary"
        shape: root.pluginData.shape ?? "rounded"
        backgroundOpacity: (root.pluginData.backgroundOpacity ?? 100) / 100
    }

    // ---------- Kopfzeile ----------
    Item {
        id: header
        x: 18
        y: 14
        width: root.width - 36
        height: 40

        KieselText {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 96
            display: true
            text: root.mode === "agenda"
                ? Qt.locale().toString(root.today, "dddd, d. MMMM")
                : Qt.locale().toString(root.shownMonth, "MMMM yyyy")
            color: surf.fg
            font.pixelSize: Theme.fontSizeXLarge
            font.weight: Font.Bold
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            visible: root.mode === "month"
            KieselPillButton {
                width: 36
                height: 36
                icon: "chevron_left"
                fg: surf.fg
                color: surf.chip
                onClicked: root.shownMonth = new Date(root.shownMonth.getFullYear(), root.shownMonth.getMonth() - 1, 1, 12)
            }
            KieselPillButton {
                width: 36
                height: 36
                icon: "chevron_right"
                fg: surf.fg
                color: surf.chip
                onClicked: root.shownMonth = new Date(root.shownMonth.getFullYear(), root.shownMonth.getMonth() + 1, 1, 12)
            }
        }
    }

    // ---------- Monatsansicht ----------
    Item {
        id: monthView
        visible: root.mode === "month"
        x: 14
        anchors.top: header.bottom
        anchors.topMargin: 6
        width: root.width - 28
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12

        readonly property date firstCell: {
            const f = new Date(root.shownMonth.getFullYear(), root.shownMonth.getMonth(), 1, 12);
            const diff = (f.getDay() - root.firstDay + 7) % 7;
            f.setDate(f.getDate() - diff);
            return f;
        }
        readonly property real cw: width / 7
        readonly property real ch: (height - 22) / 6

        Repeater {
            model: 7
            KieselText {
                required property int index
                x: index * monthView.cw
                width: monthView.cw
                height: 20
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().dayName((index + root.firstDay) % 7, Locale.NarrowFormat)
                color: surf.subtle
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.DemiBold
            }
        }

        Repeater {
            model: 42
            Item {
                id: cell
                required property int index
                readonly property date day: {
                    const d = new Date(monthView.firstCell);
                    d.setDate(d.getDate() + index);
                    return d;
                }
                readonly property bool inMonth: day.getMonth() === root.shownMonth.getMonth()
                readonly property bool isToday: root.sameDay(day, root.today)
                readonly property bool hasEvents: root.eventsFor(day).length > 0
                x: (index % 7) * monthView.cw
                y: 22 + Math.floor(index / 7) * monthView.ch
                width: monthView.cw
                height: monthView.ch

                DMaterialShape {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height) * 0.92
                    height: width
                    visible: cell.isToday
                    shape: root.pluginData.todayShape ?? "cookie9"
                    color: surf.accent
                    respectThemeShape: false
                }
                KieselText {
                    anchors.centerIn: parent
                    text: cell.day.getDate()
                    color: cell.isToday ? surf.onAccent : surf.fg
                    opacity: cell.inMonth ? 1 : 0.35
                    font.pixelSize: Math.max(10, Math.min(Theme.fontSizeMedium, monthView.ch * 0.42))
                    font.weight: cell.isToday ? Font.Bold : Font.Normal
                }
                Rectangle {
                    visible: cell.hasEvents && !cell.isToday
                    width: 5
                    height: 5
                    radius: 2.5
                    color: surf.accent
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 1
                }
            }
        }
    }

    // ---------- Terminliste ----------
    Column {
        visible: root.mode === "agenda"
        x: 18
        anchors.top: header.bottom
        anchors.topMargin: 10
        width: root.width - 36
        spacing: 8

        KieselText {
            visible: root.upcoming.length === 0
            width: parent.width
            wrapMode: Text.WordWrap
            color: surf.subtle
            text: CalendarService.calendarAvailable ? "Keine Termine in den nächsten zwei Wochen" : "Kein Kalender eingerichtet. Unter Einstellungen → Kalender kannst du einen hinzufügen."
        }

        Repeater {
            model: root.upcoming
            Rectangle {
                required property var modelData
                width: parent.width
                height: 52
                radius: 18
                color: surf.chip
                Rectangle {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 30
                    radius: 3
                    color: modelData.color && modelData.color.length ? modelData.color : surf.accent
                }
                Column {
                    x: 26
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 36
                    KieselText {
                        width: parent.width
                        text: modelData.title
                        color: surf.fg
                        font.weight: Font.DemiBold
                    }
                    KieselText {
                        width: parent.width
                        color: surf.subtle
                        font.pixelSize: Theme.fontSizeSmall
                        text: {
                            const dayText = root.sameDay(modelData.day, root.today) ? "Heute" : Qt.locale().toString(modelData.day, "ddd, d. MMM");
                            if (modelData.allDay || !modelData.start)
                                return dayText + " · ganztägig";
                            return dayText + " · " + Qt.locale().toString(new Date(modelData.start), "HH:mm");
                        }
                    }
                }
            }
        }
    }
}
