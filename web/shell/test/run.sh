#!/usr/bin/env bash
# Startet die Kiesel-Shell ohne Bildschirm (sway headless) und macht Bildschirmfotos.
# Läuft im archlinux-Container der GitHub-Action. Ergebnisse landen in $OUT.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../../.." && pwd)"
OUT="${OUT:-$repo/shell-test-out}"
mkdir -p "$OUT"

export HOME=/tmp/kieseltest-home
export XDG_RUNTIME_DIR=/tmp/kieseltest-run
rm -rf "$HOME" "$XDG_RUNTIME_DIR"
mkdir -p "$HOME/Bilder" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
export XDG_PICTURES_DIR="$HOME/Bilder"
export LANG=de_DE.UTF-8 LC_ALL=de_DE.UTF-8

wall="$HOME/wald.png"
cp "$repo/profile/airootfs/usr/share/backgrounds/kiesel/wald.png" "$wall"
cp "$repo"/profile/airootfs/usr/share/backgrounds/kiesel/*.png "$HOME/Bilder/"

bash "$repo/web/shell/install-plugins.sh" /etc/xdg/quickshell/dms-plugins

cat > "$HOME/sway.conf" <<CONF
output HEADLESS-1 resolution 1920x1080 scale 1
default_border none
CONF

export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
export QT_QUICK_BACKEND=software QS_DISABLE_CRASH_HANDLER=1

shot() { # Name, Wartezeit
    sleep "$2"
    grim "$OUT/$1.png" && echo "Bild: $1.png"
}

run_round() { # Name, Farbvariante
    local name="$1" variant="${2:-}"
    python3 "$here/gen-config.py" "$HOME" "$wall" "$variant"
    dbus-run-session -- bash -c '
        sway -c "$HOME/sway.conf" -d >"$OUT/sway-'"$name"'.log" 2>&1 &
        for i in $(seq 1 50); do ls "$XDG_RUNTIME_DIR"/wayland-* >/dev/null 2>&1 && break; sleep 0.2; done
        export WAYLAND_DISPLAY=$(basename "$(ls "$XDG_RUNTIME_DIR"/wayland-? | head -1)")
        export SWAYSOCK=$(ls "$XDG_RUNTIME_DIR"/sway-ipc.* 2>/dev/null | head -1)
        echo "Wayland: $WAYLAND_DISPLAY"
        dms run >"$OUT/shell-'"$name"'.log" 2>&1 &
        sleep 40
        grim "$OUT/'"$name"'.png" && echo "Bild: '"$name"'.png"
        if [ "'"$name"'" = "desktop" ]; then
            dms ipc call settings open >/dev/null 2>&1; sleep 6
            grim "$OUT/einstellungen.png"
            dms ipc call settings close >/dev/null 2>&1
            dms ipc call control-center open >/dev/null 2>&1 || dms ipc call control-center toggle >/dev/null 2>&1; sleep 4
            grim "$OUT/schnelleinstellungen.png"
        fi
        dms kill >/dev/null 2>&1; pkill -x qs; pkill -x quickshell; true
        sleep 2
        swaymsg exit >/dev/null 2>&1 || true
    '
}

run_round desktop ""
run_round neutral surface
run_round kraeftig strong

# Fehler aus den Kiesel-Widgets herausfiltern
grep -hiE "kiesel|qml|ReferenceError|TypeError|Cannot|is not|unavailable|Error" "$OUT"/shell-*.log | sort | uniq -c | sort -rn > "$OUT/fehler.txt" || true
echo "---- Meldungen mit kiesel ----"
grep -i kiesel "$OUT/fehler.txt" | head -80 || true
