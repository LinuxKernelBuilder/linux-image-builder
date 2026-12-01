#!/usr/bin/env bash
# Build a small boot probe using modules from the kernel embedded in the ext4 image.
set -euo pipefail
root=$1 version=$2 output=$3
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"/{bin,proc,sys,dev,target,modules}
install -m755 /bin/busybox "$tmp/bin/"
install -m755 "$(dirname "$0")/guest-init" "$tmp/init"
depmod -b "$root" "$version"
for module in virtio_pci virtio_blk ext4; do
  modprobe -d "$root" -S "$version" --show-depends "$module"
done | awk '$1=="insmod" && !seen[$2]++ {print $2}' > "$tmp/dependencies"
i=0
while read -r path; do
  dest=$(printf '%s/modules/%03d.ko' "$tmp" "$i")
  case "$path" in
    *.zst) zstd -dc "$path" > "$dest";;
    *.xz) xz -dc "$path" > "$dest";;
    *.gz) gzip -dc "$path" > "$dest";;
    *) cp "$path" "$dest";;
  esac
  ((i+=1))
done < "$tmp/dependencies"
rm "$tmp/dependencies"
(cd "$tmp" && find . -print0 | sort -z | cpio --null -o -H newc --owner=0:0 2>/dev/null) | gzip -n > "$output"
