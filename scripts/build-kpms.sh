#!/usr/bin/env bash
# Builds the four demo KPMs (hello, inlinehook, syscallhook, btf) into ./out/kpms-demo/ and ./out/kpms-demo.zip
# Needs: aarch64-linux-gnu-gcc (or set TARGET_COMPILE to your cross prefix)
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${OUT:-$ROOT/out}
export TARGET_COMPILE=${TARGET_COMPILE:-aarch64-linux-gnu-}

mkdir -p "$OUT/kpms-demo"
rm -f "$OUT"/kpms-demo/*.kpm
for d in "$ROOT"/kpms/demo-*/; do
  ( cd "$d" && make clean >/dev/null 2>&1 || true; make -j"$(nproc)" )
  cp "$d"/*.kpm "$OUT/kpms-demo/"
  ( cd "$d" && make clean >/dev/null 2>&1 || true )
done
( cd "$OUT/kpms-demo" && zip -qj ../kpms-demo.zip ./*.kpm )
ls -la "$OUT/kpms-demo"
