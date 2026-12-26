#!/bin/bash
# Patch the SD card bootloader of an Amlogic s905x image so it boots from SD.
# Usage: modsdcard.sh <image.img.gz> <dtb> <suffix>
#   dtb    : meson-gxl-s905x-p212.dtb | meson-gxl-s905x-b860h.dtb
#   suffix : label used in the output filename
set -e

IMAGE="$1"
DTB="$2"
SUFFIX="$3"

if [ -z "$IMAGE" ] || [ -z "$DTB" ] || [ -z "$SUFFIX" ]; then
    echo "Usage: $0 <image.img.gz> <dtb> <suffix>"
    exit 1
fi
[ -f "$IMAGE" ] || { echo "ERROR: image not found: $IMAGE"; exit 1; }

WORK=$(mktemp -d)
cleanup() {
    sudo umount "$WORK/boot" 2>/dev/null || true
    [ -n "$DEVICE" ] && sudo losetup -d "$DEVICE" 2>/dev/null || true
    rm -rf "$WORK"
}
trap cleanup EXIT

echo "Downloading mod-boot-sdcard"
curl -fsSL -o "$WORK/main.zip" "https://github.com/rizkikotet-dev/mod-boot-sdcard/archive/refs/heads/main.zip"
unzip -q "$WORK/main.zip" -d "$WORK"
SRC="$WORK/mod-boot-sdcard-main"

mkdir -p "$WORK/boot"
cp "$IMAGE" "$WORK/"
BASE=$(basename "$IMAGE" .gz)
gunzip "$WORK/$BASE"

DEVICE=$(sudo losetup -fP --show "$WORK/$BASE")
echo "Loop device: $DEVICE"
sudo mount "${DEVICE}p1" "$WORK/boot"

sudo tar -xzf "$SRC/files/mod-boot-sdcard.tar.gz" -C "$WORK/boot"

# Align root= and dtb across the three boot configs
UENV_ROOT=$(sudo grep APPEND "$WORK/boot/uEnv.txt" | awk -F "root=" '{print $2}')
EXTLINUX_ROOT=$(sudo grep append "$WORK/boot/extlinux/extlinux.conf" | awk -F "root=" '{print $2}')
BOOT_DTB=$(sudo grep dtb "$WORK/boot/boot.ini" | awk -F "/" '{print $4}' | cut -d'"' -f1)

sudo sed -i "s|$EXTLINUX_ROOT|$UENV_ROOT|g" "$WORK/boot/extlinux/extlinux.conf"
sudo sed -i "s|$BOOT_DTB|$DTB|g" "$WORK/boot/boot.ini"
sudo sed -i "s|$BOOT_DTB|$DTB|g" "$WORK/boot/extlinux/extlinux.conf"
sudo sed -i "s|$BOOT_DTB|$DTB|g" "$WORK/boot/uEnv.txt"

sync
sudo umount "$WORK/boot"

# Write u-boot header + body
sudo dd if="$SRC/BootCardMaker/u-boot.bin" of="$DEVICE" bs=1 count=444 conv=fsync 2>/dev/null
sudo dd if="$SRC/BootCardMaker/u-boot.bin" of="$DEVICE" bs=512 skip=1 seek=1 conv=fsync 2>/dev/null
sudo losetup -d "$DEVICE"
DEVICE=""

gzip "$WORK/$BASE"
OUT="$(dirname "$IMAGE")/$(basename "$IMAGE" .img.gz)-MODSDCARD.img.gz"
mv "$WORK/$BASE.gz" "$OUT"
echo "MODSDCARD image: $OUT"
