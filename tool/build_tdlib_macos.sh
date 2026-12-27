#!/bin/bash
# Builds app/macos/Libraries/libtdjson.dylib (arm64, macOS 12+), which git
# ignores. Needs Xcode, CMake, and gperf.
#
#   git init td && cd td
#   git fetch --depth 1 https://github.com/tdlib/td.git \
#     ba53e6aefe05047ca11c476bfad519c5d580e7d5 && git checkout FETCH_HEAD
#
# OpenSSL: https://github.com/openssl/openssl/releases/tag/openssl-3.5.10
# Usage: tool/build_tdlib_macos.sh path/to/td path/to/openssl-3.5.10.tar.gz
set -euo pipefail

commit=ba53e6aefe05047ca11c476bfad519c5d580e7d5
sha256=809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03
td=$(cd "$1" && pwd)
archive=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
libraries=$(cd "$(dirname "$0")/../app/macos" && pwd)/Libraries
jobs=${JOBS:-8}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

echo "$sha256  $archive" | shasum -a 256 -c -
[ "$(git -C "$td" rev-parse HEAD)" = "$commit" ] || {
  echo "TDLib must be at $commit" >&2
  exit 1
}
[ -z "$(git -C "$td" status --porcelain --untracked-files=no)" ] || {
  echo "TDLib has local changes" >&2
  exit 1
}

mkdir "$work/openssl" "$work/build"
tar xzf "$archive" -C "$work/openssl" --strip-components 1
cd "$work/openssl"
./Configure darwin64-arm64-cc no-shared no-tests -mmacosx-version-min=12.0 \
  --prefix="$work/ssl" --openssldir=/usr/local/etc/orbit-no-openssl
make -j"$jobs" -s build_libs
make -s install_dev

cd "$work/build"
cmake -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0 \
  -DOPENSSL_USE_STATIC_LIBS=TRUE \
  -DOPENSSL_ROOT_DIR="$work/ssl" \
  "-DCMAKE_CXX_FLAGS=-ffile-prefix-map=$td=td -ffile-prefix-map=$work=build" \
  "$td"
cmake --build . --target tdjson -j"$jobs"

mkdir -p "$libraries"
out=$libraries/libtdjson.dylib
cp -L libtdjson.dylib "$out"
strip -x "$out"
install_name_tool -id @rpath/libtdjson.dylib "$out"
codesign --force --sign - "$out"
otool -L "$out"
