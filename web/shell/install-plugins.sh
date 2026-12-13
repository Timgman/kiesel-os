#!/usr/bin/env bash
# Installiert die Kiesel-Widgets als Shell-Plugins nach $1
# (im ISO: /etc/xdg/quickshell/dms-plugins). Die gemeinsamen Bausteine aus
# kieselCommon werden in jedes Plugin kopiert, damit jedes für sich lädt.
set -euo pipefail
src="$(cd "$(dirname "$0")/plugins" && pwd)"
dest="${1:?Zielordner fehlt}"
mkdir -p "$dest"
for dir in "$src"/kiesel*/; do
    id="$(basename "$dir")"
    [ "$id" = kieselCommon ] && continue
    [ -f "$dir/plugin.json" ] || continue
    rm -rf "${dest:?}/$id"
    mkdir -p "$dest/$id"
    cp "$dir"/* "$dest/$id/"
    cp "$src"/kieselCommon/*.qml "$dest/$id/"
done
echo "Kiesel-Widgets installiert nach $dest"
