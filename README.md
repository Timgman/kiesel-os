# Kiesel OS

Ein eigenes, Arch-basiertes Betriebssystem für das **ASUS Vivobook (Ryzen 3 3200U, Radeon Vega 3, 20 GB RAM)**
mit einer Oberfläche im Stil von Material You (wie auf Pixel-Handys mit Android 17):
dynamische Akzentfarben aus dem Hintergrundbild, Pillen-förmige Schnelleinstellungen,
stark gerundete Ecken und klare Typografie.

Das Ergebnis ist ein **Live-ISO**: Du kannst Kiesel OS vom USB-Stick starten und ausprobieren,
ohne etwas zu verändern, und es über das Symbol „Kiesel OS installieren“ fest installieren.

---

## Warum GNOME?

| Option | Pixel-Ähnlichkeit | Aufwand / Stabilität | Fazit |
|---|---|---|---|
| **GNOME** | Schnelleinstellungen sind schon Pillen-Kacheln wie bei Android, runde Formen, Gesten am Touchpad | sehr stabil, gut auf AMD-iGPUs, wenig Pflege | **gewählt** |
| KDE Plasma | sehr anpassbar, Material-Look nur mit vielen Fremd-Themes | stabil, aber Look bricht leicht bei Updates | Alternative |
| Hyprland + eigene Shell | kann Material You fast 1:1 nachbauen | viel Pflege, eher für Bastler, Updates brechen Configs | später als Projekt möglich |

GNOME liefert die Android-ähnliche Grundstruktur direkt mit. Kiesel OS ergänzt:

* **Dynamische Farben**: `kiesel-theme` erzeugt mit [matugen](https://github.com/InioX/matugen) (offizielles Arch-Paket,
  Material-Color-Algorithmus) aus dem Hintergrundbild eine Material-You-Palette und färbt damit
  GNOME Shell, libadwaita-Apps (GTK4) und GTK3-Apps (adw-gtk3). Wechselst du das Hintergrundbild
  oder Hell/Dunkel, passt sich alles nach ca. 1 Sekunde an.
* **Formen**: eigenes Shell-Theme mit 56-px-Pillen in den Schnelleinstellungen, dicken Android-artigen
  Schiebereglern, 24–32 px Radius bei Menüs, Benachrichtigungen und Dialogen, durchsichtiger oberer
  Leiste und einem Dock als Pille (Dash to Dock, GPL-2.0, wird beim Build von GitHub geladen).
* **Themed Icons** wie beim Pixel: `kiesel-icons` erzeugt bei jedem Farbwechsel das Icon-Theme „Kiesel“
  mit einfarbigen Symbolen auf gerundeten Kacheln in den Akzentfarben (Symbole: Material Symbols,
  Apache 2.0). Welche App welches Symbol bekommt, steht in `usr/share/kiesel/themed-icons/apps.txt`;
  alle anderen Apps behalten ihr Papirus-Icon.
* **Schrift & Icons**: Roboto / Roboto Mono (Apache 2.0), Papirus-Icons (GPL-3.0),
  Bibata-Mauszeiger (GPL-3.0, wird beim Build von GitHub geladen).
* **Hintergründe**: vier eigene, frei erzeugte Bilder (Meer, Wald, Sand, Flieder), siehe `tools/make-wallpapers.py`.

Es werden **keine** proprietären Google-Schriften, Logos oder Hintergründe verwendet.

## Hardware-Unterstützung (Vivobook 3200U)

* **Grafik**: Kernel-Treiber `amdgpu` + `mesa`, `vulkan-radeon`, Video-Beschleunigung (VA-API) über Mesa
* **CPU**: `amd-ucode` (Microcode-Updates), `power-profiles-daemon` für Energiemodi
* **WLAN/Bluetooth**: `linux-firmware` (enthält u. a. Realtek RTL8821CE und Intel-Chips, die in Vivobooks verbaut sind), NetworkManager, BlueZ
* **Audio**: PipeWire + WirePlumber, `sof-firmware`
* **RAM**: zram-Swap (bis 8 GB komprimiert im RAM)

---

## Ordnerstruktur

