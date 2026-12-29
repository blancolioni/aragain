# aragain

aragain is a Z-machine interpreter for [Rose](https://rose-os.org). It
plays version 3 stories, such as Zork I, on Rose's console. A game is the
process's memory, which Rose keeps, so a game in progress survives a
restart.

aragain is the Rose package `Game.Aragain` (version in
`idl/game-aragain.idl`). Its command is `aragain`, and its qualified name
is `game.aragain.aragain`.

## Layout

- `core/` — the Z-machine. It needs nothing from Rose.
- `src/` — the Rose command: reads the story and gives the machine a
  screen on the console's terminal.
- `idl/` — the package's and the command's IDL, from which idle generates
  the command's spec, main and metadata.
- `tests/` — host tests of the core: Zork I, played from
  `zork1.commands`, against `zork1.expected`.

## Building

Testing the core needs only a host GNAT and Alire:

    make test

Building for Rose needs the Rose SDK, a `rose-sdk-VERSION-ARCH.tar.xz`
archive for one architecture (ADR 0076 in the Rose tree), and idle, Rose's
IDL compiler. Each Rose release attaches an SDK for each architecture, and
a built Rose tree makes one with `make ARCH=x86_64 sdk`. The GCC that
builds aragain must have the same major version as the one that built the
SDK, which the SDK checks.

    tar -xJf rose-sdk-0.6.0-x86_64.tar.xz
    make toolchain                       # once: the host GNAT, as Rose's

    make ROSE_SDK=$PWD/rose-sdk-0.6.0-x86_64
    make ROSE_SDK=$PWD/rose-sdk-0.6.0-x86_64 package

aragain is built for the SDK's architecture. `make package` writes
`build/packages/ARCH/game-aragain-VERSION.zip` (ADR 0077 in the Rose
tree), for the SDK's Rose series, signed by a test key that it makes in
`build/package-keys` unless `KEY` names another. A Rose installs only a
package signed by a key it trusts, so a release is signed again with the
Rose release key (blancolioni/rose#2242), and published in the `rose`
source.

Issue numbers in the source comments, such as `#1039`, are
blancolioni/rose's, where aragain began.

## Licence

GNU General Public License, version 3 or later: see `LICENSE`.

`tests/zork1.z3` is Zork I, release 119, from
[historicalsource/zork1](https://github.com/historicalsource/zork1), which
Microsoft released under the MIT licence in November 2025: see
`tests/zork1.LICENSE`. The licence covers the copyright, not the Zork
trademark.
