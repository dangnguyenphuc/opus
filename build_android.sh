#!/usr/bin/env bash
set -euo pipefail

# ===== INPUT CHECK =====
if [[ $# -lt 1 ]]; then
  echo "Usage: $0 [arm64|armv7a] [extra cmake args: \n
  -DOPUS_DRED=ON/OFF\n
  -DOPUS_DEEP_PLC=ON|OFF\n
  -DOPUS_OSCE=ON|OFF]"
  exit 1
fi

case "$1" in
  arm64)
    ARCH="arm64-v8a"
    ;;
  armv7a)
    ARCH="armeabi-v7a"
    ;;
  *)
    echo "Usage: $0 [arm64|armv7a] [extra cmake args:
  -DOPUS_DRED=ON/OFF
  -DOPUS_DEEP_PLC=ON/OFF
  -DOPUS_OSCE=ON/OFF]"
    exit 1
    ;;
esac

# Shift to leave only extra cmake args in $@
shift

# ===== CONFIG =====
NDK="${NDK:-/home/dangnp/tools/android-ndk/android-ndk-r25c}"
API=21
OPUS_SRC_DIR="$(pwd)"
PREFIX_DIR="$OPUS_SRC_DIR/install/$ARCH"
BUILD_DIR="$OPUS_SRC_DIR/build/$ARCH"

# ===== PREPARE =====
echo "=== Building libopus for $ARCH (API $API) ==="
echo "NDK:        $NDK"
echo "Source dir: $OPUS_SRC_DIR"
echo "Build dir:  $BUILD_DIR"
echo "Prefix:     $PREFIX_DIR"
echo

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR" "$PREFIX_DIR"

# ===== CONFIGURE =====
cmake -S "$OPUS_SRC_DIR" -B "$BUILD_DIR" \
    -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=$ARCH \
    -DANDROID_PLATFORM=android-$API \
    -DBUILD_SHARED_LIBS=ON \
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
    -DOPUS_BUILD_PROGRAMS=OFF \
    -DCMAKE_INSTALL_PREFIX="$PREFIX_DIR" \
    -DCMAKE_BUILD_TYPE=Release \
    "$@"

# ===== BUILD =====
cmake --build "$BUILD_DIR" --parallel "$(nproc)"

# ===== INSTALL =====
cmake --install "$BUILD_DIR"

# ===== DONE =====
echo
echo "=== Build finished! ==="
echo "libopus.so:   $PREFIX_DIR/lib"
echo "Headers:      $PREFIX_DIR/include"
echo