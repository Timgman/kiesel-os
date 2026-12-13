# Kiesel OS Web

Die browserzentrierte Variante von Kiesel OS: bedient sich wie ChromeOS, sieht aus wie ein Pixel-Handy
(Material You / Material 3 Expressive), läuft auf Arch Linux und bleibt komplett anpassbar.
Gebaut für das **ASUS Vivobook (Ryzen 3 3200U, Radeon Vega 3, 20 GB RAM)**.

* **Hyprland** als Fenstermanager mit Pixel-Animationen, Fenster frei verschiebbar wie bei ChromeOS
* **Kiesel-Shell** (Dux Modular Shell, Open Source, MIT): Leiste unten mit Launcher links, Apps mittig, Status rechts,
  Schnelleinstellungen wie am Pixel, Benachrichtigungen, Sperrbildschirm, Einstellungen-App
* **Farben aus dem Hintergrundbild** (Material You) für Shell, Apps, Symbole und Anmeldebildschirm
* **15 Desktop-Widgets** im Pixel-Stil, jedes mit eigener Farbe, Form und Deckkraft (siehe unten)
* **Themed Icons** wie am Pixel: einfarbige Symbole auf Kacheln in den Farben des Hintergrunds
* **Chromium** (Open Source) als Mittelpunkt, **Web-Apps** (Gmail, YouTube, Drive, Docs, Kalender) in eigenen Fenstern
* **Apps installieren** ohne Terminal: App-Store **Bazaar** (Flathub) und **Apps installieren** (Arch + AUR mit paru), dazu **Gear Lever** für AppImages
* **Willkommen-App** beim ersten Start: Hell/Dunkel, Hintergrund, Design-Vorlagen (Pixel, ChromeOS, Kompakt, Verspielt), Verbindungen und Tour
* **Sicherungspunkte**: Btrfs + Snapper, vor/nach jedem Update automatisch; alte Stände im GRUB-Startmenü und App **Zurücksetzen**
* **Update-Hinweis** in der Leiste (System, AUR, Flatpak), **Handy verbinden** mit KDE Connect, **Drucker** ohne Treiber (CUPS + Avahi)
* Touchpad-Gesten wie ChromeOS (3 Finger hoch: Übersicht, 4 Finger hoch: Launcher)
* Schlanke Apps im Material-/Adwaita-Stil: Dateien, Terminal, Texteditor, Bilder, PDF, Rechner, Kamera, Video, Musik

Es werden keine Google-Logos oder anderen proprietären Assets verwendet. Die Schrift Google Sans Flex steht unter
der freien OFL-Lizenz und kommt mit der Shell. Kiesel OS Web ist kein ChromeOS und gibt sich auch nicht dafür aus.

## Aufbau

| Teil | Was | Wo im Projekt |
|---|---|---|
| Fenstermanager | Hyprland (Lua-Konfiguration) | `airootfs/etc/skel/.config/hypr/` |
| Shell | `dux-shell` aus den Arch-Paketen | Voreinstellungen: `airootfs/etc/skel/.config/dms/settings.json` |
| Widgets | Kiesel-Widgets als Shell-Plugins | `shell/plugins/kiesel*/` |
| Anmeldung | greetd + DMS-Greeter (AUR, wird beim Bau mitgebaut) | `airootfs/usr/local/bin/kiesel-greetd-config` |
| AUR-Pakete | paru, Anmeldebildschirm | `aur.txt` |
| Pakete | alles aus den offiziellen Repos | `packages.txt` |
| Willkommen + Design-Vorlagen | Shell-Plugin (Hintergrunddienst) | `shell/plugins/kieselWelcome/` (`Presets.js`) |
| Installation | Btrfs-Unterbereiche, Snapper, GRUB mit grub-btrfs | `airootfs/usr/local/bin/kiesel-install`, Test: `test/install-test.sh` |

## ISO bauen

**Auf GitHub (empfohlen):** Reiter **Actions → „ISO bauen (Web)“ → „Run workflow“**. Nach ca. 30–45 Minuten
unter dem Lauf das Artifact **kieselos-web-iso** herunterladen und entpacken. Der Bau startet nur auf Knopfdruck.

**Mit Docker:** `sudo bash ./web/build-docker.sh` → ISO liegt in `web/out/`.
**Auf Arch Linux:** `sudo pacman -S archiso && sudo bash ./web/build.sh`.

**Oberfläche testen ohne ISO:** Der Workflow **„Shell testen (Web)“** startet die Shell auf GitHub ohne Bildschirm,
macht Bildschirmfotos und prüft die Paketliste. Er läuft automatisch, wenn sich Widgets oder Voreinstellungen ändern.

## Starten und installieren

