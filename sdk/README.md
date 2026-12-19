# NeoSTGames SDK

Copy this directory alone. Ruby and VASM are sufficient for the assembly example and the host tests. Run make test here. Use make c for the optional m68k-elf GCC example. The emulator integration tests are a separate target, make test-video.

Use -I/path/to/sdk with VASM. Include individual files in the text section, or select NG_SYSTEME, NG_SPRITE, NG_COPIE and NG_PACK with -D flags and include "include/asm/neost.i". Only selected routines are emitted. Keep the system entry first in a TOS program and jump over any other routines on the normal execution path.

| Component | Purpose |
| --- | --- |
| asm/common/systeme.i | TOS supervisor entry, register save and restore, YM mute, IKBD helpers |
| asm/common/silhouette.i | Masked planar sprites with horizontal clipping |
| asm/common/copie.i | 160-byte scanline copy with source stride |
| asm/common/pack.i | LZ decompression for embedded data and checked external banks |
| tools/toile.rb | Indexed drawing, four bitplanes, mask and sixteen shifts |
| tools/pack.rb | Host compressor, round-trip check and self-extracting TOS program |
| asm/st and asm/ste | [Software and hardware scrolling](examples/scroll/UTILISATION.md) |
| include/c and c | Optional C entry points for the scroll routines |

See the [assembly contracts](docs/CONTRATS.md). Assembly callers do not require a C runtime.
