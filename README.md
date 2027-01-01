# Taj 1.2.1 — Debian 13
A lightweight amd64 Debian 13 live desktop and installable system for older and newer PCs. 
Stability first, resource use second, visual customization third.

## Download and test
The previous 1.1 release remains available. For 1.2.1, download the ISO and checksum from the [Releases](https://github.com/andrewshadi/Tajix/releases) page after CI passes. The [Actions](https://github.com/andrewshadi/Tajix/actions) tab shows build progress and the VM memory report. Check the downloaded SHA-256 before flashing it.

- Architecture: x86-64, legacy BIOS/UEFI (Secure Boot not claimed).
- Intended baseline: Core 2 Duo-class computer, 2 GB RAM. Chromium may need substantially more RAM for modern sites. Lite mode is available for lower memory use.
- Live username: `tajix`, live password: `tajix`. These are only for the disposable live session; the installer asks for your own user and password.
- Boot live media to try Tajix without installing. Live changes are volatile unless persistence is separately configured.
- **Installation:** open Welcome > Install Tajix or the app launcher. The graphical Calamares installer uses Debian's configuration. Back up your files and review the target disk carefully before confirming any partition plan. CI checks that the installer opens without writing to a disk; an end-to-end disk-install and physical hardware check are still required.

## 1.2.1 changes
- Three distinct coordinated appearances: **Classic** (silver-grey retro), **Light** (white and cool grey), **Dark** (default, charcoal and soft blue). Settings > Appearance applies without reboot: IceWM/i3 decorations, GTK application widgets, taskbar and new terminals. Existing terminals and some applications may need reopening. The theme-controlled files are managed by Tajix.
- Same lightweight, text-based taskbar in IceWM and i3 with CPU usage, used memory, Wi-Fi or LAN status, battery percentage or AC, time, running tasks and the gear launcher.
- Classic IceWM (floating desktop plus icons), Lite IceWM (no desktop icon process) or genuine i3 (tiling). Change desktop from Settings. Save work before switching desktop modes.
- Three original bundled wallpapers with previews, plus a local image picker. Choose Wallpaper inside Appearance. The default Slate artwork renders at 3840×2160. The launcher is unchanged from 1.1 across themes.
- First-login welcome screen gives direct access to appearance, wallpaper, desktop, networking and live installation.
- Debian's signed APT repositories and systemd, Chromium sandbox, Intel/Atheros/Realtek/Broadcom/MediaTek firmware, NetworkManager and Wi-Fi tray. No Geany or GParted. Basic office, coding tools, terminal, files, lightweight text editor, htop, screenshots and media remain.
- Bundled desktop shortcuts launch without the extra Execute prompt. PCManFM treats explicitly opened executable files as launchable; use Properties to remove execute permission on unfamiliar files or re-enable the prompt in its Preferences.
- No compositor. Shared panel and session helpers, on-demand PulseAudio, zram with LZ4, journal limit, no live-session background APT index updates. Normal installed APT periodic configuration is retained.
- Standard Linux kernel and drivers. The 200–250 MiB idle memory goal is a target, not a guaranteed value; read the actual Classic and Lite CI measurements. RAM depends on hardware and cache, and running Chromium is not included in idle measurements.

## Keyboard shortcuts
| Action | Shortcut |
| --- | --- |
| App launcher | Super+Space |
| Terminal | Super+Enter |
| Files | Super+E |
| Browser | Super+B |
| Control center | Super+Comma |
| Screenshot | Print |
| i3 horizontal / vertical split | Super+H / Super+V |
| i3 toggle floating | Super+Shift+Space |
| i3 move / resize floating | Super+left/right mouse drag |
| i3 resize mode | Super+R, then arrows, Enter |
| i3 power menu | Super+Shift+E |

Wi-Fi: click the tray icon, select Settings > Wi-Fi and Ethernet, or open `nmtui`.
Run `sudo apt update` before installing packages. Run `fastfetch` for system information.

## Build from source
Use a connected Debian 13 amd64 system. On a faster computer, download this repository, extract it, and run:

    bash scripts/check-source.sh
    sudo ./build.sh

The build uses Debian live-build and signed packages. It produces `Taj-1.2.1-amd64.iso` and `Taj-1.2.1-amd64.iso.sha256`. It installs build dependencies on the host if needed, builds in a separate work directory, and does not write directly to a USB or other disk. Allow several gigabytes of disk space.

CI verifies ISO boot entries, live filesystem, live desktop startup, required packages, zram, NetworkManager, theme and mode transitions, settings windows and Calamares launch in a disposable 2 GiB QEMU VM. It publishes a new release only if the checks pass; prior releases are not overwritten. Real Wi-Fi association and installation to a physical disk are not covered by this test.

