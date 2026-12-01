# Chess Engine Factory — Multi-Tier Android OEX Builder

Automated GitHub Actions factory that cross-compiles **Stockfish**, **Reckless**, and **PlentyChess** across three ARM64 CPU tiers (`arm64-v8a`, `arm64-v8.2a-dotprod`, `arm64-v8.4a-i8mm`), wraps each binary in a signed Open Exchange (OEX) APK, and publishes a live `catalog.json` to GitHub Releases.

## Quick Start
1. Push this folder to a **public** GitHub repository (e.g. `chess-engine-factory`).
2. *(Recommended)* Add permanent signing secrets under **Settings → Secrets and variables → Actions** (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) so future updates install cleanly over older APKs.
3. Open **Actions → Build & Publish Multi-Engine Android OEX Catalog → Run workflow**.
4. Once complete, your live catalog URL is:
   `https://github.com/<YOUR_USERNAME>/<YOUR_REPO>/releases/latest/download/catalog.json`

## Adding Another Engine
1. Add a new JSON file in `recipes/<engine>.json`.
2. Add its compile block in `scripts/build_engine.sh`.
3. Add its ID to the `matrix.engine` list in `.github/workflows/build-catalog.yml`.
