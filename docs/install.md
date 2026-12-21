# Installing

You can install the clang-retro toolchain in three ways:

- With the install script. The script installs the compiler and the
  sysroots on a Linux x86_64 computer.
- With the Docker image. The image contains the compiler and the
  sysroots. It operates on all computers that operate Docker.
- With the full toolchain package. The package contains the compiler and
  all of the sysroots.

## Use the install script

1. Make sure that `curl`, `tar` and `xz` are on your computer.
2. Run this command:

       curl -fsSL https://clang-retro.github.io/install.sh | sh -s -- dos

   Replace `dos` with the targets that you need, for example
   `dos amiga win32`. Refer to [Targets](#targets).

3. Add the compiler to `PATH`:

       export PATH="$HOME/.local/opt/clang-retro/bin:$PATH"

4. Compile a program:

       clang --config=dos.cfg -Os hello.c -o hello.exe

The script puts the files in these directories:

| Directory | Contents |
| --- | --- |
| `~/.local/opt/clang-retro/bin` | `clang`, the linkers, the LLVM tools and the `--config` files |
| `~/.local/opt/clang-retro/lib/clang` | The headers of clang |
| `~/.local/opt/clang-retro/NAME` | A sysroot, for example `i8086-msdos` or `m68k-amigaos` |
| `~/.local/opt/clang-retro/sysroots/NAME` | A Windows or Mac sysroot, for example `win2k-xp` |
| `~/.local/opt/clang-retro/share/clang-retro` | Tools, examples and documents |

If you run the script as `root`, the script uses `/opt/clang-retro`.

The script accepts these options. Put them after `sh -s --`:

| Option | Function |
| --- | --- |
| `-p DIR` | Install in `DIR` |
| `-t TAG` | Install the release `TAG`, for example `v0.2.0`. The default is `nightly`. |
| `-l` | Show the names of the targets, and stop |

You can name more than one target, for example `dos atari`. The
name `all` installs all of the sysroots. When you run the script again,
it adds the sysroots that you name. It replaces a sysroot that you have
already. It downloads the compiler again only if the release has a
different compiler.

The script gets the compiler from the
[toolchain release](https://github.com/clang-retro/toolchain/releases).
It gets each sysroot from the release of the SDK repository that owns it,
for example `m68k-amigaos` from the amiga-sdk release. The `SYSROOTS.txt`
file of the toolchain release gives the repository of each sysroot.
Refer to [Where the files are](#where-the-files-are).

The script compares each file with the `SHA256SUMS` file of the release
that has the file. If a file is not correct, the script stops and does
not install it.

## Use the Docker image

1. Get the image:

       docker pull ghcr.io/clang-retro/dos

2. Compile a program in the current directory:

       docker run --rm -v "$PWD:/src" ghcr.io/clang-retro/dos clang -Os hello.c -o hello.exe

The image has these tags:

| Tag | Contents |
| --- | --- |
| `nightly` | The nightly release. The project makes it again each night. |
| `latest` | The most recent numbered release. If there is no numbered release, `latest` is the nightly release. You get this tag when you do not write a tag. |
| `v0.2.0` (for example) | The release `v0.2.0` |

The compiler is in `/opt/clang-retro`. The image uses `/src` as the
working directory. The image compiles for DOS when you do not give a
`--config` option. The image runs the command as the owner of
`/src`, thus you own the output files.

The images for this SDK are `ghcr.io/clang-retro/dos`. The image
`ghcr.io/clang-retro/toolchain` contains all of the sysroots.

## Use the full toolchain package

Download `clang-retro-linux-x86_64.tar.xz` or
`clang-retro-windows-x86_64.zip` from the
[releases of toolchain](https://github.com/clang-retro/toolchain/releases).
Extract it in a directory, then add its `bin` directory to `PATH`.

## Targets

The install script and the Docker images know these targets:

| Target | Sysroots | Systems | No `--config` in the image |
| --- | --- | --- | --- |
| `dos` | i8086-msdos, i386-msdos | MS-DOS, 16-bit and 32-bit | yes |
| `win16` | i8086-msdos | Windows 1.x, 2.x and 3.x | no |
| `win32` | sysroots/win9x-msvcrt, win9x-crtdll, win2k-xp, win32-picolibc, win-vista, win-vista-x64, winxp-x64, win-arm64, win-armv7, win-mips | Win32s, Windows NT 3.1 to 11, XP x64, Server 2003 x64 and 95, 98, ME, Windows on ARM | no |
| `amiga` | m68k-amigaos | AmigaOS 1.3 to 3.x | yes |
| `atari` | m68k-atari-tos | Atari ST, STe, TT and Falcon | yes |
| `cdi` | m68k-cdi | Philips CD-i | yes |
| `irix` | mips-sgi-irix | SGI IRIX | no |
| `solaris` | sparc-sun-solaris, i386-pc-solaris | Solaris, SPARC and x86 | no |
| `bsd` | i386-unknown-freebsd, i386-unknown-netbsd | FreeBSD and NetBSD, x86 | no |
| `sco` | i386-pc-sco | SCO UnixWare and OpenServer | yes |
| `aix` | powerpc-ibm-aix, i386-ibm-aixps2 | AIX and AIX PS/2 | no |
| `macos` | sysroots/macos-classic | Classic Mac OS, 68k and PowerPC | no |
| `macosx` | sysroots/macosx10.0, macosx10.4, macos11 | Mac OS X and macOS, also macOS 11 and later on Apple silicon ([macOS 11](https://clang-retro.github.io/dos-sdk/mac/macos11/)) | no |

The image of a target has the name `ghcr.io/clang-retro/TARGET`.
You can also give the name of one sysroot to the install script,
for example `m68k-atari-tos`.

## Where the files are

| File | Release |
| --- | --- |
| The compiler, the full packages, `SYSROOTS.txt` | [clang-retro/toolchain](https://github.com/clang-retro/toolchain/releases/tag/nightly) |
| `i8086-msdos`, `i386-msdos` | [clang-retro/dos-sdk](https://github.com/clang-retro/dos-sdk/releases/tag/nightly) |
| The Windows sysroots | [clang-retro/win32-sdk](https://github.com/clang-retro/win32-sdk/releases/tag/nightly) |
| `m68k-amigaos` | [clang-retro/amiga-sdk](https://github.com/clang-retro/amiga-sdk/releases/tag/nightly) |
| `m68k-atari-tos` | [clang-retro/atari-sdk](https://github.com/clang-retro/atari-sdk/releases/tag/nightly) |
| `m68k-cdi` | [clang-retro/cdi-sdk](https://github.com/clang-retro/cdi-sdk/releases/tag/nightly) |
| `mips-sgi-irix`, the Solaris and BSD sysroots | [clang-retro/unix-sdk](https://github.com/clang-retro/unix-sdk/releases/tag/nightly) |
| `i386-pc-sco` | [clang-retro/sco-sdk](https://github.com/clang-retro/sco-sdk/releases/tag/nightly) |
| `powerpc-ibm-aix`, `i386-ibm-aixps2` | [clang-retro/aix-sdk](https://github.com/clang-retro/aix-sdk/releases/tag/nightly) |
| `macosx10.0`, `macosx10.4`, `macos11` | [clang-retro/macosx-sdk](https://github.com/clang-retro/macosx-sdk/releases/tag/nightly) |
| `macos-classic` | [clang-retro/mac-sdk](https://github.com/clang-retro/mac-sdk/releases/tag/nightly) |

Each release has a `SHA256SUMS` file. Each sysroot file has the name
`clang-retro-sysroot-NAME.tar.xz`.

Before December 2026, the
[dos-sdk releases](https://github.com/clang-retro/dos-sdk/releases) had
the compiler and all of the sysroots. The dos-sdk `nightly` release
still has the Linux packages and `SYSROOTS.txt`, thus old links and
scripts continue to operate. Use the toolchain release for new work.
