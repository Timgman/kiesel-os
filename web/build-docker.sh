#!/usr/bin/env bash
# web/build-docker.sh – baut Kiesel OS Web in einem Arch-Linux-Container.
# Geht auf jedem Linux mit Docker, in WSL2 und mit Docker Desktop.
set -Eeuo pipefail
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ENGINE=${ENGINE:-docker}   # oder: ENGINE=podman ./web/build-docker.sh

"$ENGINE" run --rm --privileged --platform linux/amd64 \
    -v "$REPO":/kiesel -w /kiesel \
    docker.io/library/archlinux:latest \
    bash -c 'pacman -Syu --noconfirm --needed archiso git && WORK=/tmp/kiesel-web-work bash ./web/build.sh'

echo "ISO liegt in: $REPO/web/out/"
