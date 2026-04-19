#!/usr/bin/env bash
set -e

########################################
# Opus iOS arm64 (Designed for iPhone)
# DRED + DEEP PLC + OSCE enabled
########################################

OPUS_ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$OPUS_ROOT/build/ios-arm64"
INSTALL_DIR="$BUILD_DIR/install"
MIN_IOS_VERSION="13.0"

echo "======================================"
echo " Building Opus for iOS arm64"
echo " Target: My Mac (Designed for iPhone)"
echo " Features: DRED + DEEP PLC + OSCE"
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
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET="$MIN_IOS_VERSION" \
  -DCMAKE_INSTALL_PREFIX="$INSTALL_DIR" \
  -DBUILD_SHARED_LIBS=OFF \
  -DOPUS_DRED=ON \
  -DOPUS_DEEP_PLC=ON \
  -DOPUS_OSCE=ON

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
