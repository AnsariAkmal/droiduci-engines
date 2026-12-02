# Third-Party Licenses & Source Attribution

`droiduci-engines` compiles and packages open-source UCI chess engines into Android Open Exchange (OEX) APKs. All credit for engine strength, search algorithms, and neural networks belongs to their respective upstream authors and contributors.

In accordance with GPL-3.0 and MIT redistribution requirements, every APK displays its license and exact upstream commit URL on its launch screen, and every GitHub Release includes `catalog.json` with direct commit links and SHA-256 checksums.

## Upstream Chess Engines

| Engine | Author(s) | License | Official Source Repository |
| :--- | :--- | :--- | :--- |
| **Stockfish** | The Stockfish developers | GNU GPL v3.0 | [https://github.com/official-stockfish/Stockfish](https://github.com/official-stockfish/Stockfish) |
| **Reckless** | Arseniy Surkov & contributors | GNU GPL v3.0 | [https://github.com/codedeliveryservice/Reckless](https://github.com/codedeliveryservice/Reckless) |
| **PlentyChess** | Yoshie2000 | GNU GPL v3.0 | [https://github.com/Yoshie2000/PlentyChess](https://github.com/Yoshie2000/PlentyChess) |
| **Obsidian** | Gabriele Lombardo (`gab8192`) & contributors | GNU GPL v3.0 | [https://github.com/gab8192/Obsidian](https://github.com/gab8192/Obsidian) |
| **Berserk** | Jay Honnold & contributors | GNU GPL v3.0 | [https://github.com/jhonnold/berserk](https://github.com/jhonnold/berserk) |
| **Patricia** | Adam Kulju | MIT License | [https://github.com/Adam-Kulju/Patricia](https://github.com/Adam-Kulju/Patricia) |
| **Pawnocchio** | Jonathan Hallström | GNU GPL v3.0 (assets: CC-BY-ND 4.0) | [https://github.com/JonathanHallstrom/pawnocchio](https://github.com/JonathanHallstrom/pawnocchio) |

## Build-Time Translation & Support Components

* **sse2neon** ([DLTcollab/sse2neon](https://github.com/DLTcollab/sse2neon), MIT License) — used during the Obsidian ARM64 build to translate 128-bit SSSE3 intrinsics to ARM64 NEON instructions.
* **Open Exchange (OEX) Protocol** — Android chess engine discovery protocol (`intent.chess.provider.ENGINE` / `enginelist.xml`) supported by open-source GUIs such as [DroidFish](https://github.com/peterosterlund2/droidfish).

## Repository Build Scripts & OEX Wrapper

The build scripts (`scripts/`), engine recipes (`recipes/`), GitHub Actions workflows (`.github/workflows/`), and OEX wrapper template (`oex-template/`) in this repository are licensed under **GNU GPL v3.0** to remain fully compatible with all packaged GPL-3.0 engines.
