# Kiesel OS Web

Die browserzentrierte Variante von Kiesel OS – bedient sich wie ChromeOS, läuft aber auf Arch Linux
und bleibt komplett anpassbar. Gebaut für das **ASUS Vivobook (Ryzen 3 3200U, Radeon Vega 3, 20 GB RAM)**.

* **Leiste unten (Shelf)**: runder Launcher links, angeheftete Apps in der Mitte, WLAN/Ton/Akku/Uhr rechts
* **Launcher**: App-Raster mit Suche, öffnet sich auch mit der **Meta-/Windows-Taste**
* **Chromium** (Open Source) als Mittelpunkt, **Web-Apps** (Gmail, YouTube, Drive, Docs, Kalender) öffnen in eigenen Fenstern
* Akzentfarbe passt sich automatisch dem Hintergrundbild an
* **Themed Icons** wie auf Pixel-Handys: einfarbige Symbole auf gerundeten Kacheln, in der Akzentfarbe des Hintergrunds
* Kleine, schnelle Apps dazu: Dateien, Terminal, Bilder, PDF, Rechner, Screenshots, Software (Flathub)

Es werden keine Google-Logos, -Schriften oder anderen proprietären Assets verwendet.
Kiesel OS Web ist kein ChromeOS und gibt sich auch nicht dafür aus.

## Warum KDE Plasma (und nicht GNOME wie die Hauptvariante)?

| | GNOME + Erweiterungen | **KDE Plasma 6** |
|---|---|---|
| Leiste unten mit Launcher links und Status rechts | nur über Erweiterungen (Dash to Panel, ArcMenu) aus dem AUR, brechen bei Updates | **eingebaut**, offizielle Arch-Pakete |
| Selbst anpassen | begrenzt | Rechtsklick auf die Leiste → alles verschieben, Widgets tauschen |
| Tempo auf Ryzen 3 3200U | gut | gut, Plasma 6 auf Wayland ist schlank |

## ISO bauen

**Auf GitHub (empfohlen):** Reiter **Actions → „ISO bauen (Web)“ → „Run workflow“**. Nach ca. 30–45 Minuten
unter dem Lauf das Artifact **kieselos-web-iso** herunterladen und entpacken. Der Build startet auch
automatisch, sobald sich etwas im Ordner `web/` ändert.

**Mit Docker:** `sudo bash ./web/build-docker.sh` → ISO liegt in `web/out/`.
**Auf Arch Linux:** `sudo pacman -S archiso && sudo bash ./web/build.sh`.

## Starten und installieren

Genauso wie bei der Hauptvariante (siehe `../README.md`, Abschnitte 3 und 4): Stick mit Rufus im
**DD-Modus** oder mit Ventoy beschreiben, im BIOS (F2) **Secure Boot aus**, mit **Esc** vom Stick starten.
Das Live-System meldet sich automatisch an. Zum Installieren in der Leiste ganz links neben dem Launcher
**„Kiesel OS installieren“** anklicken (löscht die gewählte Festplatte komplett, fragt vorher nach).

## Selbst anpassen