```
kiesel-os/
├── build.sh                 baut das ISO (auf Arch Linux)
├── build-docker.sh          baut das ISO in einem Arch-Container (Linux, WSL2, Docker Desktop)
├── .github/workflows/       baut das ISO auf GitHub (gut für ARM-Rechner)
├── tools/make-wallpapers.py erzeugt die Hintergrundbilder neu
└── profile/
    ├── packages.desktop     Paketliste (Live-System und Installation)
    └── airootfs/            Dateien, die ins System kommen
        ├── usr/local/bin/kiesel-theme        dynamische Farben
        ├── usr/local/bin/kiesel-theme-watch  reagiert auf Wallpaper-Wechsel
        ├── usr/local/bin/kiesel-icons        Themed Icons (Kachel-Icons)
        ├── usr/local/bin/kiesel-install      Installer
        ├── usr/share/kiesel/templates/       Farb-Vorlagen (Shell, GTK4, GTK3)
        └── usr/share/glib-2.0/schemas/       GNOME-Standardeinstellungen
```

`build.sh` nimmt das offizielle archiso-Profil **releng** als Basis (dadurch passt der Bootloader immer
zur installierten archiso-Version) und legt die Kiesel-Dateien darüber.

---

## 1. ISO bauen

Du brauchst einen **x86_64-Rechner** mit ca. 15 GB freiem Platz und Internet. Dein jetziger Laptop
(Windows on ARM) kann x86_64 nur emulieren, daher ist Weg A am bequemsten.

### Weg A: Auf GitHub bauen lassen (empfohlen von einem ARM-Laptop aus)

1. Neues GitHub-Repository anlegen (am besten **öffentlich**, dann zählt das 2,5-GB-ISO nicht zum Speicherkontingent).
2. Den kompletten Ordner `kiesel-os` hochladen (inklusive `.github`).
3. Im Repo: **Actions → „ISO bauen“ → „Run workflow“**.
4. Nach ca. 30–45 Minuten unter dem Lauf das Artifact **kieselos-iso** herunterladen und entpacken.

### Weg B: Mit Docker (Linux, WSL2 auf einem x86-PC, Docker Desktop)

```bash
cd kiesel-os
sudo bash ./build-docker.sh
# ISO liegt danach in ./out/kieselos-JJJJ.MM.TT-x86_64.iso
```

Auf Windows: Docker Desktop installieren, den Ordner in WSL2 öffnen und dort den Befehl ausführen.
Auf deinem ARM-Laptop geht das auch, dauert aber durch Emulation eher 1–3 Stunden.

### Weg C: Direkt auf Arch Linux

```bash
sudo pacman -S archiso
cd kiesel-os
sudo bash ./build.sh
```

Das Skript prüft vor dem Bauen, ob alle Pakete existieren, und bricht mit einer klaren Meldung ab, falls nicht.

---

## 2. In einer virtuellen Maschine testen

Wichtig: die VM im **UEFI-Modus** starten und ihr mindestens **4 GB RAM** und 2 CPUs geben.

**Linux (QEMU):**

```bash
sudo pacman -S qemu-desktop edk2-ovmf      # bzw. Pakete deiner Distribution
qemu-img create -f qcow2 kiesel-test.qcow2 30G
qemu-system-x86_64 -enable-kvm -m 4G -smp 2 -cpu host \
  -bios /usr/share/edk2/x64/OVMF.4m.fd \
  -device virtio-vga-gl -display gtk,gl=on \
  -drive file=kiesel-test.qcow2,if=virtio \
  -cdrom out/kieselos-*.iso -boot d
```

Ohne Festplatte (`-drive` weglassen) testest du nur das Live-System. Mit Festplatte kannst du gefahrlos den Installer ausprobieren.

**Windows auf x86-PC:** VirtualBox → Neue VM „Arch Linux (64-bit)“ → System → **EFI aktivieren** →
Grafik: VMSVGA mit 3D-Beschleunigung → ISO als optisches Laufwerk einhängen.

**Dein ARM-Laptop:** x86-VMs laufen dort nur emuliert (sehr langsam). Besser direkt per USB auf dem Vivobook testen (Live-Modus verändert nichts).

## 3. Per USB auf dem Vivobook testen

