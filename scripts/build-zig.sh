#!/usr/bin/env bash
# Build kpimg + static arm64 kptools/kpatch without the Android NDK.
# Needs: aarch64-linux-gnu-gcc (kpimg), python3 -m ziglang (kptools/kpatch), zlib source (ZLIB_SRC).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${OUT:-$ROOT/out}
ZLIB_SRC=${ZLIB_SRC:-/tmp/zlib-src}
mkdir -p "$OUT/obj" "$OUT/shim"

# --- kpimg (freestanding, no libc) ---
export TARGET_COMPILE=${TARGET_COMPILE:-aarch64-linux-gnu-}
export CFLAGS="-fno-stack-protector -fno-pie -fcf-protection=none -mbranch-protection=none -fno-asynchronous-unwind-tables -fno-unwind-tables"
( cd "$ROOT/kernel" && make clean >/dev/null 2>&1 || true; make -j"$(nproc)" )
cp "$ROOT/kernel/kpimg" "$OUT/kpimg"
unset CFLAGS

# --- static arm64 (musl) helpers ---
cat > "$OUT/shim/zigcc" <<'ZEOF'
#!/bin/sh
exec python3 -m ziglang cc -target aarch64-linux-musl "$@"
ZEOF
chmod +x "$OUT/shim/zigcc"
cat > "$OUT/shim/error.h" <<'HEOF'
#ifndef _SHIM_ERROR_H
#define _SHIM_ERROR_H
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <errno.h>
static inline void error(int status, int errnum, const char *fmt, ...)
{
    va_list ap;
    fflush(stdout);
    va_start(ap, fmt);
    vfprintf(stderr, fmt, ap);
    va_end(ap);
    if (errnum) fprintf(stderr, ": %s", strerror(errnum));
    fputc('\n', stderr);
    if (status) exit(status);
}
#endif
HEOF
CC="$OUT/shim/zigcc"

# zlib
ZOBJ=()
for f in adler32 crc32 deflate infback inffast inflate inftrees trees zutil compress uncompr gzclose gzlib gzread gzwrite; do
  $CC -O2 -c -DHAVE_UNISTD_H -DHAVE_STDARG_H -I"$ZLIB_SRC" "$ZLIB_SRC/$f.c" -o "$OUT/obj/z_$f.o"
  ZOBJ+=("$OUT/obj/z_$f.o")
done

# kptools
cd "$ROOT/tools"
INC=(-I. -I"$ZLIB_SRC")
for d in $(find lib -type d); do INC+=(-I"$d"); done
SRCS=(image.c kallsym.c kptools.c order.c insn.c patch.c symbol.c kpm.c common.c bootimg.c x86_64.c http_range.c payload.c $(find lib -name '*.c'))
$CC -O2 -static -std=gnu11 -w -DBZ_NO_STDIO -DXZ_DEC_ANY_CHECK -DZSTD_DISABLE_ASM "${INC[@]}" "${SRCS[@]}" "${ZOBJ[@]}" -o "$OUT/kptools"

# kpatch
cd "$ROOT/user"
$CC -O2 -static -std=gnu11 -Wall -Wno-unused -I"$OUT/shim" -I. main.c kpatch.c kpm.c kpextension.c rehook.c -o "$OUT/kpatch"

file "$OUT"/kpimg "$OUT"/kptools "$OUT"/kpatch 2>/dev/null || ls -la "$OUT"
