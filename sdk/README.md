# NeoSTGames SDK

Copy this directory alone. Ruby and VASM are sufficient for the assembly example and the host tests. Run make test here. Use make c for the optional m68k-elf GCC example. The emulator integration tests are a separate target, make test-video.

Use -I/path/to/sdk with VASM. Include individual files in the text section, or select NG_SYSTEME, NG_SPRITE, NG_COPIE, NG_PACK, NG_LIGNE, NG_NUAGE, NG_VAGUE, NG_RUBAN, NG_PANORAMA, NG_YM, NG_PAL and NG_IKBD with -D flags and include "include/asm/neost.i". Only selected routines are emitted. Keep the system entry first in a TOS program and jump over any other routines on the normal execution path.

| Component | Purpose |
| --- | --- |
| asm/common/systeme.i | TOS supervisor entry, register save and restore, YM mute, IKBD helpers |
| asm/common/restore.i | Optional PAL teardown for STE scrolling, IKBD and driver callbacks |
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

## NGTool 0.4

Build the optional native converter with a C99 compiler and CMake 3.15 or later.
Run these commands from the SDK directory.

```sh
make test-ngtool
out/bin/ngtool inspect hero.png
out/bin/ngtool image background.png -o background.bin
out/bin/ngtool palette hero.png --target ste -o hero.pal
out/bin/ngtool sprite hero.png --shifts 16 -o hero.bin
out/bin/ngtool sprite hero.png --format sparse -o hero.spr
```

Use indexed PNG files up to 4096 × 4096 with opaque indices 0–15.
Use binary transparency (PNG tRNS). Index 0 is opaque unless explicitly
marked transparent. Image export maps transparent pixels to zero. Palette
export writes the first 16 entries as big-endian words, padding with zero.
The default target is ST. Image and sprite widths must be multiples of 16.
Sprite input is one frame up to 320 × 200 with 16 shifts by default.
Use `--shifts 8` with `NG_SPRITE_PAIRS`. The default masked format works
with Silhouette. Sparse output requires `NG_SPARSE` and NgSparse.
See the [assembly contract](docs/CONTRATS.md) for bank limits.
Inspect also reports TOS program header sizes.

Run `make test-sparse` with VASM, NEOST_ROOT, mtools and local TOS 1.04
and 1.62 ROMs to compare the two renderers. The existing build is unchanged.

