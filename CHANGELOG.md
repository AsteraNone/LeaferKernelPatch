# Changelog

## Unreleased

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
