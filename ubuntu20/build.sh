#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. /etc/os-release
[[ "$ID:$VERSION_ID:$(uname -m)" == ubuntu:20.04:x86_64 ]] || { echo 'Build on Ubuntu 20.04 x86_64' >&2; exit 1; }
git submodule update --init --depth 1 vendor/ghostty
export RUSTUP_TOOLCHAIN=1.95
rustc --version | grep '^rustc 1.95.0 '
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT
mkdir "$work/bin"
if ! command -v clang >/dev/null; then
    ln -s "$(command -v clang-10)" "$work/bin/clang"
fi
export PATH="$work/bin:$PATH"
export LIBCLANG_PATH="${LIBCLANG_PATH:-/usr/lib/llvm-10/lib}"
if ! pkg-config --exists xkbcommon xkbcommon-x11; then
    (
        cd "$work"
        apt-get download libxkbcommon-dev libxkbcommon-x11-dev libxcb-xkb-dev
        for deb in *.deb; do dpkg-deb -x "$deb" deps; done
    )
    lib="$work/deps/usr/lib/x86_64-linux-gnu"
    for f in "$lib"/*.so; do
        target=$(readlink "$f")
        if [[ ! -e "$f" ]]; then
            test -e "/usr/lib/x86_64-linux-gnu/$target"
            ln -s "/usr/lib/x86_64-linux-gnu/$target" "$lib/$target"
        fi
    done
    export LIBRARY_PATH="$lib${LIBRARY_PATH:+:$LIBRARY_PATH}"
    export CPATH="$work/deps/usr/include${CPATH:+:$CPATH}"
fi
export ZIG="${ZIG:-zig}"
if ! command -v "$ZIG" >/dev/null; then
    curl -fsSL --retry 3 https://ziglang.org/download/0.16.0/zig-x86_64-linux-0.16.0.tar.xz -o "$work/zig.tar.xz"
    echo "70e49664a74374b48b51e6f3fdfbf437f6395d42509050588bd49abe52ba3d00  $work/zig.tar.xz" | sha256sum -c -
    tar -xf "$work/zig.tar.xz" -C "$work"
    export ZIG="$work/zig-x86_64-linux-0.16.0/zig"
fi
[[ $("$ZIG" version) == 0.16.0 ]]
export CARGO_PROFILE_RELEASE_OPT_LEVEL=2 CARGO_PROFILE_RELEASE_CODEGEN_UNITS=32
export RUSTFLAGS="--remap-path-prefix=$HOME=/build/home --remap-path-prefix=$PWD=/build/herdr-app"
export CFLAGS="${CFLAGS:-} -ffile-prefix-map=$PWD=/build/herdr-app -ffile-prefix-map=$HOME=/build/home"
cargo build --release --locked -j "${JOBS:-8}"
