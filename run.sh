#!/usr/bin/env bash
set -euo pipefail
root=$(realpath "${1:?rootfs directory}")
image=$(realpath -m "${2:?new ext4 path}")
[[ $(id -u) = 0 && $root != / && -x $root/bin/sh && ! -e $image && $image != "$root"/* ]]
project=$(cd -- "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
stage=$(mktemp "$(dirname "$image")/.ext4.XXXXXX")
trap 'rm -rf "$tmp"; rm -f "$stage"' EXIT
cd "$tmp"
release=kernel-v7.3.7-r1138
pkg=linux-image-7.3.7-amd64-xxtxtop-desktop_7.3.7-1138_amd64.deb
url=https://github.com/XXTX-TOP/Linux-kernel_deb_builder/releases/download/$release
for file in SHA256SUMS SHA256SUMS.sig "$pkg"; do
  curl -fsSL --retry 3 "$url/$file" -o "$file"
done
gpg --batch --dearmor -o release.gpg "$project/release.asc"
gpgv --keyring "$tmp/release.gpg" SHA256SUMS.sig SHA256SUMS
awk -v file="$pkg" '$2 == file || $2 == "*" file {print; count++} END {exit count != 1}' SHA256SUMS | sha256sum --check
echo "f6f46c44ef7975140405ce0b4e2c01bc2d805b8665b12bf7e84f2a56833ce138  $pkg" | sha256sum --check
mkdir merged
cp -a --reflink=auto "$root/." merged/
dpkg-deb -x "$pkg" kernel
cp -a kernel/boot merged/
mkdir -p merged/lib/modules
cp -a kernel/lib/modules/. merged/lib/modules/ 2>/dev/null || cp -a kernel/usr/lib/modules/. merged/lib/modules/
modules=(merged/lib/modules/*)
[[ ${#modules[@]} = 1 && -d ${modules[0]} ]]
"$project/initramfs.sh" "$tmp/merged" "$(basename "${modules[0]}")" "$tmp/initrd.gz"
size=$(du -sm merged | cut -f1)
truncate -s "$((size * 2 + 256))M" "$stage"
mkfs.ext4 -q -F -L lfs-root -d merged "$stage"
e2fsck -fn "$stage"
mv "$stage" "$image"
cp kernel/boot/vmlinuz-* "$image.vmlinuz"
cp "$tmp/initrd.gz" "$image.initrd.gz"
