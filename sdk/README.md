# NeoSTGames SDK

Copy this directory alone. Ruby and VASM are sufficient for the assembly example and the host tests. Run make test here. Use make c for the optional m68k-elf GCC example. The emulator integration tests are a separate target, make test-video.

Use -I/path/to/sdk with VASM. Include individual files in the text section, or select NG_SYSTEME, NG_SPRITE, NG_COPIE, NG_PACK, NG_LIGNE, NG_NUAGE, NG_VAGUE, NG_RUBAN, NG_PANORAMA, NG_YM, NG_PAL and NG_IKBD with -D flags and include "include/asm/neost.i". Only selected routines are emitted. Keep the system entry first in a TOS program and jump over any other routines on the normal execution path.

| Component | Purpose |
| --- | --- |
| asm/common/systeme.i | TOS supervisor entry, register save and restore, YM mute, IKBD helpers |
| asm/common/pal.i | Colour PAL setup, screen alignment, palette and timer B raster event |
| asm/common/ikbd.i | Keyboard and joystick IRQ, initial state and optional fire latch. [Input example](examples/entrees/UTILISATION.md) |
| asm/common/silhouette.i | Masked planar sprites with horizontal clipping |
| asm/common/bande.i and cylindre.i | Circular 320/512 px layers, phase preparation and wrapping copies |
| asm/common/ym.i | Inline YM2149 register stream with saved port direction bits |
| asm/common/ligne.i and nuage.i | Clipped lines and planar point clouds |
| asm/common/ruban.i and vague.i | Ribbon, independent letter motion and bitmap waves |
| tools/disque.sh | Build a bootable 720 KiB image with mtools |
| asm/common/copie.i | 160-byte scanline copy with source stride |
| asm/common/pack.i | LZ decompression for embedded data and checked external banks |
| tools/toile.rb | Indexed drawing, four bitplanes, mask and eight or sixteen shifts |
| tools/pack.rb | Host compressor, round-trip check and self-extracting TOS program with [optional prediction](docs/PREDICTION.md) |
| asm/st and asm/ste | [Software and hardware scrolling](examples/scroll/UTILISATION.md) |
| include/c and c | Optional C entry points for the scroll routines |

See the [assembly contracts](docs/CONTRATS.md). Assembly callers do not require a C runtime.

## Build a disk

Run from the SDK directory. The first file goes in AUTO. Additional files go in the root in argument order. The destination directory must already exist. A failed copy leaves the previous image intact.

```sh
sh tools/disque.sh out/Game.st GAME out/GAME.PRG out/LEVEL1.PAK
make test-disk
```

The optional disk test requires mtools. `make test` exercises the assembly profiles and the host graphics and compression tools independently of mtools.

[Pack68](tools/pack68/UTILISATION.md) is an optional toolkit for raw 68000 data and self-extracting TOS programs.
