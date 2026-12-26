#!/usr/bin/env bash
# Re-applies the Leafer branding after merging upstream (bmax121/KernelPatch or KernelSU-Next/KPatch-Next).
# Idempotent: running it twice changes nothing. Only user-visible strings are touched.
set -euo pipefail
cd "$(dirname "$0")/.."

r() { # r <file> <from> <to>   (literal replace, only if present)
  [ -f "$1" ] || return 0
  python3 - "$@" <<'PY'
import sys
f,a,b=sys.argv[1:4]
s=open(f,encoding="utf-8").read()
if a in s:
    open(f,"w",encoding="utf-8").write(s.replace(a,b))
PY
}

# userspace CLI
r user/main.c 'KPatch-Next userspace cli.' 'Leafer KernelPatch userspace cli.'
r user/main.c 'If KPatch-Next installed' 'If Leafer KernelPatch installed'
r user/main.c 'Print KPatch-Next version.' 'Print Leafer KernelPatch version.'
r user/main.c 'KPatch-Next Module manager.' 'KPM (KernelPatch Module) manager.'
r user/kpm.c  'KPatch-Next Module command set.' 'Leafer KernelPatch KPM (KernelPatch Module) command set.'
r user/kpm.c  'Load KPatch-Next Module with' 'Load KPM with'
r user/kpm.c  'Control KPatch-Next Module named KPM_PATH' 'Control KPM named KPM_NAME'
r user/kpm.c  'Unload KPatch-Next Module named' 'Unload KPM named'
# kptools
r tools/kptools.c 'Print KernelPatch image informations' 'Print Leafer KernelPatch image informations'
r tools/kptools.c '-k, --kpimg PATH                 KernelPatch image path.' '-k, --kpimg PATH                 Leafer KernelPatch image (kpimg) path.'
# kpimg boot log (the "KP " prefix and everything parsed by tools is left alone)
for k in 'start prot' 'Version' 'Config' 'Compile Time' 'link base'; do
  r kernel/base/start.c "\"KernelPatch $k" "\"Leafer KernelPatch $k"
done
r kernel/patch/patch.c 'Start KernelPatch for Kernel panic' 'Start Leafer KernelPatch for Kernel panic'
r kernel/patch/patch.c 'End KernelPatch for Kernel panic' 'End Leafer KernelPatch for Kernel panic'
r doxyfile 'PROJECT_NAME = "KernelPatch Document"' 'PROJECT_NAME = "Leafer KernelPatch Document"'

# banner (generated once with: pyfiglet "LeaferKP"). assets/brand/banner is the master copy: after a
# committed merge HEAD already holds upstream's banner, so restoring from git would bring the wrong one back.
if ! grep -q '__| |/ /' banner 2>/dev/null; then
  cp assets/brand/banner banner
fi
echo "branding applied; now run scripts/check-branding.sh"
