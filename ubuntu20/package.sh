#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bin=target/release/herdr-app
[[ $("$bin" --version) == 'herdr-app 0.1.21' ]]
deps=$(ldd "$bin")
if grep -q 'not found' <<<"$deps"; then echo "$deps" >&2; exit 1; fi
glibc=$(readelf -V "$bin" | grep -oE 'GLIBC_[0-9.]+' | sort -Vu | tail -1)
echo "Highest required GLIBC symbol version: $glibc"
dpkg --compare-versions "${glibc#GLIBC_}" le 2.31
if grep -aFq "$HOME/" "$bin"; then echo 'Local path in binary' >&2; exit 1; fi
name=herdr-app-0.1.21-ubuntu20.04-x86_64
mkdir -p dist
work=$(mktemp -d)
trap 'rm -r -- "$work"' EXIT
mkdir "$work/$name"
install -m755 ubuntu20/install.sh "$bin" "$work/$name/"
install -m644 LICENSE THIRD-PARTY-NOTICES ubuntu20/README.md assets/icons/herdr-ui-icon-clean.png "$work/$name/"
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -C "$work" -czf "dist/$name.tar.gz" "$name"
(cd dist && sha256sum "$name.tar.gz" > SHA256SUMS)
