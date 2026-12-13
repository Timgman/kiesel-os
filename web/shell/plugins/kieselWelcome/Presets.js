// Kiesel OS – Design-Vorlagen. Jede Vorlage setzt Shell-Einstellungen, die Leiste und
// Fensterecken/-abstände (Hyprland). Danach lässt sich alles einzeln weiter anpassen.
.pragma library

const STATUS = ["systemTray", "systemUpdate", "music", "notificationButton", "controlCenterButton", "battery"];

const LIST = [
    {
        id: "pixel",
        name: "Pixel",
        text: "Weiche, große Ecken, kräftige Formen und lebendige Farben wie auf dem Pixel.",
        barTop: false, radius: 20, floating: false, bigIcons: true,
        settings: {
            interfaceStyle: "expressive", density: "comfortable", matugenScheme: "scheme-tonal-spot",
            hyprlandLayoutGapsOverride: 6, hyprlandLayoutGapsOutOverride: 10,
            hyprlandLayoutRadiusOverride: 20, hyprlandLayoutBorderSize: 0
        },
        bar: {
            position: 1, leftWidgets: ["launcherButton"], centerWidgets: ["appsDock"],
            rightWidgets: STATUS.concat(["clock"]), attachToScreenEdge: true, squareCorners: true,
            transparency: 0.85, fontScale: 1.05, iconScale: 1.15, widgetStyle: "pills"
        }
    },
    {
        id: "chromeos",
        name: "ChromeOS",
        text: "Ruhiger und schlichter: kleinere Ecken, enge Abstände, durchscheinende Ablage.",
        barTop: false, radius: 10, floating: false, bigIcons: false,
        settings: {
            interfaceStyle: "classic", density: "comfortable", matugenScheme: "scheme-tonal-spot",
            hyprlandLayoutGapsOverride: 4, hyprlandLayoutGapsOutOverride: 6,
            hyprlandLayoutRadiusOverride: 12, hyprlandLayoutBorderSize: 0
        },
        bar: {
            position: 1, leftWidgets: ["launcherButton"], centerWidgets: ["appsDock"],
            rightWidgets: STATUS.concat(["clock"]), attachToScreenEdge: true, squareCorners: true,
            transparency: 0.7, fontScale: 1.0, iconScale: 1.0, widgetStyle: "pills"
        }
    },
    {
        id: "kompakt",
        name: "Kompakt",
        text: "Viel Platz für Fenster: schmale Leiste oben, kleine Abstände, alles etwas dichter.",
        barTop: true, radius: 6, floating: false, bigIcons: false,
        settings: {
            interfaceStyle: "classic", density: "compact", matugenScheme: "scheme-neutral",
            hyprlandLayoutGapsOverride: 3, hyprlandLayoutGapsOutOverride: 4,
            hyprlandLayoutRadiusOverride: 8, hyprlandLayoutBorderSize: 0
        },
        bar: {
            position: 0, leftWidgets: ["launcherButton", "appsDock"], centerWidgets: ["clock"],
            rightWidgets: STATUS, attachToScreenEdge: true, squareCorners: true,
            transparency: 0.95, fontScale: 0.95, iconScale: 0.95, widgetStyle: "pills"
        }
    },
    {
        id: "verspielt",
        name: "Verspielt",
        text: "Schwebende Leiste, extra runde Fenster, große Abstände und knallige Farben.",
        barTop: false, radius: 28, floating: true, bigIcons: true,
        settings: {
            interfaceStyle: "expressive", density: "spacious", matugenScheme: "scheme-expressive",
            hyprlandLayoutGapsOverride: 10, hyprlandLayoutGapsOutOverride: 16,
            hyprlandLayoutRadiusOverride: 28, hyprlandLayoutBorderSize: 0
        },
        bar: {
            position: 1, leftWidgets: ["launcherButton"], centerWidgets: ["appsDock"],
            rightWidgets: STATUS.concat(["clock"]), attachToScreenEdge: false, squareCorners: false,
            transparency: 0.8, fontScale: 1.05, iconScale: 1.2, widgetStyle: "pills"
        }
    }
];

function find(id) {
    for (let i = 0; i < LIST.length; i++)
        if (LIST[i].id === id)
            return LIST[i];
    return null;
}
