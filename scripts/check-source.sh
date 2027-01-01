#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash -n build.sh scripts/boot-smoke-test.sh
python3 - <<'PY'
from pathlib import Path
import json, re, subprocess
root=Path('config/includes.chroot')
for p in (root/'usr/local').rglob('*'):
 if not p.is_file(): continue
 data=p.read_text()
 if data.startswith('#!/usr/bin/python3'): compile(data,str(p),'exec')
 if data.startswith('#!/bin/sh'): subprocess.run(['sh','-n',str(p)],check=True)
 assert p.stat().st_mode & 0o111, f'Not executable: {p}'
pkgs=set(Path('config/package-lists/tajix.list.chroot').read_text().splitlines())
assert {'firmware-mediatek','firmware-iwlwifi','network-manager','chromium','icewm','i3-wm','calamares','calamares-settings-debian','xsettingsd','tint2','htop'} <= pkgs
assert not {'geany','gparted','btop'} & pkgs
themes=root/'usr/share/tajix/themes'
palettes=[]
for n in ('classic','light','dark'):
 folder=themes/n
 p=json.loads((folder/'palette.json').read_text())
 palettes.append(p)
 for f in ('Xresources','launcher.rasi','tint2rc','i3-colors'):
  assert (folder/f).stat().st_size > 20
 assert 'panel_items = LTESC' in (folder/'tint2rc').read_text()
 assert 'execp_command = /usr/local/bin/taj-status' in (folder/'tint2rc').read_text()
 assert p['terminal'] in (folder/'Xresources').read_text()
 assert p['surface'] in (folder/'launcher.rasi').read_text()
assert len({p['gtk'] for p in palettes})==3
assert len({p['terminal'] for p in palettes})==3
for p in (root/'etc/skel/Desktop').glob('*.desktop'):
 assert p.stat().st_mode & 0o111 and p.read_text().startswith('[Desktop Entry]')
assert 'autologin-user=tajix' not in (root/'etc/lightdm/lightdm.conf.d/50-tajix.conf').read_text()
assert 'ConditionKernelCommandLine=boot=live' in (root/'etc/systemd/system/tajix-live-setup.service').read_text()
print('Tajix 1.2 source validation passed.')
PY
sh -n config/hooks/normal/090-tajix.hook.chroot
cd config/includes.chroot
grep -qx 'ShowTaskBar=1' etc/skel/.icewm/preferences
grep -Fq 'KeySysMenu="Super+space"' etc/skel/.icewm/preferences
grep -Fq 'Run application...' etc/skel/.icewm/menu
grep -Fq 'taj-run' etc/skel/.icewm/keys
grep -Fq -- '-modi drun,run' usr/local/bin/taj-launcher
grep -Fq -- '-show run' usr/local/bin/taj-run
test -x usr/local/bin/taj-run
echo "Native launcher, run command and IceWM panel validated."
