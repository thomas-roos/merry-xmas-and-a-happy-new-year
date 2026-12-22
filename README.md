# Merry Xmas and a Happy New Year

A Linux distribution that boots in the browser into an ASCII animation: snow,
a tree and a sleigh, then a countdown and fireworks. About 1.3 MB to download,
with the kernel.

**https://thomas-roos.github.io/merry-xmas-and-a-happy-new-year/**

It needs a browser with WebAssembly JSPI; others show a picture. Ctrl+C stops
the animation and leaves you in the shell.

| | gzipped |
|---|---|
| Linux 7.3.8, compiled to WebAssembly | 719 kB |
| Root file system: musl, busybox and the animation | 383 kB |
| Browser SDK of unkernel | 99 kB |
| Terminal (xterm.js) and boot script | 71 kB |

- [unkernel](https://unkernel.dev) runs the Linux kernel in the browser.
- [meta-unkernel](https://github.com/thomas-roos/meta-unkernel) builds it with
  Yocto; its `unkernel-tiny` distribution is the base here.
- `meta-xmas/` adds the animation, which is one awk script:
  [`xmas.awk`](meta-xmas/recipes-core/xmas/files/xmas.awk).
- `os/` holds the built files that the page boots.

Build and install:

```sh
bitbake-setup init bitbake-setup.conf.json xmas   # then source its init-build-env
bitbake xmas-image
scripts/install-os.sh tmp/deploy/images/unkernel  # from the build directory, with the script's path
```

The sources here are MIT licensed. The kernel and busybox in `os/` are
GPL-2.0-only; meta-unkernel's recipes fetch and build their sources.