1. USB-Stick (mind. 8 GB) beschreiben – **alle Daten auf dem Stick werden gelöscht**:
   * Windows: [Rufus](https://rufus.ie) → ISO wählen → bei Nachfrage **„Im DD-Image-Modus schreiben“**
   * oder [Ventoy](https://www.ventoy.net) installieren und das ISO einfach auf den Stick kopieren
   * Linux: `sudo dd if=out/kieselos-*.iso of=/dev/sdX bs=4M status=progress oflag=sync` (sdX = Stick!)
2. Vivobook ausschalten, Stick einstecken, beim Einschalten **F2** drücken (BIOS):
   **Secure Boot → Disabled**, speichern.
3. Neu starten und **Esc** drücken → Boot-Menü → USB-Stick wählen → „Kiesel OS Live“.
4. Kiesel OS startet direkt in GNOME (Benutzer `live`, ohne Passwort). Prüfe WLAN, Ton,
   Helligkeitstasten, Touchpad, Standby.

Im Live-System bleibt die interne Festplatte unangetastet.

## 4. Fest installieren

Im Live-System links im Dock **„Kiesel OS installieren“** anklicken (oder im Terminal `sudo kiesel-install`).
Der Installer fragt nach Festplatte, Rechnername, Benutzer, Passwort und Zeitzone und
**löscht die gewählte Festplatte komplett** (auch eine vorhandene Windows-Installation).
Vorher musst du den Gerätenamen zur Bestätigung noch einmal eintippen.

Er richtet ein: GPT, 1 GiB EFI-Partition, ext4, systemd-boot, GNOME mit GDM, deinen Benutzer mit sudo-Rechten
und den kompletten Kiesel-Look. Danach Stick abziehen und neu starten.

Updates im installierten System: `sudo pacman -Syu`

---

## Anpassen

* **Farben abschalten / einschalten**: `kiesel-theme --off` bzw. `kiesel-theme --on`
* **Farben sofort neu erzeugen**: `kiesel-theme`
* **Themed Icons abschalten**: `touch ~/.config/kiesel/no-themed-icons && kiesel-theme` (wieder an: Datei löschen, `kiesel-theme`)
* **Weitere Apps als Themed Icon**: Zeile in `usr/share/kiesel/themed-icons/apps.txt` ergänzen und ein Symbol aus
  [Material Symbols](https://fonts.google.com/icons) (Rounded, SVG) nach `themed-icons/glyphs/` legen.
* **Dock**: Einstellungen in der App „Erweiterungen“ → Dash to Dock; Vorgaben in `usr/share/kiesel/dock.gschema.override`.
* **Eigene Hintergründe**: einfach in den Einstellungen → Darstellung ein eigenes Bild wählen, die Farben passen sich an.
* **Formen und Radien**: `profile/airootfs/usr/share/kiesel/templates/gnome-shell.css` (Shell) und `gtk4.css` (Apps).
* **Pakete**: `profile/packages.desktop` – danach ISO neu bauen.
* **Name ändern**: in `build.sh` (`iso_name`, Bootmenü) und `profile/airootfs/etc/hostname`.

## Fehlerbehebung

| Problem | Lösung |
|---|---|
| Bootet nicht vom Stick | Secure Boot aus, Stick mit Rufus im **DD-Modus** neu schreiben |
| Bildschirm friert gelegentlich ein (bekannt bei manchen Ryzen-2000/3000-Mobilchips) | Im Bootmenü `e` drücken bzw. in `/boot/loader/entries/kiesel.conf` an `options` anhängen: `amdgpu.sg_display=0`; hilft das nicht, zusätzlich `idle=nomwait` |
| Shell sieht kaputt/ungestylt aus | `kiesel-theme --off` und ab-/anmelden; Fehler bitte melden, dann passe ich das Theme an |
| Kein WLAN | `nmcli device` zeigt den Chip? Wenn nein: `lspci -k` ausgeben und mir schicken |
| Build: „target not found“ | Paketname hat sich in Arch geändert – Zeile in `profile/packages.desktop` anpassen |

## Lizenzen der Assets

Roboto & Roboto Mono: Apache 2.0 · Noto: OFL 1.1 · Papirus: GPL-3.0 · Bibata: GPL-3.0 · adw-gtk3: LGPL-2.1 ·
Material Symbols: Apache 2.0 · Dash to Dock: GPL-2.0 · matugen: GPL-2.0 · Hintergründe: selbst erzeugt, frei verwendbar. Material Design ist eine öffentlich
dokumentierte Gestaltungsrichtlinie; Kiesel OS übernimmt nur Prinzipien (Farbsystem, Formen), keine Google-Assets.
