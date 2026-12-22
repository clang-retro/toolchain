# clang-retro toolchain

One clang and LLVM for retro systems: DOS, Windows from 1.0 to 11,
OS/2, the Amiga, the Atari ST, the Philips CD-i, classic Mac OS, Mac OS X,
macOS 11 to 27 and classic UNIX.

This repository builds the compiler and the full packages for Linux and
Windows. It publishes them every night. Each SDK repository publishes its
own sysroots.

## Install

```sh
curl -fsSL https://clang-retro.github.io/install.sh | sh -s -- dos amiga win32
export PATH="$HOME/.local/opt/clang-retro/bin:$PATH"
clang --config=dos.cfg -Os hello.c -o hello.exe
```

You can also use a Docker image (`ghcr.io/clang-retro/TARGET`) or the
full package from the
[nightly release](https://github.com/clang-retro/toolchain/releases/tag/nightly).

## More

- [Installing](docs/install.md): the install script, the Docker images,
  the packages and the targets
- [CMake](docs/cmake.md): build with CMake
- [Packages and CI](docs/ci.md): how CI builds and publishes the
  toolchain, and how other repositories use it
- [All clang-retro projects](https://clang-retro.github.io/)

Apache License 2.0 with LLVM Exceptions. Refer to [LICENSE](LICENSE).