Includes [LodePNG](https://github.com/lvandeve/lodepng/tree/95678a980e3f3d5633fa4a58a8d3e7b3854d64ee)
by Lode Vandevenne. Original license notices are in tools/ngtool/vendor.
The upstream .cpp file is compiled as C with the encoder disabled.

### Animation banks

```sh
out/bin/ngtool anim walk.png --frame 32x48 --pivot 16,45 --format sparse -o walk.nga
out/bin/ngtool anim walk.png --frame 32x48 --first 0 --count 1 --mirror --rotate 0 --steps 8 -o spin.nga
out/bin/ngtool inspect walk.nga
```

Frames are read left to right, then top to bottom. The grid must divide
the image exactly. Frame numbers start at zero. The default range runs
from the first cell to the end of the sheet. Use the same format and shift
options as for sprites. The default pivot is (width/2, height/2), rounded
down. Horizontal mirroring moves the pivot with the image. Positive angles
rotate clockwise in degrees. Each selected cell produces `--steps` equally
spaced orientations over a full turn starting at `--rotate` (defaults 1
and 0). Rotation uses nearest pixels and clips to the original cell.
Leave a transparent margin if needed. Banks are limited to 64 MiB.

Enable `NG_ANIM` for NgPose and `NG_TRACES` for background restoration.
See [registers, bank layout and double buffering](docs/CONTRATS.md#ngpose-ng_anim).

### Memory and rendering budgets

```sh
out/bin/ngtool budget --ram 1m --reserve 128k --prg game.prg walk.nga terrain.bin
make bench-anim ANIM=walk.nga FRAME=0
make test-traces
make bench-traces
```

List only assets resident together and external to the PRG. RAM includes
the 256-byte basepage, TEXT, DATA, BSS and each external file at its raw
size. Use `--reserve` for TOS, buffers, stack, alignment and peak workspace
outside these allocations. Amounts are bytes, k (KiB) or m (MiB). Exceeding
the limit exits with status 2. Disk bytes exclude filesystem overhead.
The raidpack column predicts each file compressed independently by the
default greedy SDK codec, excluding wrappers. No output file is written.

The optional benchmark requires the same setup as test-sparse. It measures
the selected frame (default 0) on ST and STE for every horizontal shift.
The timings include the renderer call and exclude pose lookup, restoration
and scene logic. The test-traces target checks page isolation, clipping,
merging, overflow recovery and pose selection.

The bench-traces target compares a bounding rectangle, individual rows and
runs of matching rows on dense and sparse sprites. It reports registration
and restoration cycles separately. It also runs `make bench-blitter` to
compare CPU, blocking and overlapping copies with YM and joystick input.
See the [measurements](docs/TRACES.md).

### Preview and replay on Atari

```sh
make ngtool
out/bin/ngtool anim walk.png --frame 32x48 --format sparse -o out/walk.nga
out/bin/ngtool palette walk.png -o out/walk.pal
make preview ANIM=out/walk.nga PAL=out/walk.pal
```

Run `out/PREVIEW.PRG` on a PAL color ST or STE. The program embeds the
validated animation and palette. Animation, sequence, collision data and
optional bounds share a 512 KiB limit. Three 32,000-byte pages keep the
displayed page intact until the video hardware takes the new address. Omit PAL to use the built-in
palette. Position and frame changes use the same controls on both machines.

| Key or joystick | Action |
| --- | --- |
| F1 | Request hardware, then alternate with CPU. One bar at bottom left means CPU, two mean Blitter |
| Space or fire | Pause or resume |
| Left / right | Move horizontally |
| Up / down | Step backward / forward and pause |
| R | Start or stop recording, or interrupt playback |
| P | Restore the starting pose and replay the recorded actions |
| Esc | Return to the desktop |

Recording uses a 4 KiB RAM buffer. It stops when the next run will not fit.
Starting a new recording replaces the previous one. Recordings stay in RAM.
Select `NG_REPLAY` in your own program for the same action and replay routines.

### Sequence editor and collision overlay

Both inputs are optional and can be used independently.

```sh
out/bin/ngtool sequence walk.txt --anim out/walk.nga --loop -o out/walk.ngs
make preview ANIM=out/walk.nga PAL=out/walk.pal SEQ=out/walk.ngs BOXES=boxes.txt
```

With SEQ, the player follows NGS1 timing and applies motion once per step
on entry. X is limited to −112…318 and Y keeps the frame on screen.
Events are displayed as IDs. Pause to read the hexadecimal panel.
R is the zero-based row, P the pose, T the ticks, E the event, X and Y
the signed deltas (FFFF means −1), and L the loop flag.

| Key | Action |
| --- | --- |
| Up / down | Select the previous / next row and pause |
| Home | Select the first row and pause |
| Tab | Cycle the underlined field through P, T, E, X and Y |
| Keypad + / − | Increment or decrement the field |
| L | Toggle looping |
| S | Exit and save the sequence as EDIT.NGS in the current directory |
| Esc | Exit without saving |
| H | Hide or show collision outlines when BOXES is supplied |

Stepping and editing leave the sprite in place until playback resumes
at the selected row. A non-looping sequence pauses on its last pose.
Resume to play again. Stop recording or replay before editing or saving.
Changes invalidate the recording. The editor keeps the row count fixed.
Add or remove rows in the source text and rebuild with NGTool.
Save requires a writable drive and refuses to replace an existing EDIT.NGS.
Pass the saved file as SEQ to reopen it. The original text stays unchanged.

Each line of boxes.txt specifies a zero-based **pose** and a rectangle
in pixels from the top left of its frame. For example, for a 32 × 48 frame

```text
# pose x y width height
0  6  4  20  40
0 24 12   8   6
```

Use up to eight positive-sized rectangles per pose, entirely inside the
frame. Poses without entries have no zones. Outlines invert all four
planes, so overlapping edges cancel. The overlay is independent of the
visible bounds and can extend over transparent pixels. It does not change
the animation, sequence or collision rules.

### Scene banks

```sh
out/bin/ngtool bank PLAYER=out/walk.nga COLORS=out/walk.pal -o out/COMMON.NGB
out/bin/ngtool bank MAP=level.bin SKY=sky.bin -o out/LEVEL.NGB
out/bin/ngtool inspect out/LEVEL.NGB
out/bin/ngtool budget --ram 1m --reserve 128k out/COMMON.NGB out/LEVEL.NGB
```

Supply one to 4096 nonempty files in stable index order. Unique names have
up to 15 uppercase ASCII letters, underscores and digits, with no leading
digit. Payloads are stored verbatim and aligned to even offsets. The bank
limit is 64 MiB. Keep common resources in a separate resident bank. Include
both outgoing and incoming banks in the budget when staging a scene change.

Select `NG_BANK` for the read-only GEMDOS loader and indexed lookup.
See the [assembly contracts](docs/CONTRATS.md). Run `make test-scenes` for
the bank, replay and interactive preview tests with the test-sparse setup.

### Animation events, visible bounds and YM effects

```sh
out/bin/ngtool bounds out/walk.nga -o out/walk.ngd
out/bin/ngtool sequence walk.txt --anim out/walk.nga --loop -o out/walk.ngs
out/bin/ngtool fx step.txt -o out/step.ngf
make test-motion
```

Bounds are computed from the unshifted mask of each pose. Keep each NGD1
table with the animation that produced it. The preview automatically uses
tight bounds when NGTool 0.4 is built and both files fit its 512 KiB limit.
Empty poses need no background restoration. Bounds do not define hitboxes.

For an animation with at least three poses, a sample walk.txt is

```text
# pose  ticks  event  dx  dy
0       3      1      2   0
1       2      0      2   0
2       3      2      2   0
1       2      0      2   0
```

Each row selects a zero-based pose for 1–65535 logical ticks. Events
(0–65535, zero for none) and signed 16-bit pixel deltas fire once on entry.
Repeat indices for holds or reverse playback. Without --loop the player
returns -1 after the last tick. The game decides what each event means.

A sample step.txt is

```text
# ticks  tone-period  noise-period  volume
2        280          8             12
3        350          0             6
1        0            0             0
```

Use periods 1–4095 for tone and 1–31 for noise, or zero to disable either.
Volume ranges from 0 to 15. Mix into a fresh writable copy of the current
music registers before sending them to the YM2149. Effects borrow channel C.
The music keeps its noise period when A or B uses it. Both text formats
accept decimal fields separated by whitespace and # comments.

The optional modules are NG_BOUNDS, NG_SEQUENCE and NG_YMFX. NG_BANK now
validates embedded NGA1 data on load. See the [register contracts](docs/CONTRATS.md)
and [roadmap](TODO.md). Without SEQ the preview plays the NGA1 poses in order.

### YM6 regression and timing

Run `make bench-ym` with the test-sparse setup. The benchmark checks
animation events and replay impulses against independent YM6 expectations
on ST and STE. It reports PAL frame costs, RaidPack sizes, a host-side
queue simulation and a separate hardware envelope probe.

To replace either generated score, supply raw 11-byte R0–R10 frames
with port direction bits clear. The benchmark scans the whole score
for channel availability and plays the first 48 frames twice.

```sh
make bench-ym ANIM_MUSIC=walk.raw REPLAY_MUSIC=action.raw
```

See the [measurements and limitations](docs/YM.md).

## Interface and transitions (SDK 0.6)

Build the Coastal Radio example with Ruby and VASM from this directory.
Run `out/UI.PRG` on a 1 MiB PAL color machine. Space returns to the
desktop early. The program also exits after six transitions.

```sh
make ui
make ui TARGET=ste
make test-ui
```

The default build uses ST colors. Select STE explicitly for 12-bit fades.
The optional test uses the same emulator setup as test-sparse. It builds
and exercises both variants. Plain `make test` covers the host generators.

Select NG_FONT, NG_FADE and NG_WIPE independently in include/asm/neost.i.
The Ruby helpers generate binary assets for incbin. Only 68000 code runs
on the Atari. See [registers and timings](docs/CONTRATS.md#ng_font)
and the [example](examples/ui/ui.s).

```ruby
require_relative 'tools/font'
require_relative 'tools/ui'

font = NgUI::Font.new
File.binwrite('radio.fnt', font.data)
lines = font.layout("COASTAL RADIO\nSIGNAL FOUND!", x: 20, y: 80, width: 280, center: true)
File.binwrite('radio.txtbin', lines)
File.binwrite('intro.bin', NgUI.fade(:black, File.binread('day.pal'), steps: 24))
File.binwrite('wipe.bin', NgUI.wipe(:dissolve, seed: 42))
```

The bundled font has digits, uppercase Latin letters, spaces and basic
punctuation. Use `NgUI::Font.new(fixed: 6)` for a fixed advance. For custom
glyphs, pass a hash keyed by character with one to eight row bytes per
glyph, bit 7 on the left. Include digits 0–9. The layout uses the same
font's advances, wraps words, splits long words, collapses horizontal
whitespace and respects explicit newlines. Keep the matching font and
layout together. Use `lines.bytesize / 4` as the character count.

Fade endpoints accept 32-byte palettes, `:black` or `:white`. Use
`target: :ste` for STE encoding. `NgUI::WIPES` lists 39 patterns.
Coastal Radio uses the six in `NgUI::CLASSIC_WIPES`. Export only the
patterns your production uses. `NgUI.wipe_compact(:spiral)` stores
250 bytes per pattern. Call [NgWipeExpand](docs/CONTRATS.md#ng_wipe)
before playback to build the 1,000-byte table in RAM.

## Hardware state and replay diagnostics

Enable NG_SYSTEME, NG_PAL and NG_RESTORE. Reserve separate, even-aligned
`EtatSysteme` and `EtatExtensions` buffers using NG_SYSTEM_BYTES and
NG_RESTORE_BYTES. With NG_IKBD, use `NgRestoreIkbd Reception` once after
installing the VBL handler. See the [input example](examples/entrees/pad.s)
and [assembly contract](docs/CONTRATS.md#ng_restore).

```sh
make test-restore
REPLAY_REPORT=out/replay.json make test-scenes
```

The first command is also part of `make test-video`. It checks normal exit,
Escape during a palette effect, a missing bank and monochrome refusal
with the same emulator setup as test-inputs. DMA and Blitter callbacks
use test doubles in this test. The Blitter benchmark also checks the
actual driver on exit with a pending transfer.

Enable NG_BLITTER alongside NG_RESTORE and reserve an even-aligned
`EtatBlitter` of NG_BLITTER_BYTES. Use `NgBlitTraces` for a blocking copy.
To overlap the last rectangle with independent CPU work, call `NgBlitBegin`,
prepare the next pose, then call `NgBlitWait` before drawing or flipping.
The preview uses this path. See the [driver contract](docs/CONTRATS.md#ng_blitter).

The optional JSON report from test-scenes records five matching logical
steps on ST and STE. Each sample stores the replay seed, zero-based tick,
VBL index relative to the first traced VBL, trace start frame, cycle
timestamp, elapsed tick cycles and the run-wide maximum timer IRQ delay.
The state contains held, pressed and released action bits followed by
the test's movement and fire accumulator. Timing can differ by machine.

## Mono samples on STE

```sh
make ngtool
out/bin/ngtool sample effect.wav --rate 12517 -o out/effect.ngp
out/bin/ngtool inspect out/effect.ngp
make test-dma
```

Use a mono or stereo PCM WAV with 8 or 16 bits per channel. Select 6258,
12517, 25033 or 50066 Hz. NGTool produces a signed 8-bit mono sample
with an even payload of up to 512 KiB. Conversion uses linear interpolation.

Enable NG_DMA with NG_SYSTEME, NG_PAL and NG_RESTORE. Reserve an even-aligned
`EtatDma` of NG_DMA_BYTES. Pass the NGP1 address in A0 and the complete
file size in D0.L to `NgDmaPlay`. A return of 1 starts playback, 0 calls
for an application fallback and −1 reports invalid data. Keep the sample
resident until playback ends or you call `NgDmaStop`. See the
[driver contract](docs/CONTRATS.md#ng_dma) and [YM fallback example](tests/dma.s).

The test-dma target uses the test-sparse emulator setup. It checks WAV
output and YM6 logs on both machines. It includes the host timing
simulation and the two-voice playback test.

### Two-voice DMA playback

Select NG_DMA_MIX in addition to NG_DMA and reserve an even-aligned
`EtatMix` of NG_MIX_BYTES in ST RAM. Use two 6,258 Hz mono NGP1 samples.
Call `NgMixStart` with address and length pairs A0/D0.L and A2/D4.L.
Call `NgMixUpdate` once per PAL frame from the main loop, passing the
number of elapsed VBLs in D0.L. Keep both samples resident. Call
`NgDmaStop` when done. On ST, `NgMixStart` returns zero for a valid pair
so the application can play a YM effect instead.

Run `make test-mix` to generate `out/dma-mix.svg`. The chart tracks the
DMA and write cursors across three wraparound tests with a skipped update.
See the [mixer contract and measurements](docs/CONTRATS.md#ng_dma_mix).
