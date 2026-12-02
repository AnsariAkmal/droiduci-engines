# Contributing to DroidUCI Engines

This guide explains how to add a new open-source UCI chess engine to `droiduci-engines` cleanly without breaking existing builds.

## Criteria for New Engines

1. **Open-source license** (GPL-3.0, AGPL-3.0, MIT, Apache-2.0, or BSD) with a public Git repository.
2. **64-bit ARM (`arm64-v8a`) support** via native NEON/ASIMD (or clean `sse2neon` compatibility).
3. **Self-contained NNUE** embedded into the binary at build time.
4. **Standard UCI support** (`uci`, `isready`, `position`, `go`, `quit`).

## Step-by-Step: Adding an Engine

### 1. Add a Recipe (`recipes/<engine-id>.json`)
Use a lowercase alphanumeric ID (used in the Android package ID `org.chessenginehub.oex.<engine-id>`):

```json
{
  "id": "myengine",
  "name": "MyEngine",
  "author": "Author Name",
  "license": "GPL-3.0",
  "repo": "https://github.com/owner/myengine.git",
  "ref": "main",
  "build_type": "myengine",
  "min_ram_mb": 2048,
  "description": "Concise summary of the engine's style and architecture."
}
```

### 2. Add a Build Block (`scripts/build_engine.sh`)
Add a new case inside `case "$ENGINE_ID" in` using the provided tier variables (`$CLANG_CXX`, `$CLANG_CC`, `$LLVM_AR`, `$CLANG_MARCH`, `$RUST_FEATURES`).

**Android NDK Cross-Compilation Checklist:**
* **Override hardcoded compilers:** Upstream Makefiles often hardcode `g++` or `gcc`; rewrite them with `sed -i -E -e "s|g\+\+|$CLANG_CXX|g" -e "s|\bgcc\b|$CLANG_CC|g"` (note: never put `\b` after `++`).
* **Strip host/GCC-only flags:** Replace `-march=native` with `$CLANG_MARCH`, and strip `-flto-partition=one`, `-lpthread`, `-lrt`, and x86 `-m*` flags (`-m64`, `-mpopcnt`, `-msse*`, `-mbmi*`, `-mfma`, `-mavx*`).
* **Avoid PGO on cross-compiles:** Invoke the non-PGO target (`all`, `nopgo`, `_nopgo`, etc.) because ARM64 binaries cannot run natively on x86_64 runners to generate profile data.
* **Separate host helper tools:** If an engine compiles a host preprocessor (like PlentyChess's `process_net`), run that host target first without ARM `CXXFLAGS_EXTRA`, then cross-compile the engine.
* **Link C++ statically against NDK `libc++`:** Use `-static-libstdc++` (never `-lstdc++`).
* **For Rust engines:** Export `CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER="$CLANG_CC"`, `CC_aarch64_linux_android="$CLANG_CC"`, `AR_aarch64_linux_android="$LLVM_AR"`, and `RUSTFLAGS="-C target-feature=$RUST_FEATURES"`, and include the engine ID in the `Setup Rust` step condition in `.github/workflows/build-catalog.yml`.

* **For Zig engines:** Target `aarch64-linux-android.29` with dynamic Bionic linkage (`exe.linkage = .dynamic`, `exe.pie = true`, `exe.root_module.pic = true`), pass `--libc` + `--search-prefix` pointing to the Android NDK sysroot, and disable optional `@cImport` hooks if NDK r30's `sys/cdefs.h` rejects unversioned C translation.

### 3. Register the Engine in `.github/workflows/build-catalog.yml`
Add `<engine-id>` to:
* `on.workflow_dispatch.inputs.engine_filter.options`
* `jobs.build.strategy.matrix.engine`

### 4. Test in Isolation Before Running `all`
Run **Actions → Build & Publish Multi-Engine Android OEX Catalog → Run workflow** with `engine_filter` set to `<engine-id>` first. Verify all three ARM64 tiers pass both compilation and `scripts/verify_binary.sh`.

### 5. Update Documentation
Add the new engine to `README.md` and `LICENSES.md`.
