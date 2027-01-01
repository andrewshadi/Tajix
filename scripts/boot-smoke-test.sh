#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
iso=Tajix-1.2-amd64.iso
mkdir -p smoke
# Test booting the actual kernel and live initramfs from the generated ISO.
# Boot catalog for legacy BIOS and EFI is verified separately by xorriso.
kernel=$(xorriso -indev "$iso" -find /live -name 'vmlinuz*' -exec echo 2>/dev/null | tr -d "'" | head -1)
initrd=$(xorriso -indev "$iso" -find /live -name 'initrd*' -exec echo 2>/dev/null | tr -d "'" | head -1)
[[ -n "$kernel" && -n "$initrd" ]]
xorriso -osirrox on -indev "$iso" -extract "$kernel" smoke/vmlinuz
xorriso -osirrox on -indev "$iso" -extract "$initrd" smoke/initrd
extra=(-accel tcg,thread=multi -cpu core2duo)
if [[ -c /dev/kvm && -r /dev/kvm && -w /dev/kvm ]]; then
 extra=(-accel kvm -cpu host)
fi
# The VM is disposable, has no existing disk, and has exactly 2 GiB RAM.
set +e
timeout 600 qemu-system-x86_64 "${extra[@]}" -m 2048 -smp 2 -vga std \
 -display none -monitor none -serial file:smoke/boot.log -no-reboot \
 -netdev user,id=n0 -device e1000,netdev=n0 \
 -drive "file=$iso,format=raw,media=cdrom,readonly=on" \
 -kernel smoke/vmlinuz -initrd smoke/initrd \
 -append "boot=live components quiet hostname=tajix username=tajix tajix.benchmark=1 systemd.mask=serial-getty@ttyS0.service console=ttyS0"
qstatus=$?
set -e
cat smoke/boot.log || true
echo "QEMU exit status: $qstatus"
grep -q TAJIX_BENCH_OK smoke/boot.log
grep -E 'TAJIX_(LITE_)?IDLE_RAM_MIB=' smoke/boot.log > smoke/memory.txt
