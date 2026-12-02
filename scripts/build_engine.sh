#!/usr/bin/env bash
set -euo pipefail

ENGINE_ID="$1"
TIER_ID="$2"
SRC_DIR="$3"
OUT_BIN="$4"

NDK_DIR="${ANDROID_NDK_LATEST_HOME:-${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}}"
if [ -z "$NDK_DIR" ] || [ ! -d "$NDK_DIR" ]; then
  NDK_DIR=$(find /usr/local/lib/android/sdk/ndk -maxdepth 1 -mindepth 1 -type d 2>/dev/null | sort -V | tail -n 1 || true)
fi
NDK_BIN="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/bin"
export PATH="$NDK_BIN:$PATH"

CLANG_CXX="$NDK_BIN/aarch64-linux-android29-clang++"
CLANG_CC="$NDK_BIN/aarch64-linux-android29-clang"
LLVM_AR="$NDK_BIN/llvm-ar"
LLVM_STRIP="$NDK_BIN/llvm-strip"

# Wrapper that guarantees -static-libstdc++ and 8 MB stack size on every link step
# even when an upstream Makefile ignores LDFLAGS.
WRAP_DIR=$(mktemp -d)
trap 'rm -rf "$WRAP_DIR"' EXIT
cat > "$WRAP_DIR/ndk-clang++" <<EOF
#!/usr/bin/env bash
for arg in "\$@"; do
  if [ "\$arg" = "-c" ] || [ "\$arg" = "-E" ]; then
    exec "$CLANG_CXX" "\$@"
  fi
done
exec "$CLANG_CXX" "\$@" -static-libstdc++ -Wl,-z,stack-size=8388608
EOF
chmod +x "$WRAP_DIR/ndk-clang++"
CLANG_CXX_STATIC="$WRAP_DIR/ndk-clang++"

case "$TIER_ID" in
  arm64-v8a)
    CLANG_MARCH="-march=armv8-a+simd"
    RUST_FEATURES="+neon"
    SF_ARCH="armv8"
    SF_EXTRA=""
    ZIG_CPU="generic+neon"
    ;;
  arm64-v8.2a-dotprod)
    CLANG_MARCH="-march=armv8.2-a+simd+dotprod"
    RUST_FEATURES="+neon,+dotprod"
    SF_ARCH="armv8-dotprod"
    SF_EXTRA=""
    ZIG_CPU="generic+v8_2a+dotprod"
    ;;
  arm64-v8.4a-i8mm)
    CLANG_MARCH="-march=armv8.4-a+simd+dotprod+i8mm"
    RUST_FEATURES="+neon,+dotprod,+i8mm"
    SF_ARCH="armv8-dotprod"
    SF_EXTRA="-march=armv8.4-a+dotprod+i8mm"
    ZIG_CPU="generic+v8_4a+dotprod+i8mm"
    ;;
  *)
    echo "Unsupported tier: $TIER_ID" >&2
    exit 1
    ;;
esac

mkdir -p "$(dirname "$OUT_BIN")"

