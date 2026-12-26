# Working with upstream

Leafer KernelPatch sits on top of two upstreams:

```
bmax121/KernelPatch            (original, "official" KernelPatch)
        │
KernelSU-Next/KPatch-Next      (rifsxd & contributors — 0.14 port, root-only supercall, rehook, …)
        │
Leafer KernelPatch             (this repo: branding, build automation, a few bug fixes)
```

## Policy

1. **Features and behaviour come from upstream.** Leafer owns the branding, plus the bug fixes listed below; each is kept
   small so that merges stay easy, and should be sent upstream.
2. **KPatch-Next is the primary upstream** (it is the line that already contains the 0.14 port). Changes that exist only in
   bmax121/KernelPatch are cherry-picked on demand.
3. **Never rebrand protocol-level identifiers.** They are shared with APatch, existing KPMs and userspace tools:
   `kpimg` / preset magic, `SUPERCALL_*` numbers, `KERNELPATCH_DATA_DIR` (`/data/adb/kp`), `KPM_*` macros,
   the `KP ` kernel-log prefix, and the binary names `kpimg`, `kptools`, `kpatch`.

## What Leafer changes (the complete list)

| Area | Files | Change |
| --- | --- | --- |
| Banner | `banner` | New "LeaferKP" ASCII art (`KERNEL_PATCH_BANNER`) |
| CLI text | `user/main.c`, `user/kpm.c`, `tools/kptools.c` | Help/usage text only |
| Boot log | `kernel/base/start.c`, `kernel/patch/patch.c` | `"KernelPatch …"` → `"Leafer KernelPatch …"` in log text |
| Docs | `README.md`, `NOTICE`, `BRANDING.md`, `CHANGELOG.md`, `doc/README.md`, `doxyfile`, `docs/` | Branding, attribution |
| Automation | `.github/`, `scripts/{apply,check}-branding.sh`, `scripts/set-owner.sh`, `.gitignore` | CI + helpers |
| Assets | `assets/brand/` | Logos |

Everything else is byte-identical to upstream (apart from the removal of prebuilt binaries from the tree and the fixes
below).

## Bug fixes on top of upstream

When a merge conflicts in one of these places, keep the fix unless upstream has solved the same problem.

| Files | Fix |
| --- | --- |
| `kernel/patch/common/kstorage.c`, `kpextension.c`, `supercall.c` | Lookup under the writer lock, offset/length checks, `-ENOENT` from remove, user-space copy for "list ids" |
| `kernel/patch/patch.c` | `print_bootlog` bounds |
| `kernel/base/baselib.c` | `lib_strncat`, `lib_memrchr`, `lib_strrchr` |
| `tools/kpm.c`, `tools/patch.c` | KPM file validation, embedded name length, `hex_patch` bounds, two log messages |
| `tools/bootimg.c` | Boot image checksum reads stay inside their buffers |
| `tools/kptools.c`, `tools/patch.c` | `-N` sets the name (it replaced the `-M` path); embedded KPM args always keep their NUL |
| `tools/patch.c` | `-E` with an unknown name is an error (it crashed) |

`CHANGELOG.md` (0.14.1, 0.14.2) describes each one.

## Merging an upstream change

```bash
git remote add upstream-next https://github.com/KernelSU-Next/KPatch-Next.git
git remote add upstream-bmax https://github.com/bmax121/KernelPatch.git      # optional

git fetch upstream-next
git checkout -b sync/next-$(date +%F)
git merge upstream-next/main            # or: git cherry-pick <sha> for a single fix

bash scripts/apply-branding.sh          # re-applies the (idempotent) branding replacements
bash scripts/check-branding.sh          # fails if an old product name leaked into user-visible text
git diff --stat                         # only upstream's real changes + our small branding diff should remain
```

If upstream changes one of the lines listed under *What Leafer changes*, you will get a small conflict in exactly that
file: keep upstream's logic, then re-run `apply-branding.sh`.

### When the two upstreams disagree

| Situation | What to do |
| --- | --- |
| bmax121 adds a feature KPatch-Next does not have yet | Cherry-pick the commits into a `sync/bmax-*` branch, build, test on a device, then merge. |
| KPatch-Next changes behaviour on purpose (e.g. root-only supercall, rehook) | Follow KPatch-Next — the Leafer KP Standalone module is built around it. |
| Both change the same function differently | Prefer KPatch-Next's version, then port the bmax121 intent on top, and note it in `CHANGELOG.md`. |
| Version bump upstream | Update `version` (MAJOR/MINOR/PATCH) and the matching value in Leafer KP Standalone's `version.properties`. |
