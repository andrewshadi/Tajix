# Tajix 1.1 — Debian Classic (build source)
A Debian 13 amd64 live system targeting Andrew's ThinkPad R61 (Core 2 Duo, 2 GB RAM).

**Status:** source and GitHub Actions ISO build workflow. The resulting ISO is available in the Actions run artifacts after a successful build. Physical hardware testing is still required.

## Download
Once the verified build is published, download the ISO and SHA-256 file from [Releases](https://github.com/andrewshadi/Tajix/releases). Alternatively, open [Actions](https://github.com/andrewshadi/Tajix/actions), select the latest successful **Build Tajix 1.1 ISO** run, and download the artifact **Tajix-1.1-amd64**. Extract the ISO and verify its SHA-256 before use.

## Build
On a connected Debian 13 amd64 computer, extract this ZIP, open the directory
and run:

    sudo ./build.sh

The script installs build dependencies when needed, uses Debian's official signed
APT repositories and standard live-build, and writes
`Tajix-1.1-amd64.iso` plus its SHA-256 file in this directory.
It can take a while and requires several gigabytes of free disk space and an internet connection.
Build on a faster computer if possible. It does not write to any USB or disk
other than its own workspace and normal build-host package installation.
Flash the ISO to a USB only after verifying the built image; initial live boot is non-destructive.
This is a live system, not an installer; changes are volatile without persistence.
BIOS and UEFI entries are configured via the Debian bootloader templates.
The image does not claim Secure Boot compatibility.

## What changed from 0.3
- Actual Debian userspace, Linux kernel and systemd; standard `apt`, `dpkg`, and repositories.
  Alpine's `apk` is not the Debian package manager.
- NetworkManager, applet, PolicyKit, DHCP/DNS, WPA supplicant, and Intel 3945/4965
  wireless firmware plus common alternative Wi-Fi firmware. Select your network after boot.
  The R61 hardware wireless switch must be enabled. If needed, open URxvt and use
  `nmcli device status`, `rfkill list`, or `nmtui`.
- Auto-boot countdown and live-user autologin to IceWM, standard LightDM login/session selector on logout.
  Default live username is tajix. Debian live-config manages the live user and sudo.
- Standard Debian Chromium launcher, sandbox intact. In the disposable live system only,
  the browser uses basic storage and its managed policy disables password saving, avoiding
  the new-keyring prompt. Do not treat this mode as secure password storage.
- URxvt default terminal; Ctrl+Shift+C/V or mouse selection and Shift+Insert.
- Genuine i3 tiling with floating controls (see shortcuts below) and IceWM classic desktop.
- Complete packaged IceWM metal2 window decoration graphics, Tajix gear, native window controls, and traditional MATE GTK appearance. Tint2 i3 launcher uses the Tajix gear.
- Three user-provided wallpapers at **1536×864**, unchanged original WebP copies
  plus lossless PNG conversions; Slate is default. Settings > Wallpapers changes it.
- Real Fastfetch package with Tajix logo and actual system information; type `fastfetch`.
- Chromium, PCManFM, Geany, Mousepad, AbiWord, Gnumeric, media, archive,
  screenshot, audio, monitor, and basic coding tools.

## i3 essentials
- Super+Enter: URxvt
- Super+Space / D: applications
- Super+H / V: horizontal / vertical split for next window
- Super+Shift+Space: toggle current window between tiled and floating
- Super+left drag: move floating window anywhere
- Super+right drag: resize floating window
- Super+Shift+Arrows: move container; Super+Arrows: focus another window
- Super+R: tiled resize mode; arrows, then Enter/Esc
- Super+S/W/T: stacked/tabbed/split
- Super+Shift+E: power menu, log out to switch between i3 and IceWM

## Hardware check after building
1. Boot and wait for desktop without entering a boot command.
2. Confirm Wi-Fi appears in the tray; connect and visit a site in Chromium.
3. Run `sudo apt update` and `apt-cache policy chromium`.
4. Start `urxvt`, `fastfetch`, and each essential app using the gear menu.
5. Log out, select Tajix Tiling (i3), test vertical/horizontal split and floating drag,
   then select IceWM again.
6. Verify all wallpaper choices and correct sizing on the actual panel.

## 1.1 optimization
Tajix 1.1 is the optimized successor to 1.0; the original 1.0 download is retained.
This version does not automatically bundle every Debian firmware package.
It retains Intel 3945/4965 and other iwlwifi wireless firmware, Intel graphics, Atheros, Realtek, Broadcom,
and common legacy free firmware, plus the full Debian kernel; less common
and newer GPUs/network adapters may need additional firmware installed via APT.
On the first package installation, run `sudo apt update` because indexes
are deliberately not bundled. Signed package verification remains enabled.

Default session is Tajix Classic (IceWM) with desktop icons, a complete retro IceWM theme and colored MATE icons. Open the gear menu > Settings > Switch desktop to choose Lite (no desktop icon process) or Tiling (i3). Settings > Wallpapers provides previews and a file picker. The last selected mode and wallpaper are saved in the live home; reboot persistence still requires a persistent live home.
PulseAudio and UDisks are activated on demand. NetworkManager is retained.
Zram uses LZ4 compressed swap up to 60% logical RAM capacity, allocated on use.
A journal limit and lower panel polling rates reduce needless work. Chromium
keeps its sandbox and uses a low renderer-process target.
The full coding toolchain and standard Debian APT remain intact. Zstandard-compressed live filesystem favors read/decompression speed on older CPUs over maximum compression ratio.

CI uploads the ISO first, then tries to boot it in a disposable 2 GiB QEMU VM
with the actual live kernel and initramfs to report idle RAM and zram status.
This is a VM smoke test, not a physical R61 performance guarantee.
