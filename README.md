# NeoSTGames

An Atari ST and STE development kit, two games and five demo disks. The primary target is a 1 MiB colour PAL machine with a stock Motorola 68000. The [SDK](sdk/README.md) can be copied into a separate project. It needs no emulator source, game data or ROM to build.

[![Étincelle running on an emulated Atari ST](docs/etincelle.png)](games/etincelle/README.md)

## Project directory

| Task | Where to start |
| --- | --- |
| Play or distribute | [Bootable disks and release candidates](releases/) |
| Develop a game | [Valbrume](games/valbrume/) · [Étincelle](games/etincelle/) |
| Explore effects | [Vibe](demos/vibedemo/) · [Megademo](demos/neostmegademo/) · [Iron Dawn](demos/neostmegademo-belier/LISEZMOI.md) · [Megademo II and Scrolling](demos/neostmegademo2/) |
| Use the standalone SDK | [SDK](sdk/) · [Assembly interfaces](sdk/docs/CONTRATS.md) · [Examples](examples/DEPART.md) |
| Work on host tools or art | [Tools](tools/) · [Shared Valbrume generators](assets/valbrume/) |
| Measure performance | [Benchmark profiles](benchmarks/PROFILS.md) |

Use `make help` at the repository root. See the [workspace layout](docs/ORGANISATION.md) for local files and build paths.

## Play

Download a disk image and boot a **copy** in drive A. Keep the disk mounted during play. Use joystick port 1.

| 720 KiB disk | Start here |
| --- | --- |
| [Vibe](releases/VibeDemo.st) | [320 particles, wireframe animation and original YM2149 score](demos/vibedemo/README.md) |
| [Valbrume I · The Goblin Raid](releases/Valbrume-I-RC16.st) | Press Fire at the title, then choose Start Game or Combat School. [Quick guide](games/valbrume/SERMENTS.md) · [RC16 with screenshots](releases/Valbrume-I-RC16.zip) |
| [Valbrume (earlier build)](releases/Valbrume.st) | Fire starts the campaign. Right + Fire goes to the harbour, Left + Fire to the Ash Mines. [Controls and combat](games/valbrume/RAID.md) |
| [Étincelle](releases/Etincelle.st) | Fly through the ruins, collect ice crystals and dodge fireballs. [Controls](games/etincelle/README.md) |
| [NeoST Megademo](releases/Megademo.st) | [The original 10 minute 20 second production](demos/neostmegademo/README.md) |
| [Iron Dawn](releases/IronDawn.st) | [Alternate art edition](demos/neostmegademo-belier/LISEZMOI.md) |
| [NeoST Megademo II](releases/MegademoII.st) | [26 effects and Étincelle on one 720 KiB disk](demos/neostmegademo2/) |
| [Scrolling](releases/Scrolling.st) | [Four scrolling scenes](demos/neostmegademo2/SCROLLING.md) |

## Build from source

Use GNU Make, Ruby, mtools and Motorola-syntax VASM. Valbrume and its animation tools also require Node.js 20. Set VASM to an absolute executable path or install vasmm68k_mot on PATH. The full demo build also needs Python 3 with Pillow, host C and C++17 compilers, m68k-elf GCC and binutils, LZ4 (library and CLI), ImageMagick 7 and patch. See the [toolchain notes](demos/neostmegademo/README.md) for the VASM revision.

```sh
make -C sdk test
make etincelle
make valbrume
make check
```

Each production writes to its own ignored out directory. The default make target builds all seven disks and the SDK example. The check target compares the FAT file names and bytes with releases, ignoring volume IDs and timestamps. Valbrume uses the RC16 disk as its reference. Run make release to update the unversioned images deliberately.

Use `make valbrume-i` to build only The Goblin Raid and `make test-valbrume-i` to test it. The game disk is `games/valbrume/out/Continent.st`. The uncompressed first-episode build uses `AVENTURE.PRG`, `VAL.PAK` and `PORT.PAK` from the same directory.

## Run and measure

[NeoST](https://github.com/habib256/neost) is a separate project. To use its desktop launcher and headless tests, set NEOST_ROOT to the absolute checkout path (default ../neost). Supply build/neost, build/neost-headless and your local PAL roms/tos104uk.img and roms/tos162uk.img. ROMs and the assembler are excluded from this repository.

```sh
make run-vibe
make run-valbrume
make run-etincelle
make test
make test-long
make test-changed BASE=HEAD~1
make test-valbrume-disk
make bench
```

`make test-changed` includes untracked files and runs both the standalone game and demo tests for Étincelle changes. Use `make test-selection` to check the routing rules without an emulator.

`make test-valbrume-disk` compares both act banks with the generated files and boots a read-only copy of the rebuilt floppy on emulated 1 MB ST and STE machines. It checks the prologue, title, first village and return to the desktop. Both `make test-long` and `make update-valbrume` include this check. The full campaign still runs via GEMDOS.

The [migration notes](docs/MIGRATION.md) describe scope, validation and what remains game-specific. The [performance log](games/valbrume/raid/BANC.md) distinguishes emulator measurements from physical hardware.

## Credits and licensing

Original NeoST productions by Arnaud Verhille. Code is distributed under [GPL version 3](LICENSE). The Rubik and Nunito fonts retain their [SIL Open Font Licenses](demos/neostmegademo/polices/). The first demo adapts Bill Bertram's 2006 photograph [Atari 1040STf](https://commons.wikimedia.org/wiki/File:Atari_1040STf.jpg), [CC BY 2.5](https://creativecommons.org/licenses/by/2.5/), with a new screen, lighting and space background. See the [illustration credits](demos/neostmegademo/VERSION-10MIN.md) and [Spectrum 512 converter provenance](tools/spectrum512/ORIGINE.md).
