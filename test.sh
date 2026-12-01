#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'sudo rm -rf "$tmp"' EXIT
mkdir -p "$tmp/root/bin"
cp /bin/busybox "$tmp/root/bin/"
ln -s busybox "$tmp/root/bin/sh"
sudo ./run.sh "$tmp/root" "$tmp/disk.ext4"
sudo debugfs -R 'stat /bin/busybox' "$tmp/disk.ext4" 2>/dev/null | grep Inode
test -s "$tmp/disk.ext4.vmlinuz"
file "$tmp/disk.ext4.vmlinuz"
gzip -t "$tmp/disk.ext4.initrd.gz"
