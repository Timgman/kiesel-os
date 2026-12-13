#!/usr/bin/env bash
# web/build.sh – baut das ISO von Kiesel OS Web (ChromeOS-artig: Hyprland + Kiesel-Shell + Chromium).
# Läuft auf Arch Linux (oder im Arch-Container, siehe build-docker.sh) als root.
#
#   sudo ./web/build.sh             ISO landet in ./web/out/
#   WORK=/tmp/kw sudo ./web/build.sh   anderes Arbeitsverzeichnis (braucht ~15 GB)
set -Eeuo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)   # .../kiesel-os/web
REPO=$(dirname "$HERE")                                # .../kiesel-os
WORK=${WORK:-$HERE/work}
OUT=${OUT:-$HERE/out}
PROFILE=$WORK/profile
A=$PROFILE/airootfs
RELENG=/usr/share/archiso/configs/releng

info() { echo -e "\e[1m==> $*\e[0m"; }
die()  { echo -e "\e[31mFehler:\e[0m $*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "Bitte als root starten: sudo ./web/build.sh"
command -v pacman >/dev/null || die "Kein Arch Linux. Nutze ./web/build-docker.sh"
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

# ------------------------------------------------------------ 2. AUR-Pakete bauen
# paru (AUR-Helfer) und der Anmeldebildschirm gibt es nur im AUR. Sie werden hier gebaut,
# als lokale Paketquelle ins ISO eingebunden und für den Installer mitgeliefert.
AURREPO=$WORK/aur-repo
mapfile -t AUR < <(grep -vE '^[[:space:]]*(#|$)' "$HERE/aur.txt" 2>/dev/null | tr -d ' \t')
if ((${#AUR[@]})); then
    bash "$HERE/build-aur.sh" "$AURREPO" || die "AUR-Pakete ließen sich nicht bauen (siehe oben)."
    cat >> "$PROFILE/pacman.conf" <<CONF

[kiesel-aur]
SigLevel = Optional TrustAll
Server = file://$AURREPO
CONF
fi

# ------------------------------------------------------------ 3. Pakete
info "Füge Pakete von Kiesel OS Web hinzu…"
{
    grep -vE '^[[:space:]]*(#|$)' "$PROFILE/packages.x86_64"
    grep -vE '^[[:space:]]*(#|$)' "$HERE/packages.txt"
    printf '%s\n' "${AUR[@]}"
} | tr -d ' \t' | sed '/^$/d' | sort -u > "$PROFILE/packages.x86_64.new"
mv "$PROFILE/packages.x86_64.new" "$PROFILE/packages.x86_64"

info "Prüfe, ob alle Pakete in den Repos existieren…"
pacman -Sy --noconfirm --config "$PROFILE/pacman.conf" >/dev/null
mapfile -t ALL < "$PROFILE/packages.x86_64"
if ! err=$(pacman -Sp --config "$PROFILE/pacman.conf" "${ALL[@]}" 2>&1 >/dev/null); then
    echo "$err" | grep -i 'not found\|nicht gefunden' || echo "$err"
    die "Paketliste fehlerhaft (siehe oben). Bitte web/packages.txt anpassen."
fi

# ------------------------------------------------------------ 4. releng-Netzwerk/Autologin entfernen
# releng nutzt iwd + systemd-networkd; Kiesel nutzt NetworkManager und greetd.
info "Passe Dienste an…"
find "$A/etc/systemd/system" \( -name 'iwd.service' -o -name 'systemd-networkd*' \
     -o -name 'sshd.service' \) -type l -print -delete
rm -rf "$A/etc/systemd/system/getty@tty1.service.d" "$A/etc/systemd/network"

# ------------------------------------------------------------ 5. Kiesel-Web-Dateien
info "Kopiere Overlay…"
cp -a "$HERE/airootfs/." "$A/"
install -Dm644 "$HERE/packages.txt" "$A/usr/share/kiesel-web/packages.txt"
if compgen -G "$AURREPO/*.pkg.tar.zst" >/dev/null; then
    mkdir -p "$A/usr/share/kiesel-web/aur"
    cp "$AURREPO"/*.pkg.tar.zst "$A/usr/share/kiesel-web/aur/"
fi

# Hintergrundbilder kommen aus dem Haupt-Profil (gleiche Bilder wie Kiesel OS)
mkdir -p "$A/usr/share/backgrounds/kiesel"
install -m644 "$REPO"/profile/airootfs/usr/share/backgrounds/kiesel/*.png "$A/usr/share/backgrounds/kiesel/"
[[ -f $A/usr/share/backgrounds/kiesel/wald.png ]] || die "Hintergrundbild wald.png fehlt."

# Kiesel-Widgets als Shell-Plugins (für alle Benutzer)
info "Installiere Kiesel-Widgets…"
bash "$HERE/shell/install-plugins.sh" "$A/etc/xdg/quickshell/dms-plugins"

# Flathub-Quelle für den App-Store (wird beim Start bzw. bei der Installation eingetragen)
curl -fsSL https://dl.flathub.org/repo/flathub.flatpakrepo -o "$A/usr/share/kiesel-web/flathub.flatpakrepo" \
    || info "Hinweis: Flathub-Datei nicht geladen – Bazaar richtet Flathub dann selbst ein."

# Web-Apps aus webapps.txt erzeugen
info "Erzeuge Web-Apps…"
bash "$A/usr/local/bin/kiesel-webapp" sync "$A/usr/share/kiesel-web/webapps.txt" "$A/usr/share/applications"

# Themed Icons: Standard-Design. Nach dem Anmelden erzeugt kiesel-icons eine Kopie
# in den Farben des aktuellen Hintergrunds.
info "Erzeuge Themed Icons…"
bash "$A/usr/local/bin/kiesel-icons" --build "$A/usr/share/icons/Kiesel" '#33362f' '#a6d394'
install -m644 "$A"/usr/share/icons/Kiesel/scalable/apps/kiesel-web-*.svg "$A/usr/share/icons/hicolor/scalable/apps/"
mkdir -p "$A/etc/systemd/user/default.target.wants"
ln -sf /etc/systemd/user/kiesel-icons.path "$A/etc/systemd/user/default.target.wants/kiesel-icons.path"

# Anmeldung: greetd (Live-System meldet automatisch an, siehe kiesel-live-setup)
mkdir -p "$A/etc/greetd"

# Dienste aktivieren (Symlinks werden hier erzeugt, nicht im Projektordner)
S=$A/etc/systemd/system
mkdir -p "$S/multi-user.target.wants" "$S/graphical.target.wants" "$S/bluetooth.target.wants"
ln -sf /usr/lib/systemd/system/graphical.target           "$S/default.target"
ln -sf /usr/lib/systemd/system/greetd.service             "$S/display-manager.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service     "$S/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/bluetooth.service          "$S/bluetooth.target.wants/bluetooth.service"
ln -sf /usr/lib/systemd/system/power-profiles-daemon.service "$S/graphical.target.wants/power-profiles-daemon.service"
ln -sf /etc/systemd/system/kiesel-live-setup.service      "$S/multi-user.target.wants/kiesel-live-setup.service"

# ------------------------------------------------------------ 6. Name und Bootmenü
info "Setze Namen und Bootmenü…"
# shellcheck disable=SC2016  # $(date …) soll erst in profiledef.sh ausgewertet werden
sed -i \
    -e 's/^iso_name=.*/iso_name="kieselos-web"/' \
    -e 's/^iso_label=.*/iso_label="KIESELWEB_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"/' \
    -e 's/^iso_publisher=.*/iso_publisher="Kiesel OS"/' \
    -e 's/^iso_application=.*/iso_application="Kiesel OS Web Live und Installer"/' \
    "$PROFILE/profiledef.sh"
cat >> "$PROFILE/profiledef.sh" <<'PERMS'

# --- Kiesel OS Web ---
file_permissions+=(
  ["/usr/local/bin/kiesel-install"]="0:0:755"
  ["/usr/local/bin/kiesel-live-setup"]="0:0:755"
  ["/usr/local/bin/kiesel-webapp"]="0:0:755"
  ["/usr/local/bin/kiesel-icons"]="0:0:755"
  ["/usr/local/bin/kiesel-apps"]="0:0:755"
  ["/usr/local/bin/kiesel-hilfe"]="0:0:755"
  ["/usr/local/bin/kiesel-session-start"]="0:0:755"
  ["/usr/local/bin/kiesel-greetd-config"]="0:0:755"
)
PERMS
grep -rlZ 'Arch Linux install medium' "$PROFILE"/{efiboot,syslinux,grub} 2>/dev/null \
    | xargs -0 -r sed -i 's/Arch Linux install medium/Kiesel OS Web Live/g'

# ------------------------------------------------------------ 7. Bauen
info "Baue ISO (dauert je nach Rechner 15–60 Minuten)…"
mkarchiso -v -w "$WORK/build" -o "$OUT" "$PROFILE"
rm -rf "$WORK/build"

info "Fertig:"
ls -lh "$OUT"/*.iso
