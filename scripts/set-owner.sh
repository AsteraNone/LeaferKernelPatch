#!/usr/bin/env bash
# Replaces the owner placeholder left in the docs with your GitHub user/organisation name.
# usage: scripts/set-owner.sh <github-user-or-org>
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: $0 <github-user-or-org>"; exit 1; }
cd "$(dirname "$0")/.."
# (the placeholder is split so that this script never rewrites itself)
P="YOUR_GITHUB_""USERNAME"
{ grep -rIl --exclude-dir=.git --exclude-dir=node_modules "$P" . || true; } | while read -r f; do
  sed -i "s/$P/$1/g" "$f"; echo "updated $f"
done