| Was | Wo |
|---|---|
| Leiste, Launcher, Uhr direkt ändern | Rechtsklick auf die Leiste → **Bearbeitungsmodus** |
| App an die Leiste heften | im Launcher oder in der Leiste: Rechtsklick → **An Leiste anheften** |
| Eigene Web-App | in Chromium: Menü ⋮ → **Streamen, speichern und teilen → Seite als App installieren**, oder im Terminal `kiesel-webapp add "Wetter" https://wetter.com` |
| Web-Apps auflisten / entfernen | `kiesel-webapp list` · `kiesel-webapp remove "YouTube"` |
| Ein App-Symbol tauschen (per Maus) | Launcher → Rechtsklick auf die App → **Anwendung bearbeiten…** → aufs Symbol klicken |
| Themed Icons: Stil und Farben | `~/.config/kiesel/icons.conf`, z. B. `style=light`, `radius=30` (Kreis), `tile=#1f2a3a`, `glyph=#bcd3f5` – wird sofort übernommen |
| Themed Icons: eigene Zuordnung / eigene Symbole | `~/.config/kiesel/icons/apps.txt` (`Icon-Name  Symbol`) und einfarbige SVGs in `~/.config/kiesel/icons/glyphs/`, danach `kiesel-icons` |
| Themed Icons aus/an | `kiesel-icons --off` · `kiesel-icons --on` |
| Themed Icons fürs ISO | `airootfs/usr/share/kiesel-web/themed-icons/apps.txt` und `glyphs/` (Material Symbols, Apache 2.0) |
| Hell/Dunkel, Farben, Schrift | Systemeinstellungen → Farben & Designs |
| Startzustand des Layouts (angeheftete Apps, Favoriten, Hintergrund) | `airootfs/usr/share/plasma/look-and-feel/org.kiesel.web.desktop/contents/layouts/org.kde.plasma.desktop-layout.js` (oben kommentierte Listen) |
| Layout zurücksetzen | Systemeinstellungen → Farben & Designs → Globales Design → **Kiesel Web** → Anwenden mit Haken bei „Arbeitsflächen- und Fensterlayout“ |
| Vorinstallierte Web-Apps | `airootfs/usr/share/kiesel-web/webapps.txt` |
| Systemweite Standardwerte (Schrift, Symbole, Fensterknöpfe, Browser) | `airootfs/etc/xdg/kdeglobals`, `kwinrc`, `plasmarc`, `mimeapps.list` |
| Chromium-Startoptionen | `~/.config/chromium-flags.conf` (Vorlage: `airootfs/etc/skel/.config/chromium-flags.conf`) |
| Chromium-Voreinstellungen | `airootfs/etc/chromium/policies/recommended/kiesel.json` (nur Empfehlungen, in Chromium änderbar) |
| Pakete | `web/packages.txt` – danach ISO neu bauen |

Programme nachinstallieren im fertigen System: **Software** (Discover, Flathub) oder `sudo pacman -S paket`.
Updates: `sudo pacman -Syu`.

## Gut zu wissen

* **Google-Konto-Sync in Chromium geht nicht.** Google erlaubt die Sync-Schnittstelle nur in seinem eigenen
  Chrome. Gmail, Drive, Docs usw. funktionieren als Websites/Web-Apps ganz normal, Passwörter speichert
  Chromium lokal (im installierten System sicher in KWallet).
* Wer den echten Google Chrome möchte (proprietär): AUR-Paket `google-chrome`. Ist bewusst nicht im ISO.
* **Android-Apps** wie bei ChromeOS gibt es nicht direkt; Waydroid (AUR) wäre ein späteres Bastelprojekt.
* Bekanntes Ryzen-3000-Problem (Bild friert ein): siehe Fehlerbehebung in `../README.md` (`amdgpu.sg_display=0`).

## Ordnerstruktur

```
web/
├── build.sh / build-docker.sh   bauen das ISO (Basis: offizielles archiso-Profil releng)
├── packages.txt                 Paketliste (Live-System und Installation)
└── airootfs/                    Dateien, die ins System kommen
    ├── etc/xdg/                 Plasma-Standardwerte
    ├── etc/sddm.conf.d/         Anmeldebildschirm
    ├── etc/chromium/            Chromium-Voreinstellungen
    ├── usr/local/bin/           kiesel-webapp, kiesel-icons, kiesel-install, kiesel-live-setup
    ├── usr/share/kiesel-web/themed-icons/   Zuordnung App → Symbol, Symbole (SVG)
    └── usr/share/plasma/look-and-feel/org.kiesel.web.desktop/   Layout (Leiste, Launcher)
```

Die Hintergrundbilder werden beim Bauen aus `../profile/airootfs/usr/share/backgrounds/kiesel/` übernommen.
