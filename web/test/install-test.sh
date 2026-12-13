#!/usr/bin/env bash
# Testet kiesel-install wie auf echter Hardware: Installation auf eine (virtuelle) Festplatte,
# Prüfung von Btrfs/Snapper/GRUB, Zurücksetzen auf den ersten Sicherungspunkt und
# anschließend Start der installierten Festplatte in QEMU (Bildschirmfotos ins Protokoll).
# Läuft als root in einem privilegierten archlinux-Container.
set -Eeuo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WEB=$(dirname "$HERE")
OUT=${OUT:-/tmp/install-test}
IMG=$OUT/disk.img
mkdir -p "$OUT"

step() { echo; echo "######## $*"; }
shot_b64() {  # Datei Name
    magick "$1" -resize 1280x -quality 75 "$OUT/$2.jpg"
    echo "===BILD $2.jpg==="; base64 -w0 "$OUT/$2.jpg"; echo; echo "===ENDE==="
}

step "Live-System nachstellen"
bash "$WEB/build-aur.sh" /tmp/kiesel-aur
bash "$WEB/stage-overlay.sh" / /tmp/kiesel-aur
chmod 755 /usr/local/bin/kiesel-*
ls /usr/share/kiesel-web /usr/share/kiesel-web/aur

step "Virtuelle Festplatte"
truncate -s 32G "$IMG"
LOOP=$(losetup -P --show -f "$IMG")
echo "Festplatte: $LOOP"

step "Installation (ohne Rückfragen)"
KIESEL_AUTO=1 DISK=$LOOP KIESEL_HOST=kieseltest KIESEL_USER=tim KIESEL_NAME="Tim Test" \
    KIESEL_PASS=kiesel KIESEL_SKIP_FLATPAK_APPS=1 KIESEL_NO_NVRAM=1 kiesel-install

step "Prüfen: Btrfs, fstab, Snapper, GRUB"
M=/mnt/pruef
mkdir -p $M
mount -o subvol=@ "${LOOP}p2" $M
mount -o subvol=@snapshots "${LOOP}p2" $M/.snapshots
mount -o subvol=@home "${LOOP}p2" $M/home
mount "${LOOP}p1" $M/efi
btrfs subvolume list $M
echo "--- fstab"; grep -v '^#' $M/etc/fstab | sed '/^$/d'
grep -q subvolid $M/etc/fstab && { echo "FEHLER: subvolid in fstab"; exit 1; }
grep -qE '^/dev/|swap' $M/etc/fstab && { echo "FEHLER: Gerätenamen oder Swap in fstab"; exit 1; }
echo "--- Snapper"; grep -E '^(ALLOW_GROUPS|TIMELINE_CREATE|NUMBER_LIMIT)' $M/etc/snapper/configs/root
ls $M/.snapshots
[[ -d $M/.snapshots/1/snapshot ]] || { echo "FEHLER: kein erster Sicherungspunkt"; exit 1; }
cat $M/.snapshots/1/info.xml
echo "--- GRUB"; ls $M/efi/EFI/*
grep -E "^menuentry|^submenu|rootflags|subvol" $M/boot/grub/grub.cfg | head -12
grep -i "SUBMENUNAME" $M/etc/default/grub-btrfs/config
grep -q "rootflags=subvol=@" $M/boot/grub/grub.cfg || { echo "FEHLER: GRUB kennt @ nicht"; exit 1; }
grep -q grub-btrfs-overlayfs $M/etc/mkinitcpio.conf || { echo "FEHLER: overlayfs-Hook fehlt"; exit 1; }
echo "--- Dienste"; ls $M/etc/systemd/system/*.wants/ | tr '\n' ' '; echo
echo "--- Benutzer"; grep '^tim:' $M/etc/passwd; id -nG tim 2>/dev/null || chroot $M id -nG tim
echo "--- Kiesel-Dateien"; ls $M/usr/local/bin/ $M/etc/xdg/quickshell/dms-plugins | tr '\n' ' '; echo
ls -a $M/home/tim/.config/dms $M/home/tim/.config/hypr
echo "--- AUR-Pakete"; chroot $M pacman -Q paru-bin dux-greeter-bin || true
echo "--- greetd"; cat $M/etc/greetd/config.toml
ls -laR $M/var/cache/dms-greeter 2>&1 | head -30; head -c 400 $M/var/cache/dms-greeter/colors.json 2>&1 || true; echo
chroot $M matugen --version 2>&1 | head -2
chroot $M matugen image /usr/share/backgrounds/kiesel/wald.png -t scheme-tonal-spot --prefer saturation --json hex --dry-run 2>&1 | head -c 900 || true; echo
 ls $M/usr/share/wayland-sessions
echo "--- Sicherungspunkte (wie die App sie zeigt)"
arch-chroot $M kiesel-zuruecksetzen --list || true

step "Zurücksetzen testen: Datei anlegen, auf Stand 1 zurück, Datei muss weg sein"
echo test > $M/etc/kiesel-zuruecksetzen-test
umount -R $M
kiesel-zuruecksetzen --restore 1
mount -o subvol=@ "${LOOP}p2" $M
if [[ -e $M/etc/kiesel-zuruecksetzen-test ]]; then echo "FEHLER: Zurücksetzen hat nicht gewirkt"; exit 1; fi
echo "Zurücksetzen ok"
# Nur für den Test: Der Container hat einen anderen Kernel als die VM, daher das
# Startabbild ohne "autodetect" bauen (auf echter Hardware erkennt der Installer sie richtig).
arch-chroot $M mkinitcpio -P -S autodetect >/dev/null
umount $M
mount -o subvolid=5 "${LOOP}p2" $M; ls $M; umount $M
kiesel-zuruecksetzen --cleanup
sync
losetup -d "$LOOP"

step "Installiertes System in QEMU starten"
OVMF=/usr/share/edk2/x64/OVMF_CODE.4m.fd
ls /usr/share/edk2/x64/
cp /usr/share/edk2/x64/OVMF_VARS.4m.fd "$OUT/vars.fd"
ACCEL=(-machine q35); [[ -e /dev/kvm ]] && ACCEL=(-machine q35,accel=kvm -cpu host) && echo "mit KVM"
qemu-system-x86_64 "${ACCEL[@]}" -m 4096 -smp 4 \
    -drive if=pflash,format=raw,readonly=on,file="$OVMF" \
    -drive if=pflash,format=raw,file="$OUT/vars.fd" \
    -drive file="$IMG",format=raw,if=virtio \
    -vga std -display none -serial file:"$OUT/serial.log" \
    -monitor unix:"$OUT/mon.sock",server,nowait -nic user,model=virtio-net-pci &
QPID=$!
mon() { python3 - "$OUT/mon.sock" "$1" <<'PY'
import socket, sys, time
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1]); time.sleep(0.3); s.recv(65536)
s.sendall((sys.argv[2] + "\n").encode()); time.sleep(1.5); s.close()
PY
}
sleep 4
kill -0 $QPID 2>/dev/null || { echo "FEHLER: QEMU ist nicht gestartet"; exit 1; }
n=0
for t in 6 30 60 60 90; do
    sleep $t; n=$((n + 1))
    mon "screendump $OUT/boot-$n.ppm" && shot_b64 "$OUT/boot-$n.ppm" "boot-$n"
done
mon "quit" || kill $QPID || true
echo "--- serielle Ausgabe (Ende)"; tail -20 "$OUT/serial.log" || true
echo "Installationstest fertig."
