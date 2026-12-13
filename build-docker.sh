#!/usr/bin/env bash
# build-docker.sh – baut das ISO in einem Arch-Linux-Container.
# Geht auf jedem Linux mit Docker, in WSL2 und mit Docker Desktop.
# Auf ARM-Rechnern (z. B. Windows on ARM, Apple Silicon) wird x86_64 emuliert:
# funktioniert, dauert aber deutlich länger.
set -Eeuo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ENGINE=${ENGINE:-docker}   # oder: ENGINE=podman ./build-docker.sh

"$ENGINE" run --rm --privileged --platform linux/amd64 \
    -v "$HERE":/kiesel -w /kiesel \
    docker.io/library/archlinux:latest \
    bash -c 'pacman -Syu --noconfirm --needed archiso git && WORK=/tmp/kiesel-work bash ./build.sh'

echo "ISO liegt in: $HERE/out/"
