#!/usr/bin/env bash
# web/stage-overlay.sh ZIEL [AUR-REPO] – legt die Kiesel-OS-Web-Dateien in ZIEL ab
# (beim ISO-Bau das airootfs, beim Installationstest das Wurzelverzeichnis /).
set -Eeuo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO=$(dirname "$HERE")
A=${1:?Ziel fehlt}
AURREPO=${2:-}
info() { echo -e "\e[1m==> $*\e[0m"; }
die()  { echo -e "\e[31mFehler:\e[0m $*" >&2; exit 1; }

info "Kopiere Overlay…"
cp -a "$HERE/airootfs/." "$A/"
install -Dm644 "$HERE/packages.txt" "$A/usr/share/kiesel-web/packages.txt"
if [[ -n $AURREPO ]] && compgen -G "$AURREPO/*.pkg.tar.zst" >/dev/null; then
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

