#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
if (( EUID != 0 )); then echo "Run sudo ./build.sh on a Debian 13 amd64 machine with internet." >&2; exit 1; fi
if [[ $(dpkg --print-architecture) != amd64 ]]; then echo "An amd64 Debian build host is required." >&2; exit 1; fi
if ! command -v rsvg-convert >/dev/null || ! command -v lb >/dev/null || ! command -v xorriso >/dev/null || ! command -v convert >/dev/null; then
 apt-get update
 apt-get install -y live-build xorriso squashfs-tools debootstrap isolinux syslinux-common syslinux-utils grub-pc-bin grub-efi-amd64-bin mtools dosfstools imagemagick librsvg2-bin fonts-dejavu-core ca-certificates
fi
# Build inside a separate workspace and preserve the source configuration.
mkdir -p work
cd work
if [[ -d .build ]]; then lb clean; fi
lb config --mode debian --distribution trixie --architectures amd64 \
 --archive-areas "main contrib non-free non-free-firmware" \
 --binary-images iso-hybrid --bootloaders "syslinux grub-efi" \
 --debian-installer none --apt-recommends false --apt-indices false --apt-source-archives false \
 --firmware-chroot false --firmware-binary false \
 --chroot-squashfs-compression-type zstd --chroot-squashfs-compression-level 15 \
 --bootappend-live "boot=live components quiet splash hostname=tajix username=tajix" \
 --iso-volume "TAJ_1_2_1" --memtest none
cp -a ../config/. config/
# Generate display-compatible PNGs losslessly from original wallpapers.
for f in config/includes.chroot/usr/share/tajix/wallpapers/*.webp; do
 [[ $f == */Slate.webp ]] && continue
 convert "$f" "${f%.webp}.png"
done
rsvg-convert ../scripts/slate.svg -o config/includes.chroot/usr/share/tajix/wallpapers/Slate.png
# Preserve Debian's bootloader templates; only shorten the boot menu countdown.
if [[ -d /usr/share/live/build/bootloaders ]]; then
 mkdir -p config/bootloaders
 cp -a /usr/share/live/build/bootloaders/. config/bootloaders/
 # ISOLINUX uses tenths of a second; GRUB uses seconds.
 while IFS= read -r -d '' f; do
   if grep -qiE '^[[:space:]]*timeout[[:space:]]+[0-9]+' "$f"; then
      sed -i -E 's/^([[:space:]]*[Tt][Ii][Mm][Ee][Oo][Uu][Tt])[[:space:]]+[0-9]+/\1 30/' "$f"
   fi
 done < <(find config/bootloaders -type f -name '*.cfg' -path '*isolinux*' -print0)
 while IFS= read -r -d '' f; do
   sed -i -E 's/^[[:space:]]*set[[:space:]]+timeout=[0-9-]+/set timeout=3/' "$f"
 done < <(find config/bootloaders -type f -name '*.cfg' -path '*grub*' -print0)
fi
lb build 2>&1 | tee ../build.log
iso=$(find . -maxdepth 1 -type f -name '*.iso' -print -quit)
[[ -n "$iso" && -s "$iso" ]] || { echo "No ISO produced; see build.log" >&2; exit 1; }
cp -- "$iso" ../Taj-1.2.1-amd64.iso
(cd .. && sha256sum Taj-1.2.1-amd64.iso > Taj-1.2.1-amd64.iso.sha256)
echo "ISO complete: Taj-1.2.1-amd64.iso"
