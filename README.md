# NeoSTGames

Games, demos and a development kit for the Atari ST and STE. The primary target is a 1 MiB colour PAL machine with a stock Motorola 68000.

**Two productions are released: [NeoST Megademo and Valbrume](#released).** Everything else is [in development](#in-development) and must be built from source.

## Released

### NeoST Megademo

[![Atari 1040ST picture from NeoST Megademo](demos/neostmegademo/tests/1040-ST.png)](demos/neostmegademo/README.md)

A demo lasting 10 minutes and 20 seconds, on one 720 KiB disk.

[![Play NeoST Megademo in your browser](https://img.shields.io/badge/Play%20NeoST%20Megademo%20in%20your%20browser-Start-orange?style=for-the-badge)](https://habib256.github.io/neost/?machine=st&mem=1m&rom=etos192fr.img&disk=https://raw.githubusercontent.com/habib256/neostgames/main/releases/Megademo.st)

The button starts the released disk in [NeoST](https://github.com/habib256/neost), with nothing to install.

**[Download Megademo.st](releases/Megademo.st)** · [Guide](demos/neostmegademo/README.md) · [Timeline and credits](demos/neostmegademo/VERSION-10MIN.md) · [All scenes](demos/neostmegademo/tests/NeoST-Megademo-ST.png)

Boot a **copy** of the disk in drive A on a colour PAL ST or STE with 1 MiB. Leave the disk in the drive while the demo runs.

### Valbrume · The Goblin Raid 1.1

[![The six harbor districts of Valbrume in combat](docs/valbrume-port-release.png)](games/valbrume/README.md)

A beat 'em up with eleven locations and 47 encounters, an arena, hammer magic and a playable demo of its moves, on one disk.

[![Play Valbrume in your browser](https://img.shields.io/badge/Play%20Valbrume%20in%20your%20browser-Start-orange?style=for-the-badge)](https://habib256.github.io/neost/?valbrume)

The button opens [NeoST](https://github.com/habib256/neost), compiled to WebAssembly, with the released disk taken straight from this repository. Nothing to install. Loading takes about 40 seconds, as on a real floppy drive. **Ctrl** is Fire, the arrow keys move Bram, and phones get an on-screen joystick. Your progress lasts for the session: use **⤓ Download A:** on the page to keep the disk with your saves. The browser runs an ST with 2 MiB, because the free EmuTOS ROM leaves too little memory for the game on 1 MiB.

**[Download Valbrume.st](releases/Valbrume.st)** · [Guide](games/valbrume/README.md) · [Controls](games/valbrume/SERMENTS.md) · [Combat mechanics](games/valbrume/RAID.md)

**Play it on your computer:** with [NeoST](https://github.com/habib256/neost) built next to this repository and a TOS 1.04 ROM in its `roms` folder, run this from the repository root. It boots a temporary copy of the released disk, so the tracked image is never modified.

```sh
export NEOST_ROOT="$(cd ../neost && pwd)"
make play-valbrume
```

In any other emulator, or on a real machine, boot a **writable copy** in drive A on a color ST or STE with 1 MiB. The game saves your progress on the disk. Version 1.1 fits a standard 80-track disk (720 KiB) and leaves 36 KiB free before saving. To keep your progress, copy any `VALBRM1.SAV` and `VALBRM2.SAV` files from the old disk to the new copy. Testing covered emulated ST and STE systems. Physical hardware remains untested.

## In development

You can build and run these productions, but they may change or break at any time. No disk is offered for download.

| Production | Type | Status | Build | Disk |
| --- | --- | --- | --- | --- |
| [Valbrume II · Beyond the Seas](games/valbrume2/README.md) | Game | Sea crossing, twenty platform rooms and a rotating tower climb into the snow | `make valbrume-ii` | `games/valbrume2/out/Beyond.st` |
| [Valbrume III · The Long Descent](games/valbrume3/README.md) | Game | Skiing prototype with 50 levels, seven mounts and ten practice courses | `make valbrume-iii` | `games/valbrume3/out/Descent.st` |
| [Étincelle](games/etincelle/README.md) | Game | In development | `make etincelle` | `games/etincelle/out/Etincelle.st` |
| [NeoST Megademo II](demos/neostmegademo2/README.md) | Demo | In development | `make megademo2` | `demos/neostmegademo2/out/NeoST Megademo II.st` |
| [Scrolling](demos/neostmegademo2/SCROLLING.md) | Demo | In development | `make scrolling` | `demos/neostmegademo2/out/Scrolling.st` |
| [Iron Dawn](demos/neostmegademo-belier/LISEZMOI.md) | Demo, alternate art for the first Megademo | In development | `make belier` | `demos/neostmegademo-belier/out/NeoST - Iron Dawn.st` |
| [Vibe](demos/vibedemo/README.md) | Demo | In development | `make vibe` | `demos/vibedemo/out/VibeDemo.st` |

`make valbrume` keeps the original campaign and its `Iles.st` disk available for regression tests. Beyond the Seas builds independently. See the [controls](games/valbrume/SERMENTS.md) and [combat mechanics](games/valbrume/RAID.md).

The [SDK](sdk/README.md) has its own [version and compatibility notes](sdk/docs/VERSION.md). You can copy its directory into a separate project. It needs no emulator source, game data or ROM to build.

The [asset selector](sdk/README.md#choosing-a-codec-for-an-external-asset) compares compressed size, loader code, RAM and decode time. See the [bank benchmarks](tools/BANQUES.md) for ST and STE results with real game data, including floppy reads.

## Where disks go

| Directory | Contents | In Git |
| --- | --- | --- |
| [`releases/`](releases/) | Latest version of each released production, and nothing else | Yes |
| `out/rc/` | Numbered release candidates and their packages | No |
| `out/tests/` | Test disks of productions in development | No |
| `out/` inside each project | Build output | No |

- `make release` rebuilds NeoST Megademo and Valbrume and updates `releases/`.
- `make snapshot` rebuilds everything and copies the development disks to `out/tests/`.
- `make check` rebuilds everything and compares the files on each disk with its reference, ignoring volume IDs and timestamps. A difference in a released disk is an error. For development disks, a difference or a missing local reference is only reported.

To release another production, add its name to `RELEASES` in [tools/disks.rb](tools/disks.rb), extend the `release` target in the [Makefile](Makefile) and move its entry to [Released](#released).

## Build from source

Every build uses GNU Make and Motorola-syntax VASM. Set `VASM` to an absolute executable path, or install `vasmm68k_mot` in `tools/bin/` or on PATH.

| To build | Also install |
| --- | --- |
| Étincelle | Ruby, host C99 compiler, mtools |
| Valbrume I | Ruby, mtools, Node.js 20 |
| Valbrume II | Ruby, host C compiler, mtools, Node.js 20, ImageMagick 7 and [Pack68](sdk/tools/pack68/UTILISATION.md) |
| Valbrume III prototype | Ruby 3+, host C99 compiler, mtools, Node.js and ImageMagick 7 |
| All demos | Ruby, mtools, Python 3 with Pillow, host C and C++17 compilers, m68k-elf GCC and binutils, LZ4 (library and CLI), ImageMagick 7, patch |
| Megademo II | The demo tools above and [Pack68](sdk/tools/pack68/UTILISATION.md) |

See the [toolchain notes](demos/neostmegademo/README.md) for the VASM revision. `make` builds everything and `make help` lists the targets.

## Run and test

[NeoST](https://github.com/habib256/neost) is a separate emulator project. Set `NEOST_ROOT` to its absolute path (default `../neost`). It must contain `build/neost`, `build/neost-headless` and your own `roms/tos104uk.img` and `roms/tos162uk.img`. ROMs and the assembler are not included here.

| Command | Purpose |
| --- | --- |
| `make run-valbrume-i`, `make run-valbrume-ii`, `make run-valbrume-iii`, `make run-valbrume`, `make run-etincelle`, `make run-vibe` | Build and play in NeoST |
| `make test-changed` | Test what your local changes affect. Add `BASE=HEAD~1` to include the last commit |
| `make test`, `make test-long` | Short and full test suites |
| `make test-valbrume-i` | Test The Goblin Raid |
| `make test-valbrume-ii` | Test Beyond the Seas on emulated ST and STE |
| `make test-valbrume-iii` | Test The Long Descent on emulated ST and STE. Add `LONG=1` for four full descents |
| `make test-valbrume-disk` | Boot the rebuilt Valbrume disk on emulated ST and STE |
| `make -C sdk test` | Test the SDK without an emulator |
| `make bench` | Run the benchmarks |
| `make bench-poses COLUMNS=1 STRIPS=1 COMPACT=1 FULL=1` | Compare renderer costs across all shifts of two game sprites |
| `make bench-boot` | Rebuild Étincelle, the standalone climb and Valbrume III and [measure disk startup, RAM and program sizes](tools/BANQUES.md#démarrage-des-jeux) on emulated ST and STE |

The [performance log](games/valbrume/raid/BANC.md) separates emulator measurements from tests on physical hardware.

## Project directory

| Directory | Contents |
| --- | --- |
| [games](games/) · [demos](demos/) | Productions, each with its own guide |
| [sdk](sdk/) | 68000 routines, tools and tests. [Assembly interfaces](sdk/docs/CONTRATS.md) |
| [examples](examples/DEPART.md) | Starting points for a new project |
| [assets](assets/) · [tools](tools/) | Shared generators and host tools |
| [benchmarks](benchmarks/PROFILS.md) | Measurement profiles |
| [docs](docs/ORGANISATION.md) | Workspace layout and [migration notes](docs/MIGRATION.md) |

## Credits and licensing

Original NeoST productions by Arnaud Verhille. Code is distributed under [GPL version 3](LICENSE). The Rubik and Nunito fonts retain their [SIL Open Font Licenses](demos/neostmegademo/polices/). The first demo adapts Bill Bertram's 2006 photograph [Atari 1040STf](https://commons.wikimedia.org/wiki/File:Atari_1040STf.jpg), [CC BY 2.5](https://creativecommons.org/licenses/by/2.5/), with a new screen, lighting and space background. See the [illustration credits](demos/neostmegademo/VERSION-10MIN.md) and [Spectrum 512 converter provenance](tools/spectrum512/ORIGINE.md).
