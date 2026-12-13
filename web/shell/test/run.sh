#!/usr/bin/env bash
# Startet die Kiesel-Shell ohne Bildschirm (sway headless) und macht Bildschirmfotos.
# Läuft im archlinux-Container der GitHub-Action. Ergebnisse landen in $OUT.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(cd "$here/../../.." && pwd)"
OUT="${OUT:-$repo/shell-test-out}"
mkdir -p "$OUT"

# Als root: Plugins installieren, dann als normaler Benutzer weitermachen (sway mag kein root)
if [ "$(id -u)" = 0 ]; then
    bash "$repo/web/shell/install-plugins.sh" /etc/xdg/quickshell/dms-plugins
    install -Dm644 "$repo/web/airootfs/usr/share/icons/hicolor/scalable/apps/kiesel-logo.svg" /usr/share/icons/hicolor/scalable/apps/kiesel-logo.svg
    # sway hat Datei-Capabilities, die im Container nicht erlaubt sind
    setcap -r "$(command -v sway)" 2>/dev/null || true
    id tester >/dev/null 2>&1 || useradd -m tester
    chmod -R a+rwX "$OUT"
    chmod -R a+rX "$repo"
    exec runuser -u tester -- env OUT="$OUT" bash "$0"
fi

export HOME=/tmp/kieseltest-home
export XDG_RUNTIME_DIR=/tmp/kieseltest-run
rm -rf "$HOME" "$XDG_RUNTIME_DIR"
mkdir -p "$HOME/Bilder" "$XDG_RUNTIME_DIR" "$HOME/.config"
echo 'XDG_PICTURES_DIR="$HOME/Bilder"' > "$HOME/.config/user-dirs.dirs"
chmod 700 "$XDG_RUNTIME_DIR"
export XDG_PICTURES_DIR="$HOME/Bilder"
export LANG=de_DE.UTF-8 LC_ALL=de_DE.UTF-8

wall="$HOME/wald.png"
cp "$repo/profile/airootfs/usr/share/backgrounds/kiesel/wald.png" "$wall"
cp "$repo"/profile/airootfs/usr/share/backgrounds/kiesel/*.png "$HOME/Bilder/"

cat > "$HOME/sway.conf" <<CONF
output HEADLESS-1 resolution 1920x1080 scale 1
default_border none
CONF

# OpenGL über Mesa (llvmpipe), damit Effekte wie im echten System gezeichnet werden.
# RENDER=software schaltet auf reines Software-Zeichnen um (ohne Effekte).
export WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 QS_DISABLE_CRASH_HANDLER=1
if [ "${RENDER:-gl}" = software ]; then
    export WLR_RENDERER=pixman QT_QUICK_BACKEND=software
else
    export WLR_RENDERER=gles2 LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe
fi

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
        if ! ls "$XDG_RUNTIME_DIR"/wayland-? >/dev/null 2>&1; then echo "sway startet nicht:"; tail -30 "$OUT/sway-'"$name"'.log"; exit 3; fi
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
            dms ipc call control-center close >/dev/null 2>&1 || dms ipc call control-center toggle >/dev/null 2>&1; sleep 2
            dms ipc call launcher open >/dev/null 2>&1 || dms ipc call launcher toggle >/dev/null 2>&1; sleep 4
            grim "$OUT/launcher.png"
            dms ipc call launcher close >/dev/null 2>&1 || dms ipc call launcher toggle >/dev/null 2>&1; sleep 2
            dms ipc call lock demo >/dev/null 2>&1; sleep 5
            grim "$OUT/sperrbildschirm.png"
        fi
        dms kill >/dev/null 2>&1; pkill -x qs; pkill -x quickshell; true
        sleep 2
        swaymsg exit >/dev/null 2>&1 || true
    '
}

run_round desktop "" || { [ $? = 3 ] && [ "${RENDER:-gl}" != software ] && export RENDER=software WLR_RENDERER=pixman QT_QUICK_BACKEND=software && echo "Nutze Software-Zeichnen" && run_round desktop ""; }
run_round neutral surface
run_round kraeftig strong

# Bilder als JPEG in das Protokoll schreiben (zum Ansehen ohne Artefakt-Download)
for f in "$OUT"/*.png; do
    [ -f "$f" ] || continue
    magick "$f" -quality 80 "${f%.png}.jpg"
    echo "===BILD $(basename "${f%.png}").jpg==="
    base64 -w0 "${f%.png}.jpg"; echo
    echo "===ENDE==="
done

# Fehler aus den Kiesel-Widgets herausfiltern
grep -hiE "kiesel|qml|ReferenceError|TypeError|Cannot|is not|unavailable|Error" "$OUT"/shell-*.log | sort | uniq -c | sort -rn > "$OUT/fehler.txt" || true
echo "---- Meldungen mit kiesel ----"
grep -i kiesel "$OUT/fehler.txt" | head -80 || true
echo "---- Anfang Shell-Protokoll ----"
head -60 "$OUT/shell-desktop.log" || true
