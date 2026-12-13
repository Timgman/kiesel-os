#!/usr/bin/env bash
# web/build-aur.sh ZIELORDNER – baut die Pakete aus aur.txt (als root auf Arch Linux)
# und legt sie samt Paketdatenbank "kiesel-aur" in ZIELORDNER ab.
set -Eeuo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DEST=${1:?Zielordner fehlt}
mapfile -t AUR < <(grep -vE '^[[:space:]]*(#|$)' "$HERE/aur.txt" 2>/dev/null | tr -d ' \t')
((${#AUR[@]})) || exit 0
mkdir -p "$DEST"
echo "==> Baue AUR-Pakete: ${AUR[*]}"
pacman -Sy --needed --noconfirm base-devel git >/dev/null
id kieselbau >/dev/null 2>&1 || useradd -m kieselbau
install -Dm440 /dev/stdin /etc/sudoers.d/kieselbau <<<'kieselbau ALL=(ALL) NOPASSWD: /usr/bin/pacman'
chown kieselbau "$DEST"
for pkg in "${AUR[@]}"; do
    runuser -u kieselbau -- bash -ec "
        cd ~ && rm -rf '$pkg' && git clone -q 'https://aur.archlinux.org/$pkg.git' && cd '$pkg'
        PKGDEST='$DEST' makepkg -s --noconfirm --needed
    " || { echo "Fehler: AUR-Paket $pkg ließ sich nicht bauen." >&2; exit 1; }
done
rm -f "$DEST"/*-debug-*.pkg.tar.zst
repo-add -q "$DEST/kiesel-aur.db.tar.gz" "$DEST"/*.pkg.tar.zst
ls -lh "$DEST"
