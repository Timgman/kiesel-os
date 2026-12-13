// Kiesel OS Web – Standard-Layout (ChromeOS-artig)
//
// Wird beim ERSTEN Anmelden eines Benutzers ausgeführt. Später zurücksetzen:
//   Systemeinstellungen → Farben & Designs → Globales Design → "Kiesel Web"
//   → Anwenden mit Haken bei "Arbeitsflächen- und Fensterlayout".
//
// Alles hier lässt sich auch ohne diese Datei per Rechtsklick auf die Leiste
// ("Bearbeitungsmodus") ändern. Diese Datei bestimmt nur den Startzustand.

// ---- Einstellungen, die du leicht anpassen kannst ----------------------------
const wallpaper = "file:///usr/share/wallpapers/kiesel-meer.png";

// Angeheftete Apps in der Leiste (Reihenfolge = Anzeige). Namen = .desktop-Dateien
// aus /usr/share/applications bzw. ~/.local/share/applications.
var pinned = [
    "chromium.desktop",
    "org.kde.dolphin.desktop",
    "kiesel-webapp-mail.desktop",
    "kiesel-webapp-youtube.desktop",
    "kiesel-webapp-drive.desktop",
    "kiesel-webapp-docs.desktop",
    "systemsettings.desktop",
];

// Favoriten oben im Launcher
var favorites = [
    "chromium.desktop",
    "org.kde.dolphin.desktop",
    "kiesel-webapp-mail.desktop",
    "kiesel-webapp-youtube.desktop",
    "kiesel-webapp-drive.desktop",
    "kiesel-webapp-docs.desktop",
    "kiesel-webapp-calendar.desktop",
    "org.kde.gwenview.desktop",
    "org.kde.kcalc.desktop",
    "org.kde.discover.desktop",
    "org.kde.konsole.desktop",
    "systemsettings.desktop",
];
// ------------------------------------------------------------------------------

// Im Live-System liegt der Installer vorn in der Leiste
if (applicationExists("kiesel-install.desktop")) {
    pinned.unshift("kiesel-install.desktop");
}

var panel = new Panel;
panel.location = "bottom";
panel.height = 2 * Math.ceil(gridUnit * 2.75 / 2);
panel.hiding = "none";

// Launcher ganz links: rundes Symbol, Raster mit Suche (Meta/"Windows"-Taste öffnet ihn)
var launcher = panel.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "kiesel-launcher");
launcher.writeConfig("favorites", favorites.join(","));
launcher.writeConfig("favoritesDisplay", 0);     // 0 = Raster
launcher.writeConfig("applicationsDisplay", 0);  // 0 = Raster
launcher.writeConfig("showActionButtonCaptions", false);
launcher.writeConfig("highlightNewlyInstalledApps", true);

// Angeheftete und laufende Apps in der Mitte
panel.addWidget("org.kde.plasma.panelspacer");
var tasks = panel.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", pinned.map(function (a) { return "applications:" + a; }).join(","));
tasks.writeConfig("fill", false);
tasks.writeConfig("iconSpacing", 2);
tasks.writeConfig("showOnlyCurrentDesktop", false);
panel.addWidget("org.kde.plasma.panelspacer");

// Status rechts: WLAN, Bluetooth, Ton, Akku (Systemabschnitt) und Uhr
panel.addWidget("org.kde.plasma.systemtray");
var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", false);

// Hintergrundbild
var desktopsArray = desktopsForActivity(currentActivity());
for (var j = 0; j < desktopsArray.length; j++) {
    var d = desktopsArray[j];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", wallpaper);
}
