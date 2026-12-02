# DroidUCI Engines

Automated GitHub Actions build factory that cross-compiles top-rated open-source UCI chess engines into **architecture-optimized Android Open Exchange (OEX) APKs** across three 64-bit ARM (`arm64-v8a`) CPU tiers — complete with automated ELF/QEMU verification, SHA-256 checksums, and a live `catalog.json` feed.

## Included Engines (7 Engines × 3 ARM64 Tiers = 21 APKs)

Every engine is compiled from its official upstream open-source repository with its NNUE neural network embedded inside the binary (no manual network download needed):

| Engine | Style & Strength | Language | ARM64 Path | License | Upstream Source |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Stockfish** | World #1 benchmark; concrete and hyper-tactical | C++ | Native NEON / `armv8-dotprod` | GPL-3.0 | [official-stockfish/Stockfish](https://github.com/official-stockfish/Stockfish) |
| **Reckless** | Top-tier Rust engine; CCC Main Event seed | Rust | Native NEON + `sdot` | GPL-3.0 | [codedeliveryservice/Reckless](https://github.com/codedeliveryservice/Reckless) |
| **PlentyChess** | CCC Main Event C++17 engine with threat-input NNUE | C++ | Native NEON (`ARMv8.2-A`) | GPL-3.0 | [Yoshie2000/PlentyChess](https://github.com/Yoshie2000/PlentyChess) |
| **Obsidian** | CCC Semifinalist; NNUE trained on Lc0 data, sharp play | C++ | 128-bit SSSE3 → NEON via `sse2neon` | GPL-3.0 | [gab8192/Obsidian](https://github.com/gab8192/Obsidian) |
| **Berserk** | CCC & TCEC Premier veteran; balanced, resilient play | C | Native NEON | GPL-3.0 | [jhonnold/berserk](https://github.com/jhonnold/berserk) |
| **Patricia** | Ultra-aggressive sacrificial engine (430k EAS) with Skill Levels | C++ | Native NEON | MIT | [Adam-Kulju/Patricia](https://github.com/Adam-Kulju/Patricia) |
| **Pawnocchio** | Top-5 Zig engine; NNUE trained on zero-knowledge self-play + Vine MCTS | Zig | Native NEON (`ARMv8.2-A` / `i8mm`) | GPL-3.0 | [JonathanHallstrom/pawnocchio](https://github.com/JonathanHallstrom/pawnocchio) |

## Which ARM64 Tier Should You Download?

Pick the highest tier supported by your phone's chipset. If an APK crashes immediately on startup (`SIGILL`), step down one tier:

| Tier Suffix | CPU Instruction Set | Typical Chipsets & Phones |
| :--- | :--- | :--- |
| `arm64-v8.4a-i8mm` | ARMv8.4-A / ARMv9 (`asimddp` + `i8mm`) | Snapdragon 8 Gen 1–Elite, Dimensity 9000+, Google Tensor G2–G4 |
| `arm64-v8.2a-dotprod` | ARMv8.2-A (`asimddp` / dotprod) | Snapdragon 750G (Galaxy F23), 778G, 855/865, MediaTek Helio G99 |
| `arm64-v8a` | Baseline 64-bit ARMv8-A (`asimd` / NEON) | Older 64-bit Android phones without dot-product instructions |

*(32-bit `armeabi-v7a` devices are not targeted because modern NNUE chess engines depend on 64-bit AArch64 NEON intrinsics and 64-bit atomics.)*

## How to Install & Use on Android

1. Download your matching `<engine>-<tier>.apk` from the [Releases](https://github.com/AnsariAkmal/droiduci-engines/releases) page.
2. Install the APK on your Android phone (allow installing from unknown sources if prompted).
3. Open an Open Exchange (OEX)-compatible chess GUI such as [DroidFish](https://github.com/peterosterlund2/droidfish), **Chess for Android**, or **Analyze This**.
4. Go to **Manage Chess Engines → Select Chess Engine** and choose the installed engine.

## Recommended UCI Settings by Phone RAM

Allocating too much Hash memory on mobile causes Android's low-memory killer to close the engine mid-analysis. Start with these safe defaults:

| Phone RAM | Recommended Hash | Recommended Threads |
| :--- | :--- | :--- |
| 4 GB | 64–128 MB (max 256 MB) | 2–4 |
| 6–8 GB | 256 MB | 4 |
| 12 GB+ | 512 MB | 4–6 |

## Live Machine-Readable Catalog (`catalog.json`)

Every release publishes `catalog.json` and `SHA256SUMS.txt` for companion apps and automated updaters:

```text
https://github.com/AnsariAkmal/droiduci-engines/releases/latest/download/catalog.json
```

Each engine entry includes its version, upstream commit SHA, license, exact commit source URL, APK download URL per tier, file size in bytes, and SHA-256 hash.

## Build & Verification Architecture

1. **Cross-Compilation (`scripts/build_engine.sh`):** Builds all 7 engines × 3 ARM64 tiers on `ubuntu-24.04` runners using Android NDK Clang (`aarch64-linux-android29-clang++` / `clang`), Rust (`aarch64-linux-android`), and Zig 0.16 (`aarch64-linux-android.29`).
2. **Automated Verification Gate (`scripts/verify_binary.sh`):** Validates 64-bit ARM aarch64 PIE (`ET_DYN`) ELF headers, checks minimum binary size (confirming embedded NNUE), blocks desktop library leaks (`libpthread`, `librt`, `libstdc++`, `libnuma`), and runs a live `qemu-aarch64 -cpu max` UCI depth-4 search test on statically linked binaries.
3. **Parameterized OEX Wrapper (`oex-template/`):** Wraps each binary into a signed Android OEX APK (`extractNativeLibs="true"`, `useLegacyPackaging = true`, generated `enginelist.xml`, and in-app license/source attribution screen).
4. **Release Publishing (`scripts/generate_catalog.py`):** Generates `catalog.json` + `SHA256SUMS.txt` and publishes all APKs to GitHub Releases.

## Maintainer Notes: Signing Secrets

All public releases are signed with a single permanent release keystore stored in GitHub Repository Secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) so updates install cleanly over earlier versions without uninstalling. Forks without these secrets fall back to an ephemeral keystore for local testing.

## License & Contributing

* See [LICENSES.md](LICENSES.md) for upstream copyrights, GPL-3.0/MIT notices, and `sse2neon` attribution.
* See [CONTRIBUTING.md](CONTRIBUTING.md) for instructions on adding new open-source engines.
