## Tajix 1.2 — corrected release

A lightweight Debian 13 amd64 live system, with a restored native IceWM start menu, Run Application, a slim native taskbar, three desktop modes (IceWM, Lite and i3), coordinated Classic, Light and Charcoal themes, and a crisp 4K Slate wallpaper.

The exact released ISO was manually boot-tested in a disposable 2 GiB QEMU VM. The native launcher, Control Centre, theme and desktop-mode switching, zram, Ethernet and Calamares launch passed those checks. The automated smoke VM timed out during startup; physical Wi-Fi, UEFI boot, full disk installation and long-duration stability remain unverified. File-manager warnings were observed during session switching.

Download `Tajix-1.2-amd64.iso` and verify its SHA-256 using the accompanying checksum file before flashing. Tajix 1.1 remains available.
