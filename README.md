<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/brand/png/leafer-kernelpatch-white.png">
  <img alt="Leafer KernelPatch" src="assets/brand/png/leafer-kernelpatch-black.png" height="120">
</picture>

**Other KernelPatch as usual.**

</div>

---

**Leafer KernelPatch** (short name: **LeaferKP**) is a kernel patching and hooking framework for Linux/ARM64, maintained as a
hard fork of [KPatch-Next](https://github.com/KernelSU-Next/KPatch-Next) (by rifsxd and contributors), which itself is
based on the original [KernelPatch](https://github.com/bmax121/KernelPatch) by **bmax121**.

It lets you patch and hook a Linux kernel image — straight from a stripped `boot.img` kernel, without the kernel source
code and without recompiling the kernel.

- Obtain all symbol information without source code or symbol information.
- Inject arbitrary code into the kernel (static patching of the kernel image, or runtime dynamic loading).
- Kernel function inline hook and syscall table hook.
- KPM (KernelPatch Module) loading at runtime and at boot.
- Root-only supercall interface (KPatch-Next flavour, no superkey), KPM + kstorage.

> Using Android and want a ready-to-use root solution? [APatch](https://github.com/bmax121/APatch) is the usual choice.
> Want KPM support on **Magisk / KernelSU / KernelSU-Next** without switching to APatch?
> Use [**Leafer KP Standalone**](https://github.com/AsteraNone/LeaferKP-Standalone) — it ships these binaries.

## Components

| Component | Folder | What it is |
| --- | --- | --- |
| `kptools` | [`tools/`](./tools/) | Parses kernel images, patches/unpatches them with `kpimg`, embeds KPMs. |
| `kpimg` | [`kernel/`](./kernel/) | The core that takes over the kernel boot, applies patches and exposes the supercall interface. |
| `kpatch` | [`user/`](./user/) | Userspace command line client (`hello`, `kpver`, `kpm …`, `rehook …`, `exclude_*`). |
| KPM demos | [`kpms/`](./kpms/) | Example KernelPatch Modules (hello, inline hook, syscall hook, BTF). Prebuilt in the release as `kpms-demo.zip`. |

## Requirements & supported versions

- Kernel: `CONFIG_KALLSYMS=y` (the Leafer KP Standalone patcher additionally requires `CONFIG_KALLSYMS_ALL=y`).
- Architecture: **arm64 only**.
- Linux 3.18 – 6.6 (theoretically).

## Build

`kpimg` is freestanding arm64 code; `kptools` and `kpatch` are built as static arm64 (musl) binaries via Zig, no Android NDK needed.

```bash
sudo apt install gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu
pip install ziglang
curl -L https://github.com/madler/zlib/releases/download/v1.3.1/zlib-1.3.1.tar.gz | tar xz -C /tmp
ZLIB_SRC=/tmp/zlib-1.3.1 ./scripts/build-zig.sh      # output: ./out/{kpimg,kptools,kpatch}
./scripts/build-kpms.sh                              # output: ./out/kpms-demo/*.kpm and ./out/kpms-demo.zip
```

Every push is built by GitHub Actions ([`build.yml`](.github/workflows/build.yml)). Pushing a tag such as `v0.14.0` publishes a
release with these assets (the names are consumed by Leafer KP Standalone's build):

| Release asset | Built from |
| --- | --- |
| `kpimg-linux` | `kernel/` |
| `kptools-android` | `tools/` |
| `kpatch-android` | `user/` |
| `kpms-demo.zip` | the four demo KPMs: `hello`, `inlinehook`, `syscallhook`, `btf` (built by `scripts/build-kpms.sh`) |
| `SHA256SUMS` | checksums of the files above |

More documentation: [`doc/`](./doc/) (upstream KernelPatch documentation, still accurate for the engine).

## Staying in sync with upstream

Leafer KernelPatch intentionally keeps **protocol-level identifiers untouched** (kpimg/preset magic, supercall numbers,
`/data/adb/kp`, `KPM_*` macros, binary names) so APatch-style tooling and existing KPMs keep working. Only user-visible
branding is changed. See [`docs/UPSTREAM.md`](./docs/UPSTREAM.md) for the exact list and the merge workflow
(`scripts/apply-branding.sh`, `scripts/check-branding.sh`).

## Credits

- [bmax121/KernelPatch](https://github.com/bmax121/KernelPatch) — the original KernelPatch (Copyright © bmax121).
- [KernelSU-Next/KPatch-Next](https://github.com/KernelSU-Next/KPatch-Next) — the KernelPatch 0.14 port this project is forked from (rifsxd and contributors).
- [vmlinux-to-elf](https://github.com/marin-m/vmlinux-to-elf): some ideas for parsing kernel symbols.
- [android-inline-hook](https://github.com/bytedance/android-inline-hook): some code for fixing arm64 inline hook instructions.
- [tlsf](https://github.com/mattconte/tlsf): memory allocator used for KPM.

See [`NOTICE`](./NOTICE) for details.

## License

Leafer KernelPatch as a whole is distributed under the **GNU General Public License, version 2** ([`LICENSE`](./LICENSE)).
Individual source files keep the `SPDX-License-Identifier` of their origin — mostly `GPL-2.0-or-later` (KernelPatch,
KPatch-Next), some `GPL-2.0` / `GPL-2.0-only` / `GPL-2.0 WITH Linux-syscall-note` (Linux-derived parts). "Or later" files may
be used under GPL-2.0 (what this project does) or any later version on their own; the combined work is GPL-2.0.
Original copyright notices and headers are preserved. Bundled third-party code under `tools/lib/` keeps its own license.
The Leafer name and logos are **not** covered by the GPL — see [`BRANDING.md`](./BRANDING.md).
