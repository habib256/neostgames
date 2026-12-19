# NeoSTGames

An Atari ST and STE development kit, two games and four demo disks. The primary target is a 1 MiB colour PAL machine with a stock Motorola 68000. The [SDK](sdk/README.md) can be copied into a separate project. It needs no emulator source, game data or ROM to build.

[![Étincelle running on an emulated Atari ST](docs/etincelle.png)](games/etincelle/README.md)

## Play

Download a disk image and boot a **copy** in drive A. Keep the disk mounted during play. Use joystick port 1.

| 720 KiB disk | Start here |
| --- | --- |
| [Valbrume](releases/Valbrume.st) | Fire starts the campaign. Right + Fire goes to the harbour, Left + Fire to the Ash Mines. [Controls and combat](games/valbrume/RAID.md) |
| [Étincelle](releases/Etincelle.st) | Fly through the ruins, collect ice crystals and dodge fireballs. [Controls](games/etincelle/README.md) |
| [NeoST Megademo](releases/Megademo.st) | [The original 10 minute 20 second production](demos/neostmegademo/README.md) |
| [Iron Dawn](releases/IronDawn.st) | [Alternate art edition](demos/neostmegademo-belier/LISEZMOI.md) |
| [NeoST Megademo II](releases/MegademoII.st) | [Inside the Atari](demos/neostmegademo2/SPECTACLE.md) |
| [Scrolling](releases/Scrolling.st) | [Four scrolling scenes](demos/neostmegademo2/SCROLLING.md) |

## Build from source

Use GNU Make, Ruby, mtools and Motorola-syntax VASM. Set VASM to an absolute executable path or install vasmm68k_mot on PATH. The full demo build also needs Python 3 with Pillow, host C and C++17 compilers, m68k-elf GCC and binutils, LZ4 (library and CLI), ImageMagick 7 and patch. See the [toolchain notes](demos/neostmegademo/README.md) for the VASM revision.

```sh
make -C sdk test
make etincelle
make valbrume
make check
```

Each production writes to its own ignored out directory. The default make target builds all six disks and the SDK example. The check target compares the FAT file names and bytes with releases, ignoring volume IDs and timestamps. Run make release to update the images deliberately. The raw development program for Valbrume is games/valbrume/out/RAID.PRG and requires PORT.PAK and MINES.PAK next to it.

## Run and measure

[NeoST](https://github.com/habib256/neost) is a separate project. To use its desktop launcher and headless tests, set NEOST_ROOT to the absolute checkout path (default ../neost). Supply build/neost, build/neost-headless and your local PAL roms/tos104uk.img and roms/tos162uk.img. ROMs and the assembler are excluded from this repository.

```sh
make run-valbrume
make run-etincelle
make test
make test-long
make test-changed BASE=HEAD~1
make bench
```

The [migration notes](docs/MIGRATION.md) describe scope, validation and what remains game-specific. The [performance log](games/valbrume/raid/BANC.md) distinguishes emulator measurements from physical hardware.

## Credits and licensing

Original NeoST productions by Arnaud Verhille. Code is distributed under [GPL version 3](LICENSE). The Rubik and Nunito fonts retain their [SIL Open Font Licenses](demos/neostmegademo/polices/). The first demo adapts Bill Bertram's 2006 photograph [Atari 1040STf](https://commons.wikimedia.org/wiki/File:Atari_1040STf.jpg), [CC BY 2.5](https://creativecommons.org/licenses/by/2.5/), with a new screen, lighting and space background. See the [illustration credits](demos/neostmegademo/VERSION-10MIN.md) and [Spectrum 512 converter provenance](tools/spectrum512/ORIGINE.md).
