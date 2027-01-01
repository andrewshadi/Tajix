# Tajix 1.2 — Debian 13
A lightweight amd64 Debian 13 live desktop and installable system for older and newer PCs. 
Stability first, resource use second, visual customization third.

## Download and test
Download the corrected Tajix 1.2 ISO and checksum from the [Releases page](https://github.com/andrewshadi/Tajix/releases/tag/v1.2). Tajix 1.1 remains available. Check the downloaded SHA-256 before flashing it.

- Architecture: x86-64, legacy BIOS/UEFI (Secure Boot not claimed).
- Intended baseline: Core 2 Duo-class computer, 2 GB RAM. Chromium may need substantially more RAM for modern sites. Lite mode is available for lower memory use.
- Live username: `tajix`, live password: `tajix`. These are only for the disposable live session; the installer asks for your own user and password.
- Boot live media to try Tajix without installing. Live changes are volatile unless persistence is separately configured.
- **Installation:** open Welcome > Install Tajix or the app launcher. The graphical Calamares installer uses Debian's configuration. Back up your files and review the target disk carefully before confirming any partition plan. The released ISO was manually boot-tested in a 2 GiB QEMU VM, including the Calamares installer launch without writing to disk. A full disk installation and physical hardware checks remain untested.

## 1.2 changes
- Three distinct coordinated appearances: **Classic** (silver-grey retro), **Light** (white and cool grey), **Charcoal** (default, muted slate-grey and metallic-style controls). Control centre > Themes & wallpaper applies without reboot: IceWM/i3 decorations, GTK application widgets, taskbar and new terminals. Existing terminals and some applications may need reopening. The theme-controlled files are managed by Tajix.
- Native IceWM start menu, slim taskbar, four labelled workspaces, CPU/RAM graphs, network tray, battery percentage, clock, running tasks and gear launcher. i3 keeps its text-based tint2 status panel.
- Classic IceWM (floating desktop plus icons), Lite IceWM (no desktop icon process) or genuine i3 (tiling). Change desktop from Settings. Save work before switching desktop modes.
- Three original bundled wallpapers with previews, plus a local image picker. Choose Wallpaper inside Appearance. The default Slate artwork renders at 3840×2160. The IceWM gear opens the normal native menu with a Run application entry, and i3 uses a compact app/command launcher.
- First-login welcome screen gives direct access to appearance, wallpaper, desktop, networking and live installation.
- Debian's signed APT repositories and systemd, Chromium sandbox, Intel/Atheros/Realtek/Broadcom/MediaTek firmware, NetworkManager and Wi-Fi tray. No Geany or GParted. Basic office, coding tools, terminal, files, lightweight text editor, htop, screenshots and media remain.
- Bundled desktop shortcuts launch without the extra Execute prompt. PCManFM treats explicitly opened executable files as launchable; use Properties to remove execute permission on unfamiliar files or re-enable the prompt in its Preferences.
- No compositor. Native IceWM panel and supervised session helpers, on-demand PulseAudio, zram with LZ4, journal limit, no live-session background APT index updates. Normal installed APT periodic configuration is retained.
- Standard Linux kernel and drivers. The 200–250 MiB idle memory goal is a target, not a guaranteed value; measure memory on your own system; the tested live guest used approximately 406 MiB with a terminal and Control Centre open. RAM depends on hardware and cache, and running Chromium is not included in idle measurements.

## Keyboard shortcuts
| Action | Shortcut |
| --- | --- |
| App launcher | Super+Space (or left Super in IceWM) |
| Run application | Super+R in IceWM; Run mode in i3 launcher |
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

The build uses Debian live-build and signed packages. It produces `Tajix-1.2-amd64.iso` and `Tajix-1.2-amd64.iso.sha256`. It installs build dependencies on the host if needed, builds in a separate work directory, and does not write directly to a USB or other disk. Allow several gigabytes of disk space.

Testing for the corrected release: BIOS live boot, native IceWM launcher, Control Centre, wallpaper chooser, theme and desktop-mode switching, zram, Ethernet and installer launch passed manual checks in a disposable 2 GiB QEMU VM. The full automated run timed out during startup; file-manager warnings appeared during session switching. BIOS and UEFI boot catalog entries are present; physical hardware, UEFI boot, real Wi-Fi association, and full disk installation have not been verified. The manual Actions workflow builds an ISO and runs the automated smoke test; it does not publish new releases.

