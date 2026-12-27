#!/bin/bash
# Rebuilds app/macos/Libraries/libsodium.dylib (arm64 and x86_64, macOS 12+)
# from an official libsodium release archive:
#   https://github.com/jedisct1/libsodium/releases/tag/1.0.22-RELEASE
# Usage: tool/build_libsodium_macos.sh path/to/libsodium-1.0.22.tar.gz
set -euo pipefail

sha256=adbdd8f16149e81ac6078a03aca6fc03b592b89ef7b5ed83841c086191be3349
archive=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
libraries=$(cd "$(dirname "$0")/../app/macos" && pwd)/Libraries
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

echo "$sha256  $archive" | shasum -a 256 -c -

build() {
  mkdir -p "$work/$1"
  tar xzf "$archive" -C "$work/$1" --strip-components 1
  cd "$work/$1"
  local flags="-O3 -arch $1 -mmacosx-version-min=12.0"
  ./configure --host="$2" --prefix="$work/$1/out" --disable-static \
    CFLAGS="$flags" LDFLAGS="$flags -Wl,-headerpad_max_install_names"
  make -j4
  make install
}

build arm64 aarch64-apple-darwin >"$work/arm64.log" 2>&1 &
arm=$!
build x86_64 x86_64-apple-darwin >"$work/x86_64.log" 2>&1 &
intel=$!
wait $arm || { tail -20 "$work/arm64.log"; exit 1; }
wait $intel || { tail -20 "$work/x86_64.log"; exit 1; }

mkdir -p "$libraries"
out=$libraries/libsodium.dylib
lipo -create "$work"/{arm64,x86_64}/out/lib/libsodium.dylib -output "$out"
strip -x "$out"
install_name_tool -id @rpath/libsodium.dylib "$out"
codesign --force --sign - "$out"
cp "$work/arm64/LICENSE" "$libraries/libsodium-LICENSE"
lipo -info "$out"
