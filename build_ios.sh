#!/usr/bin/env bash
set -e

# ===== INPUT CHECK =====
if [[ $# -lt 1 ]]; then
  echo "Usage: $0 [arm64|armv7] [extra cmake args: \n
  -DOPUS_DRED=ON/OFF\n
  -DOPUS_DEEP_PLC=ON|OFF\n
  -DOPUS_OSCE=ON|OFF]"
  exit 1
fi

case "$1" in
  arm64)
    ARCH="arm64"
    ;;
  armv7)
    ARCH="armv7"
    ;;
  *)
    echo "Usage: $0 [arm64|armv7] [extra cmake args:
  -DOPUS_DRED=ON/OFF
  -DOPUS_DEEP_PLC=ON/OFF
  -DOPUS_OSCE=ON/OFF]"
    exit 1
    ;;
esac

# Shift to leave only extra cmake args in $@
shift

########################################
# Opus iOS arm64 (Designed for iPhone)
# DRED + DEEP PLC + OSCE enabled
########################################

OPUS_ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$OPUS_ROOT/build/ios-$ARCH"
INSTALL_DIR="$BUILD_DIR/install/ios-$ARCH"
MIN_IOS_VERSION="13.0"

echo "======================================"
echo " Building Opus for iOS $ARCH"
echo "======================================"

# iOS SDK
SDK_PATH=$(xcrun --sdk iphoneos --show-sdk-path)

# Clean
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Configure with CMake
cmake -S "$OPUS_ROOT" -B "$BUILD_DIR" \
  -DCMAKE_C_FLAGS="-fvisibility=hidden -fvisibility-inlines-hidden" \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_SYSROOT="$SDK_PATH" \
  -DCMAKE_OSX_ARCHITECTURES=$ARCH \
  -DCMAKE_OSX_DEPLOYMENT_TARGET="$MIN_IOS_VERSION" \
  -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR" \
  -DBUILD_SHARED_LIBS=OFF \
  "$@"

# Build
cmake --build "$BUILD_DIR" -j$(sysctl -n hw.ncpu)

# Install
cmake --install "$BUILD_DIR"

echo
echo "======================================"
echo " Build complete"
echo "======================================"
echo "Library:"
echo "  $INSTALL_DIR/lib/libopus.a"
echo
echo "Verify architecture:"
lipo -info "$INSTALL_DIR/lib/libopus.a"
