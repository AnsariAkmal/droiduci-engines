#!/usr/bin/env bash
set -euo pipefail

BIN="$1"
ENGINE_ID="$2"

echo "=== Verifying $ENGINE_ID binary: $BIN ==="
test -x "$BIN"

FILE_INFO=$(file "$BIN")
echo "$FILE_INFO"
echo "$FILE_INFO" | grep -q "ELF 64-bit" || { echo "ERROR: Not 64-bit ELF"; exit 1; }
echo "$FILE_INFO" | grep -q "ARM aarch64" || { echo "ERROR: Not ARM aarch64"; exit 1; }

SIZE=$(stat -c%s "$BIN")
echo "Binary size: $SIZE bytes"
if [ "$SIZE" -lt 500000 ]; then
  echo "ERROR: Binary unexpectedly small ($SIZE bytes) — embedded NNUE may be missing"
  exit 1
fi

NEEDED=$(readelf -d "$BIN" 2>/dev/null | grep '(NEEDED)' || true)
if [ -n "$NEEDED" ]; then
  echo "Dynamic dependencies:"
  echo "$NEEDED"
  if echo "$NEEDED" | grep -qE 'libpthread|librt|libstdc\+\+|libc\+\+_shared|libgcc_s|libc\.so\.6|libnuma'; then
    echo "ERROR: Non-Android or unbundled runtime library dependency detected!"
    exit 1
  fi
fi

if echo "$FILE_INFO" | grep -qE "statically linked|static-pie linked"; then
  echo "Running live qemu-aarch64 UCI smoke test..."
  OUT=$(printf "uci\nisready\nposition startpos\ngo depth 4\nquit\n" | timeout 30 qemu-aarch64 -cpu max "$BIN")
  echo "$OUT" | grep -q "uciok" || { echo "ERROR: Missing uciok"; exit 1; }
  echo "$OUT" | grep -q "readyok" || { echo "ERROR: Missing readyok"; exit 1; }
  echo "$OUT" | grep -q "bestmove " || { echo "ERROR: Missing bestmove"; exit 1; }
  echo "PASS: Live UCI + depth-4 search succeeded under qemu-aarch64"
else
  INTERP=$(readelf -l "$BIN" | grep 'Requesting program interpreter' || true)
  echo "$INTERP"
  echo "$INTERP" | grep -q "/system/bin/linker64" || { echo "ERROR: Unexpected ELF interpreter"; exit 1; }
  readelf -h "$BIN" | grep -q "Type:.*DYN" || { echo "ERROR: Not a PIE (ET_DYN) executable — Android requires PIE"; exit 1; }
  echo "PASS: Android Bionic dynamic ELF + dependency checks succeeded"
fi
