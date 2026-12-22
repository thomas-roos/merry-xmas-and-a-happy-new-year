#!/bin/bash
# Copy a build of xmas-image into os/, where the page boots it from.
# Usage: scripts/install-os.sh <build>/tmp/deploy/images/unkernel
set -euo pipefail
site=$(cd "$(dirname "$0")/.." && pwd)
web=$1/unkernel-web
install -d "$site/os/xterm"
install -m 0644 "$web/unkernel.wasm" "$web/unkernel.mjs" "$site/os/"
install -m 0644 "$web"/xterm/* "$site/os/xterm/"
install -m 0644 "$1/xmas-image-unkernel.rootfs.cpio.gz" "$site/os/xmas.cpio.gz"
# What a visitor downloads: GitHub Pages serves all but the cpio gzipped.
total=0
for f in unkernel.wasm unkernel.mjs xterm/xterm.js xterm/xterm.css xterm/addon-fit.js boot.mjs xmas.cpio.gz; do
	case $f in *.gz) n=$(stat -c %s "$site/os/$f") ;; *) n=$(gzip -6c "$site/os/$f" | wc -c) ;; esac
	printf '%8d  %s\n' "$n" "$f"
	total=$((total + n))
done
printf '%8d  total\n' "$total"
