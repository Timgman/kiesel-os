#!/usr/bin/env bash
# build.sh – baut das Kiesel-OS-Live/Installer-ISO.
# Läuft auf Arch Linux (oder im Arch-Container, siehe build-docker.sh) als root.
#
#   sudo ./build.sh            ISO landet in ./out/
#   WORK=/tmp/kw sudo ./build.sh   anderes Arbeitsverzeichnis (braucht ~15 GB)
set -Eeuo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK=${WORK:-$HERE/work}
OUT=${OUT:-$HERE/out}
PROFILE=$WORK/profile
A=$PROFILE/airootfs
RELENG=/usr/share/archiso/configs/releng

info() { echo -e "\e[1m==> $*\e[0m"; }
die()  { echo -e "\e[31mFehler:\e[0m $*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "Bitte als root starten: sudo ./build.sh"
command -v pacman >/dev/null || die "Kein Arch Linux. Nutze ./build-docker.sh"
[[ $(uname -m) == x86_64 ]] || info "Hinweis: kein x86_64-Host – Build läuft emuliert und ist langsam."

if ! command -v mkarchiso >/dev/null; then
    info "Installiere archiso…"
    pacman -Sy --needed --noconfirm archiso
fi
[[ -d $RELENG ]] || die "$RELENG fehlt – archiso-Installation prüfen."

# ------------------------------------------------------------ 1. Basisprofil
info "Kopiere offizielles releng-Profil als Basis…"
rm -rf "$WORK"
mkdir -p "$PROFILE" "$OUT"
cp -a "$RELENG/." "$PROFILE/"

# ------------------------------------------------------------ 2. Pakete
info "Füge Kiesel-Pakete hinzu…"
{
    grep -vE '^[[:space:]]*(#|$)' "$PROFILE/packages.x86_64"
    grep -vE '^[[:space:]]*(#|$)' "$HERE/profile/packages.desktop"
} | tr -d ' \t' | sort -u > "$PROFILE/packages.x86_64.new"
mv "$PROFILE/packages.x86_64.new" "$PROFILE/packages.x86_64"

info "Prüfe, ob alle Pakete in den Repos existieren…"
pacman -Sy --noconfirm >/dev/null
mapfile -t ALL < "$PROFILE/packages.x86_64"
if ! err=$(pacman -Sp --config "$PROFILE/pacman.conf" "${ALL[@]}" 2>&1 >/dev/null); then
    echo "$err" | grep -i 'not found\|nicht gefunden' || echo "$err"
    die "Paketliste fehlerhaft (siehe oben). Bitte profile/packages.desktop anpassen."
fi

# ------------------------------------------------------------ 3. releng-Netzwerk/Autologin entfernen
# releng nutzt iwd + systemd-networkd; Kiesel nutzt NetworkManager und GDM.
info "Passe Dienste an…"
find "$A/etc/systemd/system" \( -name 'iwd.service' -o -name 'systemd-networkd*' \
     -o -name 'sshd.service' \) -type l -print -delete
rm -rf "$A/etc/systemd/system/getty@tty1.service.d" "$A/etc/systemd/network"

# ------------------------------------------------------------ 4. Kiesel-Dateien
info "Kopiere Kiesel-Overlay…"
cp -a "$HERE/profile/airootfs/." "$A/"
install -Dm644 "$HERE/profile/packages.desktop" "$A/usr/share/kiesel/packages.desktop"

# Dienste aktivieren (Symlinks werden hier erzeugt, nicht im Projektordner)
S=$A/etc/systemd/system
mkdir -p "$S/multi-user.target.wants" "$S/graphical.target.wants" "$S/bluetooth.target.wants"
ln -sf /usr/lib/systemd/system/graphical.target           "$S/default.target"
ln -sf /usr/lib/systemd/system/gdm.service                "$S/display-manager.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service     "$S/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/bluetooth.service          "$S/bluetooth.target.wants/bluetooth.service"
ln -sf /usr/lib/systemd/system/power-profiles-daemon.service "$S/graphical.target.wants/power-profiles-daemon.service"
ln -sf /etc/systemd/system/kiesel-live-setup.service      "$S/multi-user.target.wants/kiesel-live-setup.service"

# ------------------------------------------------------------ 5. Mauszeiger (optional)
# Bibata (GPL-3.0, Material-inspiriert) von GitHub; ohne Internet einfach Adwaita.
BIBATA_URL=https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Classic.tar.xz
if curl -fsSL --max-time 60 "$BIBATA_URL" -o "$WORK/bibata.tar.xz"; then
    mkdir -p "$A/usr/share/icons"
    tar -xJf "$WORK/bibata.tar.xz" -C "$A/usr/share/icons"
    if [[ -d $A/usr/share/icons/Bibata-Modern-Classic ]]; then
        sed -i "/^\[org.gnome.desktop.interface\]/a cursor-theme='Bibata-Modern-Classic'" \
            "$A/usr/share/glib-2.0/schemas/90_kiesel.gschema.override"
        info "Bibata-Mauszeiger eingebunden."
    fi
else
    info "Bibata-Download fehlgeschlagen – nutze Standard-Mauszeiger."
fi

# ------------------------------------------------------------ 5b. Dock (optional)
# Dash to Dock (GPL-2.0) als immer erreichbares Dock unten, als Pille gestylt vom
# Kiesel-Shell-Theme. Ohne Internet oder ohne passende GNOME-Version: kein Dock.
DOCK_UUID=dash-to-dock@micxgx.gmail.com
DOCK_URL=https://github.com/ubuntu/dash-to-dock/releases/latest/download/$DOCK_UUID.zip
if curl -fsSL --max-time 60 "$DOCK_URL" -o "$WORK/dock.zip"; then
    shell_major=$(pacman -Si --config "$PROFILE/pacman.conf" gnome-shell 2>/dev/null \
        | sed -nE 's/^Version *: *([0-9]+:)?([0-9]+).*/\2/p' | head -n1)
    DOCK_DIR=$A/usr/share/gnome-shell/extensions/$DOCK_UUID
    rm -rf "$DOCK_DIR"; mkdir -p "$DOCK_DIR"
    bsdtar -xf "$WORK/dock.zip" -C "$DOCK_DIR"
    if [[ -n $shell_major ]] && ! grep -q "\"$shell_major\"" "$DOCK_DIR/metadata.json"; then
        info "Dash to Dock unterstützt GNOME $shell_major nicht – ohne Dock weiter."
        rm -rf "$DOCK_DIR"
    else
        # Schema systemweit ablegen; glib-compile-schemas läuft beim Paket-Install
        install -Dm644 "$DOCK_DIR/schemas/org.gnome.shell.extensions.dash-to-dock.gschema.xml" \
            "$A/usr/share/glib-2.0/schemas/org.gnome.shell.extensions.dash-to-dock.gschema.xml"
        install -Dm644 "$A/usr/share/kiesel/dock.gschema.override" \
            "$A/usr/share/glib-2.0/schemas/91_kiesel-dock.gschema.override"
        chmod -R u=rwX,go=rX "$DOCK_DIR"
        sed -i "s/^enabled-extensions=\['user-theme@gnome-shell-extensions.gcampax.github.com'\]/enabled-extensions=['user-theme@gnome-shell-extensions.gcampax.github.com', '$DOCK_UUID']/" \
            "$A/usr/share/glib-2.0/schemas/90_kiesel.gschema.override"
        info "Dash to Dock (GNOME ${shell_major:-?}) eingebunden."
    fi
else
    info "Dash-to-Dock-Download fehlgeschlagen – ohne Dock weiter."
fi

# ------------------------------------------------------------ 6. Name und Bootmenü
info "Setze Namen und Bootmenü…"
# shellcheck disable=SC2016  # $(date …) soll erst in profiledef.sh ausgewertet werden
sed -i \
    -e 's/^iso_name=.*/iso_name="kieselos"/' \
    -e 's/^iso_label=.*/iso_label="KIESEL_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"/' \
    -e 's/^iso_publisher=.*/iso_publisher="Kiesel OS"/' \
    -e 's/^iso_application=.*/iso_application="Kiesel OS Live und Installer"/' \
    "$PROFILE/profiledef.sh"
cat >> "$PROFILE/profiledef.sh" <<'PERMS'

# --- Kiesel OS ---
file_permissions+=(
  ["/usr/local/bin/kiesel-theme"]="0:0:755"
  ["/usr/local/bin/kiesel-theme-watch"]="0:0:755"
  ["/usr/local/bin/kiesel-icons"]="0:0:755"
  ["/usr/local/bin/kiesel-install"]="0:0:755"
  ["/usr/local/bin/kiesel-live-setup"]="0:0:755"
)
PERMS
grep -rlZ 'Arch Linux install medium' "$PROFILE"/{efiboot,syslinux,grub} 2>/dev/null \
    | xargs -0 -r sed -i 's/Arch Linux install medium/Kiesel OS Live/g'

# ------------------------------------------------------------ 7. Bauen
info "Baue ISO (dauert je nach Rechner 15–60 Minuten)…"
mkarchiso -v -w "$WORK/build" -o "$OUT" "$PROFILE"
rm -rf "$WORK/build"

info "Fertig:"
ls -lh "$OUT"/*.iso
