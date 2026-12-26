# aragain

aragain is a Z-machine interpreter for [Rose](https://rose-os.org). It
plays version 3 stories, such as Zork I, on Rose's console. A game is the
process's memory, which Rose keeps, so a game in progress survives a
restart.

aragain is the Rose package `Games.Aragain` (version in
`idl/games-aragain.idl`). Its command is `aragain`, and its qualified name
is `games.aragain.aragain`.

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

Building for Rose needs a Rose tree with its userland run-time system and
library built, and idle, Rose's IDL compiler. Until the Rose SDK is
released (blancolioni/rose#2241), a link `rose` in this directory names
that tree:

    # in the Rose tree, once for each ARCH
    make ARCH=x86_64 config interfaces version user-library

    # here, once
    make rose ROSE_ROOT=~/git/rose
    make toolchain                       # the host GNAT, as Rose's

    make ARCH=x86_64                     # or alr build
    make ARCH=x86_64 package

`make package` writes `build/packages/ARCH/games-aragain-VERSION.zip`
(ADR 0077 in the Rose tree), signed by the Rose tree's test key unless
`KEY` names another, so a Rose built from that tree trusts it. Releases
are re-signed with the Rose release key (blancolioni/rose#2242).

Issue numbers in the source comments, such as `#1039`, are
blancolioni/rose's, where aragain began.

## Licence

GNU General Public License, version 3 or later: see `LICENSE`.

`tests/zork1.z3` is Zork I, release 119, from
[historicalsource/zork1](https://github.com/historicalsource/zork1), which
Microsoft released under the MIT licence in November 2025: see
`tests/zork1.LICENSE`. The licence covers the copyright, not the Zork
trademark.