Genauso wie bei der Hauptvariante (siehe `../README.md`, Abschnitte 3 und 4): Stick mit Rufus im
**DD-Modus** oder mit Ventoy beschreiben, im BIOS (F2) **Secure Boot aus**, mit **Esc** vom Stick starten.
Das Live-System meldet sich automatisch an. Zum Installieren im Launcher **„Kiesel OS installieren“** öffnen
(löscht die gewählte Festplatte komplett, fragt vorher nach).

## Selbst anpassen

Fast alles geht in den **Einstellungen** (<kbd>Super</kbd> + <kbd>,</kbd>). Die Hilfe-App im Launcher erklärt die
wichtigsten Wege. Für Bastler:

| Was | Wo |
|---|---|
| Hintergrund, Farbstil, Hell/Dunkel, Kontrast | Einstellungen → Hintergrundbild & Farben |
| Schrift, Animationen, Ecken, Dichte | Einstellungen → Schriftarten & Bewegung, Interface-Stil |
| Leiste (Position, Inhalte, Transparenz) | Einstellungen → Leiste, Leisten-Widgets |
| Sperrbildschirm (Uhr, Logo, Hintergrund) | Einstellungen → Sperrbildschirm; Logo-Widget „Logo“ |
| Desktop-Widgets | Rechtsklick auf den Desktop oder Einstellungen → Desktop-Widgets |
| Design-Vorlage wechseln | App „Willkommen“ → Design, oder `dms ipc call kiesel-welcome preset kompakt` |
| Tastenkürzel | Einstellungen → Tastenkürzel oder `~/.config/hypr/dms/binds-user.lua` |
| Fensterverhalten (frei / Kacheln) | `~/.config/hypr/kiesel/windows.lua` |
| Animationen auf Hyprland-Ebene | `~/.config/hypr/kiesel/look.lua` |
| Eigene Web-App | in Chromium: Menü ⋮ → **Seite als App installieren**, oder `kiesel-webapp add "Wetter" https://wetter.com` |
| Themed Icons: Stil und Farben | `~/.config/kiesel/icons.conf`, z. B. `style=light`, `radius=30` (Kreis), `tile=#1f2a3a`, `glyph=#bcd3f5` |
| Themed Icons: eigene Zuordnung / Symbole | `~/.config/kiesel/icons/apps.txt` und einfarbige SVGs in `~/.config/kiesel/icons/glyphs/` |
| Themed Icons aus/an | `kiesel-icons --off` · `kiesel-icons --on` |
| Startzustand fürs ISO (Leiste, Widgets, angeheftete Apps) | `airootfs/etc/skel/.config/dms/settings.json`, `airootfs/etc/skel/.local/state/dms/session.json` |
| Vorinstallierte Web-Apps | `airootfs/usr/share/kiesel-web/webapps.txt` |
| Chromium-Startoptionen / Voreinstellungen | `~/.config/chromium-flags.conf` · `airootfs/etc/chromium/policies/recommended/kiesel.json` |
| Pakete | `web/packages.txt` (Repos) und `web/aur.txt` (AUR) – danach ISO neu bauen |

## Kiesel-Widgets

| Widget | Kann |
|---|---|
| Uhr | Stile gestapelt (Pixel-Sperrbildschirm), in einer Form, digital, analog |
| Auf einen Blick | Datum, Wetter und nächster Termin wie beim Pixel |
| Wetter | Temperatur, Zustand, Vorhersage (Open-Meteo) |
| Kalender | Monatsansicht oder nächste Termine |
| Medien | Titel, Cover in Keksform, Wellen-Fortschritt, Steuerung |
| Bluetooth | gekoppelte Geräte antippen zum Verbinden/Trennen |
| Kopfhörer-Akku | Akkuring für verbundene Kopfhörer |
| Akku | Laptop und Bluetooth-Geräte wie das Pixel-Akku-Widget |
| Schnellschalter | WLAN, Bluetooth, Nicht stören, Dunkel, Energiesparen, Ton |
| Lautstärke & Helligkeit | große Pixel-Schieberegler |
| Aufgaben | kleine To-do-Liste |
| Timer | Timer mit Schnellwahl oder Stoppuhr |
| Foto | Bilder aus einem Ordner in einer Material-Form |
| System | Prozessor, Arbeitsspeicher, Speicherplatz |
| Logo | eigenes Logo oder Bild mit Text, auch für den Sperrbildschirm |
| Handy | Akku des Handys (KDE Connect), klingeln lassen, Dateien senden |

Alle haben **Farbe** (Akzent hell/kräftig, Sekundär, Tertiär, Neutral), **Form** (abgerundet, Pille, Keks, Blüte,
Sonne, Kleeblatt, Wolke, Kreis) und **Deckkraft**. Die Einstellungen-Seiten erzeugt `shell/make-settings.py`.