case "$ENGINE_ID" in
  stockfish)
    pushd "$SRC_DIR/src" >/dev/null
    make -j"$(nproc)" build \
      ARCH="$SF_ARCH" \
      COMP=ndk \
      CXX="$CLANG_CXX" \
      EXTRACXXFLAGS="$SF_EXTRA"
    cp stockfish "$OUT_BIN"
    popd >/dev/null
    ;;

  reckless)
    pushd "$SRC_DIR" >/dev/null
    export CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER="$CLANG_CC"
    export CC_aarch64_linux_android="$CLANG_CC"
    export AR_aarch64_linux_android="$LLVM_AR"
    export RUSTFLAGS="-C target-feature=$RUST_FEATURES"
    cargo build --release --target aarch64-linux-android --no-default-features
    cp target/aarch64-linux-android/release/reckless "$OUT_BIN"
    popd >/dev/null
    ;;

  plentychess)
    pushd "$SRC_DIR" >/dev/null
    make process-net arch=android
    make -j"$(nproc)" _nopgo SKIP_PROCESS_NET=true \
      EXE="plentychess-$TIER_ID" \
      arch=android \
      CXXFLAGS_EXTRA="$CLANG_MARCH"
    cp "plentychess-$TIER_ID" "$OUT_BIN"
    popd >/dev/null
    ;;

  obsidian)
    pushd "$SRC_DIR" >/dev/null
    curl -fsSL "https://raw.githubusercontent.com/DLTcollab/sse2neon/master/sse2neon.h" -o src/sse2neon.h
    find src -type f \( -name '*.h' -o -name '*.cpp' \) -exec sed -i -E \
      's@#include <(immintrin|nmmintrin|smmintrin|tmmintrin|pmmintrin|emmintrin|xmmintrin)\.h>@#include "sse2neon.h"@g' {} +
    sed -i -E \
      -e "s|g\+\+|$CLANG_CXX_STATIC|g" \
      -e "s|\bgcc\b|$CLANG_CXX_STATIC|g" \
      -e "s|-m64|$CLANG_MARCH -D__SSE__ -D__SSE2__ -D__SSE3__ -D__SSSE3__|g" \
      -e "s/-march=native/$CLANG_MARCH/g" \
      -e "s/-(msse[0-9.]*|mssse3|mpopcnt|flto-partition=one|lpthread|lrt)//g" \
      Makefile
    make -j"$(nproc)" nopgo build=ssse3 \
      CXX="$CLANG_CXX_STATIC" \
      CC="$CLANG_CXX_STATIC" \
      EXE="obsidian-$TIER_ID"
    BUILT=$( [ -x "obsidian-$TIER_ID" ] && echo "obsidian-$TIER_ID" || find . -maxdepth 1 -type f -executable | head -n 1 )
    cp "$BUILT" "$OUT_BIN"
    popd >/dev/null
    ;;

  berserk)
    pushd "$SRC_DIR/src" >/dev/null
    MF=$( [ -f makefile ] && echo makefile || echo Makefile )
    sed -i -E \
      -e "s|\bgcc\b|$CLANG_CC|g" \
      -e "s/-march=native/$CLANG_MARCH/g" \
      -e "s/-(m64|mpopcnt|msse[0-9.]*|mssse3|mbmi[0-9]*|mfma|mavx[0-9a-z]*|flto-partition=one|lpthread|lrt)//g" \
      "$MF"
    NET=$(grep -oE 'berserk-[a-f0-9]+\.nn' "$MF" | head -n 1 || true)
    if [ -n "$NET" ] && [ ! -f "$NET" ]; then
      curl -fSL "https://github.com/jhonnold/berserk-networks/releases/latest/download/$NET" -o "$NET"
    fi
    make -j"$(nproc)" all \
      ARCH=native \
      CC="$CLANG_CC" \
      EXE="berserk-$TIER_ID" \
      PGOFLAGS=""
    BUILT=$( [ -x "berserk-$TIER_ID" ] && echo "berserk-$TIER_ID" || echo "berserk" )
    cp "$BUILT" "$OUT_BIN"
    popd >/dev/null
    ;;

  patricia)
    pushd "$SRC_DIR/engine" >/dev/null
    MF=$( [ -f Makefile ] && echo Makefile || echo makefile )
    sed -i -E \
      -e "s|g\+\+|$CLANG_CXX_STATIC|g" \
      -e "s|\bgcc\b|$CLANG_CC|g" \
      -e "s/-march=native/$CLANG_MARCH/g" \
      -e "s/-(flto-partition=one|lpthread|lrt)//g" \
      "$MF"
    make -j"$(nproc)" \
      CXX="$CLANG_CXX_STATIC" \
      CC="$CLANG_CC" \
      EXE="patricia-$TIER_ID"
    BUILT=$( [ -x "patricia-$TIER_ID" ] && echo "patricia-$TIER_ID" || find . -maxdepth 1 -type f -executable | head -n 1 )
    cp "$BUILT" "$OUT_BIN"
    popd >/dev/null
    ;;

  pawnocchio)
    pushd "$SRC_DIR" >/dev/null
    git submodule update --init --depth 1
    sed -i 's/const IS_LINUX_LIBC = .*/const IS_LINUX_LIBC = false;/' src/ThreadPool.zig
    sed -i 's/const USE_TBS = .*/const USE_TBS = false;/' src/pyrrhic.zig
    python3 - << 'ZIGPATCH'
from pathlib import Path
import re
bz = Path("build.zig")
txt = bz.read_text(encoding="utf-8")
txt = re.sub(r'[^\n]*addCSourceFile\([^;]*tbprobe\.c[^;]*\);\n?', '', txt, flags=re.S)
txt = re.sub(
    r'(\bb\.installArtifact\(([A-Za-z0-9_]+)\);)',
    r'\2.linkage = .dynamic;\n    \2.pie = true;\n    \2.root_module.pic = true;\n    \1',
    txt
)
bz.write_text(txt, encoding="utf-8")
ZIGPATCH
    NDK_SYSROOT="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/sysroot"
    LIBC_CONF="$WRAP_DIR/android-libc.conf"
    cat > "$LIBC_CONF" <<EOF
include_dir=$NDK_SYSROOT/usr/include
sys_include_dir=$NDK_SYSROOT/usr/include/aarch64-linux-android
crt_dir=$NDK_SYSROOT/usr/lib/aarch64-linux-android/29
msvc_lib_dir=
kernel32_lib_dir=
gcc_dir=
EOF
    zig build --release=fast \
      -Dtarget=aarch64-linux-android.29 \
      -Dcpu="$ZIG_CPU" \
      --libc "$LIBC_CONF" \
      --search-prefix "$NDK_SYSROOT/usr/lib/aarch64-linux-android/29" \
      --prefix "$SRC_DIR/zig-out"
    cp "$SRC_DIR/zig-out/bin/pawnocchio" "$OUT_BIN"
    popd >/dev/null
    ;;

  *)
    echo "Unknown engine: $ENGINE_ID" >&2
    exit 1
    ;;
esac

"$LLVM_STRIP" "$OUT_BIN" || true
chmod +x "$OUT_BIN"
ls -lh "$OUT_BIN"
