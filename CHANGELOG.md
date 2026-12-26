# Changelog

## 0.14.2

Bug fixes (most of them inherited from upstream; see the table in `docs/UPSTREAM.md`).

Kernel (`kpimg`):

- kstorage: `write_kstorage` looked the entry up before taking the writer lock, so two writers of the same id could add it twice or free the same old entry twice. Lookup and update now happen under the lock; `remove_kstorage` also updates the group size under it.
- kstorage: `read_kstorage` / `write_kstorage` reject a negative offset or length, and reading past the end of an entry returns `-EINVAL`.
- kstorage: `remove_kstorage` returns `-ENOENT` when there is no such entry (it returned 0). `set_ap_mod_exclude` and `kpatch exclude_set` still succeed for an app that is not excluded; a program calling the remove supercall directly now gets `ENOENT`.
- kstorage: the "list ids" supercall wrote to the caller's user-space pointer with a plain `memcpy`. It now uses `compat_copy_to_user`, outside the RCU read section.
- Panic handler: `print_bootlog` could overflow its 1 KiB stack buffer on a long line, and dropped a last line without a newline.
- `lib_memrchr(n = 0)` no longer forms a pointer before the buffer; `lib_strrchr(s, '\0')` returns the terminator.

Tools (`kptools`):

- KPM parsing: `e_shstrndx`, section offsets and names, and the `.kpm.info` strings are validated before use, so a damaged or hostile `.kpm` is rejected instead of read out of bounds.
- Embedding a KPM whose modinfo name is missing or longer than 31 bytes is refused (it crashed or overflowed); `-N` sets a shorter name.
- `-N` / `--extra-name` never worked: it overwrote the `-M` file path instead of setting the name.
- `-E <name>` with a name that is not in the image crashed `kptools` (or picked up another embedded item); it now stops with a message.
- Boot image checksum: an appended DTB is hashed from its own buffer (it was read past the end of the new kernel), trimmed trailing zeros are no longer read out of bounds, and a legacy `dt` blob is hashed with its real size instead of one page.
- `hex_patch` checks its lengths; the "extra name too long" and PI_MAP log messages now report the right values.
- Embedded KPM arguments whose length is a multiple of 16 were stored without the terminating NUL, so the module received extra bytes of its own file. Fixed; re-patching such an image and keeping the module (`-E`) repairs it.

Build and scripts:

- `version` is 0.14.2 (releases up to 0.14.1 still reported 0.14.0); CI warns when a tag and the `version` file disagree.
- `apply-branding.sh` restores the banner from `assets/brand/banner` instead of `HEAD`.
- `set-owner.sh` no longer rewrites itself.

## 0.14.1

- Fix: `lib_strncat` (`kernel/base/baselib.c`) did not NUL-terminate the result when `n` was exhausted (the line was commented out upstream). The function has no callers.
- Docs: license position clarified (project as a whole GPL-2.0; per-file SPDX identifiers listed in `NOTICE`).
- CI: after publishing a release the workflow can notify Leafer KP Standalone (`repository_dispatch`, optional secret `MODULE_DISPATCH_TOKEN`), which then publishes a matching module release automatically.
- Added `.gitattributes` (stable line endings, images/KPMs always binary).

## 0.14.0 (first Leafer release)

- Forked from KPatch-Next (KernelPatch 0.14.0).
- Rebranded as **Leafer KernelPatch**: new banner, CLI help text, boot-log prefixes, README, NOTICE, BRANDING.
- Protocol-level identifiers are unchanged (kpimg magic, supercall numbers, `/data/adb/kp`, binary names).
- Added `scripts/build-kpms.sh`; CI builds the four demo KPMs and publishes them as `kpms-demo.zip`.
- Added GitHub Actions build/release workflow and `scripts/{apply,check}-branding.sh`, `scripts/set-owner.sh`.
- Fixed `kpm-btf-demo` failing to load: the by-hand member walk copied an array, which the compiler turned into an implicit `memcpy` that kpimg does not export. The walk now uses a stack-linked visited list, and all demo Makefiles pass `-fno-builtin` (plus `-fno-tree-loop-distribute-patterns` where supported) so no implicit libc calls are emitted.
- Removed prebuilt binaries from the source tree (they are produced by CI).
