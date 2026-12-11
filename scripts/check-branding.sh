#!/usr/bin/env bash
# Fails if old upstream product names leak into user-visible places.
# Allowed to mention them: credits/legal/docs about upstream (see ALLOW below).
set -euo pipefail
cd "$(dirname "$0")/.."

ALLOW='^(README\.md|NOTICE|BRANDING\.md|CHANGELOG\.md|docs/UPSTREAM\.md|scripts/(apply|check)-branding\.sh|kernel/patch/common/supercall\.c|doc/|LICENSE)'
bad=$(grep -rIn --exclude-dir=.git --exclude-dir=out -E 'KPatch-Next|KPatch Next|kp-next' . \
      | sed 's|^\./||' | grep -Ev "$ALLOW" || true)
if [ -n "$bad" ]; then
  echo "Old branding found (run scripts/apply-branding.sh):"
  echo "$bad"
  exit 1
fi

# banner must be the Leafer banner
grep -q 'KERNEL_PATCH_BANNER' banner || { echo "banner is missing"; exit 1; }
grep -q '__| |/ /' banner || { echo "banner is not the LeaferKP banner (re-run apply-branding.sh)"; exit 1; }
echo "branding OK"
