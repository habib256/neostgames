# NeoSTGames SDK 1.0.0

See [compatibility and migration](docs/VERSION.md) and [credits and licenses](CREDITS.md).
Binary archives include NGTool in `bin/`. Run `ruby tests/compat.rb bin/ngtool`
(or `bin/ngtool.exe` on Windows) to verify it without an emulator.
Use `make verify-host` for a clean source build and `make verify-sdk` for
the optional C bridge and emulator tests. Build scripts require a POSIX shell.

Copy this directory alone. The assembly example needs Ruby and VASM.
Run `make test` here with a host C99 compiler for the dense packer.
Use `make c` for the optional m68k-elf GCC example. The emulator integration
tests are a separate target, `make test-video`.

Use -I/path/to/sdk with VASM. Include individual files in the text section, or select NG_SYSTEME, NG_SPRITE, NG_COPIE, NG_PACK, NG_LIGNE, NG_NUAGE, NG_VAGUE, NG_RUBAN, NG_PANORAMA, NG_YM, NG_PAL, NG_IKBD and NG_INPUT with -D flags and include "include/asm/neost.i". Only selected routines are emitted. Keep the system entry first in a TOS program and jump over any other routines on the normal execution path.

| Component | Purpose |
| --- | --- |
| asm/common/systeme.i | TOS supervisor entry, register save and restore, YM mute, IKBD helpers and polled key input |
| asm/common/restore.i | Optional PAL teardown for STE scrolling, IKBD and driver callbacks |
| asm/common/pal.i | Colour PAL setup, screen alignment, palette and timer B raster event |
| asm/common/ikbd.i | Keyboard and joystick IRQ, initial state and optional fire latch. [Input example](examples/entrees/UTILISATION.md) |
| asm/common/input.i | Shared keyboard and joystick actions, including taps between game ticks |
| asm/common/save.i | Optional two-file saves for settings, progress and rankings, with CRC and game-specific checks |
| asm/common/silhouette.i | Masked planar sprites with horizontal clipping |
| asm/common/columns.i | [Column sprites](#column-sprites) with shared planar blocks and optional load-time expansion |
| asm/common/strips.i | [Contiguous sprite columns](#contiguous-sprite-columns), optional two-phase cache and background recovery |
| asm/common/pairs.i and runs.i | [In-place pixel pairs and run-length backgrounds](#planar-backgrounds) |
| asm/common/clip.i | Optional [four-edge clipping](#four-edge-sprite-clipping) for masked and sparse sprites |
| asm/common/bande.i and cylindre.i | Circular 320/512 px layers, phase preparation and wrapping copies |
| asm/common/ym.i | Inline YM2149 register stream with saved port direction bits |
| asm/common/ligne.i and nuage.i | Clipped lines and planar point clouds |
| asm/common/ruban.i and vague.i | Ribbon, independent letter motion and bitmap waves |
| tools/disque.sh | Build a bootable 720 KiB image with mtools |
| asm/common/copie.i | 160-byte scanline copy with source stride |
| asm/common/pack.i | LZ decompression for embedded data and checked external banks |
| asm/common/dense_safe.i | [Bounded Dense decoding](#external-dense-blocks) for external assets |
| tools/toile.rb | Indexed drawing, four bitplanes, mask and eight or sixteen shifts |
| tools/build_cache.rb | [Cache generated files](#caching-generated-files) by content, options and tool versions |
| tools/prg.rb | TOS program sections, relocations and VASM labels |
| tools/headless.rb | Optional [NeoST test client](#testing-a-program-in-neost), private disk copies and PAL captures |
| tools/pack.rb | Host compressor, round-trip check and self-extracting TOS program with [optional prediction](docs/PREDICTION.md) |
| tools/select.rb | [Select a codec and layout](#choosing-a-codec-for-an-external-asset) for one asset or a resident NGB1 bank |
| asm/st and asm/ste | [Software and hardware scrolling](examples/scroll/UTILISATION.md) |
| include/c and c | Optional C entry points for the scroll routines |

See the [assembly contracts](docs/CONTRATS.md). Assembly callers do not require a C runtime.

## Keyboard and joystick actions

Run `make inputs` and launch `examples/entrees/out/PAD.PRG` on a color ST
or STE. Tap a direction, Space, Enter or fire. The display samples every
eight frames and remembers taps. Escape returns to the desktop.

Select `NG_INPUT` with `NG_IKBD` for the experimental [action map](docs/CONTRATS.md#ng_input).
The [PAD source](examples/entrees/pad.s) shows how to initialize an even
`NG_INPUT_BYTES` buffer before installing the IRQ. Each binding is a pair
of bytes. For example, `dc.b $39,7,$1c,7` maps Space and Enter to the
same action as joystick fire. Holding one while pressing another produces
a single confirmation. Unmapped keys remain available as raw shortcuts.

Call `NgInputRead` once per tick with the buffer in A0. Use D1.B for
continuous movement and D2.B for one-shot actions. With `NG_REPLAY`,
record both bytes before calling `NgActions` with the previous D1.B in D3.B.
See the [viewer](examples/preview/preview.s) for recording and playback.
Run `make test-inputs` for hardware input and replay tests in the emulator.

## Save settings and progress

The experimental [NG_SAVE module](docs/CONTRATS.md#ng_save) alternates
between two GEMDOS files. If a write is interrupted, the previous valid
copy remains available. The module skips unchanged data. An unknown
game or version in either slot blocks writes for the session.

Define `NG_SAVE` and set `NG_SAVE_PAYLOAD` to an even byte count before
including `include/asm/neost.i`. Reserve an even `NG_SAVE_BYTES` buffer
and initialize the game data at offset `NG_SAVE_DATA`. Call
`NgSaveLoad` before taking over the hardware and `NgSaveCommit` after
returning to TOS. Keep both paths distinct and the same disk mounted.
The [minimal example](tests/save.s) stores one word. The
[Coastal Radio profile](examples/ui/profile.i) checks settings, scene
keys and the sort order of two leaderboards. Run `make test-save` to
exercise both examples on emulated ST and STE machines.

## Build a disk

Run from the SDK directory. The first file goes in AUTO. Additional files go in the root in argument order. The destination directory must already exist. A failed copy leaves the previous image intact.

```sh
sh tools/disque.sh out/Game.st GAME out/GAME.PRG out/LEVEL1.PAK
make test-disk
```

The optional disk test requires mtools. `make test` exercises the assembly profiles and the host graphics and compression tools independently of mtools.

### Pack a TOS program

For a new game, compare complete executables. Use the first command for
the smallest file, the second for a disk with 512-byte allocation units,
or the third to limit the search to the original and fast RaidPack.

```sh
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --best
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --best --sector=512
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --best --sector=512 --fast-raid
```

`--best` includes the automatic filters, optimal RaidPack and deep Dense
when the BSS allows them. It keeps the original if packing saves no space.
Sector ties favor faster loaders using a fixed preference order. Use the
[boot benchmark](#measuring-boot-time) to measure the actual result.
See [selection and timings](docs/PREDICTION.md#sélection-du-programme).

The default packer and its `--lazy` option use RaidPack. For a relocatable PRG with enough spare BSS, try the optional dense format. It runs a C99 encoder on the host (`HOSTCC`, default `cc`) and embeds a standalone 68000 decoder. Each 16 KiB block uses either raw bytes or length-limited canonical Huffman codes over LZ matches. The build verifies the output byte for byte and checks the in-place unpacking margin.

```sh
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --dense
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --dense-deep
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --dense --auto-filters
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --optimal
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --optimal --fast-raid
ruby tools/pack.rb "$VASM" out/GAME.PRG out/BOOT.PRG --optimal --fast-raid --auto-filters
```

`--dense-deep` tries longer match chains and additional passes on the host. It keeps the best result per 16 KiB block, including the regular Dense parse. Both modes use the same decoder and workspace on the ST.

Use one packing mode per program. The [memory contract](docs/CONTRATS.md) gives the alignment and workspace limits. `make test-video` runs the dense loader on emulated ST and STE and checks the relocated program, data and cleared BSS.

`--optimal` uses a C99 host tool to minimize the RaidPack stream size.
The existing decoder reads it. `--auto-filters` compares complete PRGs,
including the inverse filter and tables, and keeps the original on ties.
It tries several word strides and in-place planar conversion. Limit the
search to specific data with [prediction regions](docs/PREDICTION.md).
The search also separates high and low bytes in blocks of 2,048, 8,192
or 16,384 bytes when the program has enough temporary storage.
The search takes longer on the host. A smaller file can take longer to
unpack on the ST.

`--fast-raid` adds 106 bytes to the internal RaidPack decoder. It jumps
into a sequence of sixteen byte moves and handles four-byte matches directly.
The PRG loader spends another 50 bytes to move the stream and clear BSS
in 32-byte blocks. It retains the original memory allocation. For a separate
assembly program set `NG_PACK_FAST` with
`NG_PACK`. For embedded streams, see the [in-place buffer calculation](docs/PREDICTION.md#raidpack-optimal).

### Caching generated files

Give each independent set of files a unique name and its own output filenames.
Include the generator, its helpers, artwork and build recipe in the source globs.
Run the generator in the supplied directory, where an empty `out/` is ready.

```ruby
require_relative 'tools/build_cache'

NgBuildCache.generate('sprites', sources: %w[build.rb sprites.js art/*.png],
                      options: ENV.slice('COSTUME'), tools: [NgBuildCache.version('node')]) do |tmp|
  File.symlink(File.expand_path('art'), File.join(tmp,'art'))
  system('node', File.expand_path('sprites.js'), chdir: tmp, exception: true)
end
```

The generator writes regular files directly under `out/`. If it raises, the
previous set stays in place. After a successful run the cache replaces the
files and then writes `out/.sprites.json`. The next run checks SHA-256 hashes
of both inputs and outputs. A missing or changed output triggers a rebuild.
Use `out:` to select the destination directory and `FORCE=1` to rebuild all
requested sets. The result is `:built` or `:cached`. Only run independent
sets with disjoint outputs in parallel.

### Measuring boot time

Build the original relocatable PRG with `-Ftos -nosym -L out/game.lst`,
pack it and put the result in AUTO. Use the actual VBL handler label from
the listing. Add any unchanged banks to verify at that point.

```sh
ruby benchmarks/boot.rb out/game.st out/GAME.PRG out/game.lst Vbl
ruby benchmarks/boot.rb out/game.st out/GAME.PRG out/game.lst Vbl Bank=out/data.bin
```

The [benchmark](benchmarks/boot.rb) uses NeoST, the two local TOS images
and mtools. It boots a read-only copy of a disk with one AUTO program.
The CSV reports raw and installed PRG sizes, TEXT + DATA + BSS, and the
first frame with the game's relocated handler at vector $70. This measures
startup through handler installation, which can precede the first playable
frame. The time includes normal floppy reads. Set `FRAMES` to change the
5,000-frame timeout. Use the listing from the exact unpacked build.

### Testing a program in NeoST

`NgPrg.read(prg, listing)` checks the TOS header, relocation offsets and
VASM section sizes, including word padding. `labels` gives offsets from
the start of TEXT, `text_labels` restricts the result to code symbols and
`equ` contains absolute constants. Section sizes alone cannot identify
two builds of the same size. Keep each listing with its original PRG.
Use `NgPrg.new(bytes).image(base)` to relocate an image and clear its BSS.
The base must be even. The whole image, including BSS, must fit in the
68000's 24-bit address space. Both operations run without Pack68 or an
emulator.

Set `NEOST_ROOT` to run a test. The example uses a private, read-only
disk copy and waits for a VBL signature before reading a word. Replace
`Vbl` and `Ticks` with labels from the program under test.

```ruby
require_relative 'tools/prg'
require_relative 'tools/headless'

program = NgPrg.read('out/GAME.PRG', 'out/game.lst')
NgHeadless.with_disk('out/game.st') do |disk|
  cmd = NgHeadless.command('st', '--disk', disk, '--disk-ro')
  NgHeadless.open(cmd) do |st|
    base, frame = st.wait_vbl(program, 'Vbl', frames: 5000)
    puts frame, st.read(base + program.labels.fetch('Ticks'))
  end
end
```

`read(address, width = 2, signed: false)` and `write(address, value, width = 2)`
use 1, 2 or 4 bytes in 68000 byte order. `peek(address, length)` returns
a binary string. Reads larger than 4 KiB use consecutive requests without
advancing the emulated machine. Pass a single command to `command(line)`.
Empty lines and comments are rejected because NeoST skips them without
replying. `NgHeadless.screen(path)` returns 416 × 285 RGB pixels with
the borders intact. `NgHeadless.ym_frames(path)` reads the emulator's raw
50 Hz YM6 dump as arrays of 16 registers. Run `make test` to exercise the
client with a local test process, without a ROM.

Use `with_program` to run a PRG with its data files. Each file is copied
to the root of a private GEMDOS drive. Names must be unique ignoring case.
The block can run multiple sessions against the same copies before cleanup.

```ruby
NgHeadless.with_program('out/GAME.PRG', 'out/LEVEL.DAT') do |disk, drive|
  prg = File.join(drive, 'GAME.PRG')
  cmd = NgHeadless.program_command('st', disk, prg, '--frames', '300')
  system(*cmd, exception: true)
end
```

`program_command` mounts the directory containing the supplied program.
Both drives default to read-only. For save tests, pass `writable: true`
to allow changes on the private GEMDOS drive. The floppy stays read-only.
Use `NgHeadless.rom('st')` or `NgHeadless.rom('ste')` when a test needs
to read the same TOS header as the emulator.

Shell tests can pass NeoST arguments after a disk or a standalone program.
Each invocation uses a temporary disk copy or a blank disk and a private
read-only GEMDOS drive containing just the PRG. Creating a blank disk needs
`mformat`. Keep the capture paths outside the temporary drives.

```sh
ruby tools/headless.rb st prg out/GAME.PRG --frames 300 --shot-from 249 --shot-every 1 out/frame
ruby tools/headless.rb ste disk out/game.st --frames 4000
```

`NgHeadless.region(rgb, x, y, width, height)` extracts packed RGB bytes
from `screen` in 320 × 200 coordinates. Omit all four coordinates for the
full viewport. Use `line(rgb, y)` for a single row or `lines(path, [y1, y2])`
to read selected PAL rows directly from the file. Pass `ntsc: true` to
`screen` to also accept 416 × 276 captures.

`NgHeadless.each_instruction(cmd, err: log)` enables cycle counts and yields
the PC, cycle count, interrupt marker and original trace line. Include
`--trace -` in the command and add `--irq` for interrupt markers. The first
instruction after an interrupt carries `:vbl` or `:irq`. Other instructions
carry `nil`. Check the returned process status with `success?`.

### External Dense blocks

Use independent compressed streams for assets loaded separately.
Keep the original output sizes with the game. Select `NG_DENSE_SAFE` and
reserve an even, separate `NG_DENSE_BYTES` buffer (5,408 bytes).

```sh
ruby tools/dense.rb out/scene.bin out/scene.dns
out/bin/ngtool bank SCENE=out/scene.dns -o out/LEVELS.PAK
make bench-banks BANKS="out/scene.bin"
```

For a raw stream call `NgDenseSafe` with A0 at the stream, D0.L its exact
byte count, A1 the destination, A4 its expected end and A6 the workspace.
For NGB1 select `NG_BANK` too and use `NgDenseResource` with A0 and D0.L
describing the whole bank, D1.L the index and A3 the destination. Check
D0.L for zero before using the output. Keep any existing integrity checks.
See the [decoder contract](docs/CONTRATS.md#ng_dense_safe).

The benchmark checks every decoded byte on ST and STE. It reports sizes,
peak buffers, cycles, milliseconds, PAL frames and throughput. Use
`SIZES_ONLY=1` for a host-only comparison, `OPTIMAL=1` to include optimal
RaidPack streams, `FAST=1` for the accelerated RaidPack decoder and
`DETAIL=1` for per-block timings. Disk reads are outside the timed interval.

### Choosing a codec for an external asset

Run the selector on each independent block at build time. It writes the
selected stream to `out/SCENE.PAK` and the matching 68000 loader and
buffer sizes to `out/SCENE.i`. The output directory must exist.

```sh
ruby tools/select.rb --name Scene --columns 160 --sector 512 \
  --ram 65536 --max-ms 300 --report out/scene.json scene.bin out/SCENE
```

The example selects the smallest combination under two limits. It allows
64 KiB including the loader, source, output, scratch and stack, and 300 ms
for decoding and reversing the filter. Replace these values with the
game's actual budgets. The selector fails if no combination fits.

| Option | Selection |
| --- | --- |
| Default | Minimize the aligned file plus the assembled loader, in bytes |
| `--codecs optimal-fast,dense` | Limit the search to these encoders and decoders |
| `--dense-deep` | Spend more host time on Dense matches, keeping the best parse per block |
| `--filters plain,pairs-wide` | Limit the search to these layouts |
| `--columns 160` | Also try 8-byte columns within 160-byte rows, with or without pixel pairs |
| `--stride 640` | Set a delta stride in bytes. Repeat for more. Defaults to 2, 8 and 160 |
| `--sector 512` | Pad the output to a multiple of 512 bytes. Default is 1 |
| `--ram N` | Exclude candidates whose peak exceeds N bytes |
| `--measure` | Measure the complete loaders and verify the restored data on ST and STE |
| `--max-ms N` | Require the slower of the two measured times to fit |
| `--fastest` | Minimize measured decoding time |
| `--read-kib N` | Minimize measured time plus the cost of reading the file and loader once at N KiB/s |
| `--report FILE` | Write all candidates and the selection as JSON |
| `--reuse FILE` | Reuse timings from a previous report for identical decoder and stream bytes |

The RaidPack encoders are `raid`, `lazy` and `optimal`. Append `-direct` for
the smaller, faster unrolled reader or `-fast` to pin the original unrolled
reader. All three readers accept the same stream. The other codec is `dense`.
Layout names are `plain`, `pairs` (1 KiB table), `pairs-wide` (4 KiB table),
`split-2048`, `split-8192` and `delta-N` for each stride. The optional
`delta-N+bytes` layout groups the byte positions of N-byte records after
prediction. It needs complete records, at most 128 KiB of input and a
scratch buffer as large as the output. For a smaller buffer, try
`delta-N+split-2048` (1 KiB) or `delta-N+split-8192` (4 KiB). They split
high and low bytes in complete blocks after prediction. With `--columns 160`, the
additional names are `columns-160`, `pairs+columns-160` and
`pairs-wide+columns-160`. Layouts must fit the input dimensions.

Size and RAM selection need Ruby and VASM. The default search also needs
a host C99 compiler for Dense and optimal RaidPack. Searches limited to
the classic and lazy encoders skip that step. Time options run NeoST
using `NEOST_ROOT` and the same local TOS images as
`make test-video`. A full comparison can take several minutes. Use
`--reuse` only with reports from the same emulation setup. No target
timings are inferred from compression ratios. See the [loader contract](docs/CONTRATS.md#blocs-sélectionnés-à-la-construction).

### Selecting a whole NGB1 bank

```sh
ruby tools/select.rb --bank --name Map --sector 512 \
  --codecs optimal-fast,dense --filters plain,pairs-wide \
  --ram 120000 --max-ms 300 --report out/map.json \
  EAST=east.bin WEST=west.bin out/MAP
out/bin/ngtool inspect out/MAP.PAK
ruby benchmarks/bank_disk.rb Map out/MAP EAST=east.bin WEST=west.bin
```

Use 1 to 128 named assets. The output is a standard NGB1 directory with
word-aligned streams. The sector size rounds the disk cost of the whole
file. Its exact length stays in the NGB1 header. The matching include
stores one copy of each required decoder and inverse routine. It also
defines an index, byte counts and a loader for each entry.

The selector minimizes the cost of the complete set. The RAM cap covers
the resident bank, generated code, largest output buffer, largest scratch
buffer and stack. Reserve the game and its NGB1 access routines separately.
`--max-ms` applies to each entry, excluding directory lookup. Add
`--limit-ms EAST=100` to tighten the cap for a frequently used asset.
Repeat the option for other entries. Used alone, `--limit-ms` runs the
emulator only for the named entries. `--fastest` and `--read-kib` count
one decode per entry. The JSON `selected` object reports shared costs.
The `candidates` list prices each block on its own.
See the [assembly example](docs/CONTRATS.md#banques-ngb1-à-lecteurs-partagés).

The last command boots a temporary 720 KiB floppy read-only on both
emulated machines. It measures GEMDOS open, read, close and NGB1 validation
as one interval, then each full decode with interrupts enabled. The CSV
uses the TOS vertical blank counter. At 50 Hz each tick is 20 ms. The
test program is already running when timing starts. Set `FRAMES` to
increase the boot timeout (default 1,800). This test keeps all outputs
for byte comparisons and therefore needs extra RAM. The order of the
arguments sets the order of the loads.

[Pack68](tools/pack68/UTILISATION.md) is an optional toolkit for raw 68000 data and self-extracting TOS programs.

## NGTool 1.0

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
and 1.62 ROMs to compare the masked, sparse and column renderers.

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

Use `--trim` to remove transparent margins shared by all selected frames
after rotation and mirroring. The result remains an NGA1 bank. Position
sprites by their updated pivot. Width rounds up to 16 pixels and eight
shifts preserve horizontal parity. Regenerate bounds and translate
cell-relative boxes and anchors by the same crop offset. Leave this option
off for fixed-size cells or games that position by the old top-left corner.

Enable `NG_ANIM` for NgPose and `NG_TRACES` for background restoration.
See [registers, bank layout and double buffering](docs/CONTRATS.md#ngpose-ng_anim).

### Column sprites

For frequently drawn sprites with empty margins or repeated blocks, try
the experimental column renderer. Start with a masked bank.

```sh
out/bin/ngtool anim walk.png --frame 32x48 --pivot 16,45 --trim -o walk.nga
make bench-anim ANIM=walk.nga FRAME=0 COLUMNS=1 PHASES=1
ruby tools/columns.rb --packed --asm Walk walk.nga walk.bin > walk.i
```

The benchmark compares the same frame at all shifts. Its first report
counts data only. The CSV summary includes the selected renderer code,
raw and RaidPack bytes, resident memory, setup and draw cycles and the
percentage of one PAL tick used by a draw and any predicted shift.
The converter shares identical blocks across the entire bank and reports
the actual dictionary size. Split the bank if it exceeds 5,461 distinct
blocks. The direct form (omit `--packed`) needs no initialization or BSS.
It can occupy more disk space after compression. Measure the final PRG.

Include `walk.i` and select `NG_COLUMNS` plus `NG_COLUMNS_PACKED` for the
packed form. Add `NG_SPRITE_PAIRS` only for eight shifts. Place
`WalkBank incbin "walk.bin"` at an even DATA address and
`WalkDict ds.b WalkDictionaryBytes` at an even BSS address.

```asm
    ; Une fois au chargement, pour la forme compacte.
    lea WalkBank,a1
    lea WalkDict,a0
    bsr NgColumnsInit

    ; Pose zéro au pivot (128,96), sur une page de 320 × 200.
    lea Screen+160*(96-WalkPivotY),a0
    lea WalkBank,a1
    move.w #128-WalkPivotX,d0
    moveq #0,d1
    bsr NgColumns
```

The renderer clips horizontally. Keep every row on the page. Store the
generated binary with the game and use the matching assembler settings.
See the [register contract](docs/CONTRATS.md#ng_columns) and
[size and cycle measurements](docs/RESERVOIR.md#sprites-en-colonnes).

### Contiguous sprite columns

For frequently drawn poses, `NG_STRIPS` trades RAM for sequential reads
in the drawing loop. The generator keeps phase zero, checks every shift
and shares identical poses. Select `NG_SPRITE_PAIRS` for eight shifts.

```sh
make bench-anim ANIM=walk.nga COLUMNS=1 STRIPS=1 UNROLL=24 PHASES=1
ruby tools/strips.rb --asm Walk walk.nga walk.bin > walk.i
```

Use the same placement and draw arguments as NgColumns. Reserve
`WalkStripBytes` even-aligned bytes, call `NgStripsInit` with A0 there
and A1 at the writable bank, then call `NgStrips` for each draw.
`NG_STRIPS_UNROLL=24` expands the loop for columns up to 24 rows.
Larger columns still draw. Leave it undefined for minimum code size.

For frequently drawn small sprites, try
`make bench-anim ANIM=walk.nga STRIPS=1 COMPACT=1 FULL=1`.
Generate with `--compact` and define `NG_STRIPS_COMPACT` to build the
phase pointer table at startup. This saves 62 bytes per frame at 16
shifts or 30 bytes at 8 shifts, before compression. Once initialized,
keep the first `NG_STRIPS_HEADER` bytes of the bank and the entire
expanded buffer. Reuse the remaining source bytes for background saves
if you will never reinitialize from that copy.

If all sprites have a known maximum height of up to 32 rows, use
`NG_STRIPS_FULL` set to that height in place of `NG_STRIPS_UNROLL`.
This prepares loop entry offsets once. Oversized banks are disabled.

For a tight RAM budget, omit `--compact`, generate with `--cache` and assemble with
`NG_STRIPS_CACHE`. The two most recent shifts are retained. During spare
time call `NgStripsPredict` with A1 at the bank, D0.W the current X,
D1.W the next pose and D2.W the expected horizontal movement.
`make bench-anim ANIM=walk.nga STRIPS=1 CACHE=1` reports preparation
separately. A miss computes the requested shift synchronously.

Enable `NG_STRIPS_SAVE` to restore overlapping sprites without a third
screen. Each page needs a separate even buffer, two bytes plus the sum of
`WalkSaveBytes` for every draw on that page. Start A4 at the buffer and
write `move.w #-1,(a4)+` once. Pass A4 through the draws and save its final
value for that page. Restore it and call `NgStripsRestore` before drawing
the next frame there. See the [register and buffer contract](docs/CONTRATS.md#ng_strips).

### Planar backgrounds

For planar ST data, `Prediction.pairs(bytes)` in `tools/prediction.rb`
packs two palette indices per byte. Enable `NG_PAIRS`, initialize a
1 KiB table at A2 with `NgPairsInit` and call `NgPairs` with A0 and A1
at the same buffer, D7.W set to the number of 16-pixel groups minus one.
For long images `NG_PAIRS_WIDE` uses four tables (4 KiB total) to remove
six shifts per group. Use `NG_PAIRS_BYTES` to size the workspace.
For word data, `Prediction.split_words(bytes, block: 2048)` groups bytes by
significance. Select `NG_INTERLEAVE` to reverse it on the target.
For large areas of flat or alternating colour, try
`ruby tools/runs.rb sky.bin sky.rle` and `NG_RUNS`. Decode once with
`NgRuns` from A0 into a separate buffer at A1. Compare final file sizes
before choosing. See [format limits](docs/CONTRATS.md#ng_pairs-et-ng_runs).

### Four-edge sprite clipping

Define `NG_CLIP` with `NG_SPRITE` for NgSpriteClip or `NG_SPARSE` for
NgSparseClip. Both accept the existing banks. Keep `NG_SPRITE_PAIRS`
for eight shifts. After a successful NgPose, keep A1, D1 and D2 intact
and pass the signed top-left position in pixels. A0 points to the start
of the 320 × 200 page, even when the sprite starts above the screen.

```asm
    lea Screen,a0
    move.w #-6,d0
    move.w #-4,d3
    bsr NgSpriteClip
```

Only visible pixels are drawn. A fully hidden sprite leaves the page
untouched. Run `make test-clip` with the test-sparse setup to check both
formats against a pixel reference on emulated ST and STE. See the
[register contract](docs/CONTRATS.md#ng_clip) and
[cycle counts](docs/RESERVOIR.md#cadrage-des-sprites-sur-les-quatre-bords).

### Sprite masks and horizontal shifts

For Ruby generators, `Toile.export(io, rows, true)` writes a mask and
four bitplanes per group of 16 pixels. Negative indices preserve the
background. Index 0 is opaque. Partial groups at the end of a row
are padded on the right with transparent pixels. Use `false` to omit the
mask and fill the unused pixels with index 0. For compression or concatenation,
`Toile.planar(rows, mask)` returns the same bytes as a binary string.

```sh
out/bin/ngtool phases walk.nga --frame 0
make atlas ANIM=walk.nga PAL=walk.pal
make test-atlas
```

Open `out/Atlas.html` offline. The optional 32-byte ST or STE palette
defaults to the preview colours. For strips wider than 4096 pixels, select
a single frame with `FRAME=N` (zero-based). Set `ATLAS_OUT` to change the
output path. The page starts with **Mask** open and the bank's shift count.

Move **Shift** to inspect the sprite on a checkerboard, its mask (white
preserves the background) and the empty, mixed and opaque 16-pixel groups.
The box coordinates are local to the frame before shifting. **Mirror** and
pixel edits update all three views. Frame sizes cover all 8 or 16 shifts,
including the extra group on each row. Sparse sizes include the offset
table and presence maps. Each sparse frame must fit in 64 KiB.

**Frame** and **Strip** export indexed PNGs at the original resolution,
without overlays or mirroring. Edits preserve ink indices 0–15 even when
two inks have the same RGB value. Transparency has its own palette entry.
Use a browser with `CompressionStream` for edited strips and single frames.
`make test-atlas` checks the round trip with Node.js 20 and NGTool.

`ngtool phases` emits CSV for all frames unless `--frame N` is set. It
checks each selected shift against shift zero, including the mask, four
planes, transparent pixels and padding. The first mismatch reports the
frame, pixel shift, group in row-major order and word (0 for the mask,
1–4 for the planes). The byte column counts the stored phase, including
its offset word and presence map for sparse banks. It excludes the NGA1
header and frame index. Check the exit status before using the report.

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
Add `UNROLL=1` to `bench-traces` or `test-traces` to evaluate
`NG_TRACE_UNROLL`. The unrolled copy costs 86 extra bytes of code and
helps most with wide rectangles. Short runs can take longer.
See the [measurements](docs/TRACES.md).

The optional `make test-compiled` and `make bench-compiled ANIM=out/walk.nga FRAME=0`
targets compare prototype code generation with generic renderers for
masked 8- and 16-shift banks. Generate a bank with `ngtool anim --shifts 8`
when the sprite's left edge can snap to even pixels. The compiler reads
the shift count from the bank. Use `NG_SPRITE_PAIRS` with that bank for
edge clipping. See [benchmark constraints](docs/CONTRATS.md#poses-compilées).
Use `INSIDE=1` with `bench-compiled` to measure a standalone version that
skips the entire sprite if any edge of its cell falls outside the page.
Generate it with `ruby tools/pose_compiler.rb --inside walk.nga 0 Hero > hero.i`.
This version needs neither the masked data nor Silhouette in the game.
Add `PHASES=1` to `bench-anim` or `bench-compiled` to print the group
counts alongside measured cycles per shift on emulated ST and STE.
The three-renderer comparison uses the central positions. Its byte
column describes the input masked bank. See [sprite timings and sizes](docs/CONTRATS.md#poses-compilées).

Save a report to compare both machines across builds. The second command
also shows how much memory the standalone version saves for this pose.

```sh
make bench-compiled ANIM=out/walk.nga FRAME=0 POSE_REPORT=out/before.json
make bench-compiled ANIM=out/walk.nga FRAME=0 INSIDE=1 \
  POSE_BASELINE=out/before.json POSE_REPORT=out/after.json
```

The comparison requires the same bank contents and frame. Deltas are
current minus baseline for resident bytes, RaidPack bytes and mean and
peak cycles at the center. Each report also includes the peak share of
a 50 Hz PAL frame and separate edge timings when clipping is supported.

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
| I / K | Move up / down |
| Up / down | Step backward / forward and pause |
| R | Start or stop recording, or interrupt playback |
| P | Restore the starting pose and replay the recorded actions |
| Esc | Return to the desktop |

Recording uses a 4 KiB RAM buffer. It stops when the next run will not fit.
Starting a new recording replaces the previous one. Recordings stay in RAM.
Playback restores both starting coordinates. The viewer uses
[NG_INPUT](#keyboard-and-joystick-actions) and `NG_REPLAY`.

### Sequence editor and collision overlay

Both inputs are optional and can be used independently.

```sh
out/bin/ngtool sequence walk.txt --anim out/walk.nga --loop -o out/walk.ngs
make preview ANIM=out/walk.nga PAL=out/walk.pal SEQ=out/walk.ngs BOXES=boxes.txt
```

With SEQ, the player follows NGS1 timing and applies motion once per step
on entry. Both manual and sequence motion stop at −width…320 for X and
−height…200 for Y. A frame can leave the screen completely and return
on the next move. Collision outlines are clipped at the same edges.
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
out/bin/ngtool verify-bank out/LEVEL.NGB MAP=level.bin SKY=sky.bin
out/bin/ngtool inspect out/LEVEL.NGB
out/bin/ngtool budget --ram 1m --reserve 128k out/COMMON.NGB out/LEVEL.NGB
```

Supply one to 4096 nonempty files in stable index order. Unique names have
up to 15 uppercase ASCII letters, underscores and digits, with no leading
digit. Payloads are stored verbatim and aligned to even offsets. The bank
limit is 64 MiB. Keep common resources in a separate resident bank. Include
both outgoing and incoming banks in the budget when staging a scene change.

Use `verify-bank` with the original ordered assignments. It checks the
bank structure, padding, names and payload bytes without writing files.
Exit status 0 means an exact match, 2 indicates a name or payload mismatch,
and 1 covers malformed banks, invalid input lists and read errors.
Coastal Radio checks all 15 entries before assembly.

Select `NG_BANK` for the read-only GEMDOS loader and indexed lookup.
See the [assembly contracts](docs/CONTRATS.md). Run `make test-scenes` for
the bank, replay and interactive preview tests with the test-sparse setup.

### Probe failure reports

When the emulator fails or the probe misses a unique Succes marker,
open the directory named in the error with the following command.

```sh
ruby tools/diagnostic.rb out/failures/probe-ste-EXAMPLE
```

The probe saves failure.json, TEST.PRG and the VASM listing (sym).
Set NG_FAILURE_DIR to change the output directory. The reader checks
both CRC32 values to catch stale files. The report includes up to eight
text-relative PCs and 64 active calls or interrupts inferred from the
trace. Addresses become available after the first observed VBL handler.
The checkpoint is null until replay records a step with a seed and tick.
Run `make test-diagnostic` to exercise a deliberate failure in the emulator.

### Asset manifests

Keep the existing NGB1 files. Place a text manifest next to the banks.
Each row gives the bank stem, resource name, type and decimal scene mask.
Use directory order within each bank and group its rows together.
For example, with the banks above, save this as `out/scenes.txt`.

```text
COMMON PLAYER NGA1 3
COMMON COLORS PAL 3
LEVEL MAP RAW 2
LEVEL SKY RAW 2
```

```sh
out/bin/ngtool manifest out/scenes.txt --format asm -o out/ids.i
out/bin/ngtool manifest out/scenes.txt --format c -o out/ids.h
out/bin/ngtool budget --transition out/scenes.txt 1 2 --ram 1m \
    --screens 96000 --audio 1180 --stack 4k --scratch 8k
make test-assets
```

IDs start at zero in manifest order. Scene bits 1 and 2 share COMMON.
Budgeting counts it once while both scenes are live. Supply only memory
areas that are not already included in the PRG or bank sizes.
Enable NG_ASSET and include the generated IDs before `neost.i`. Emit
`NgAssetTables` once in a resident data section. The optional NG_ASSET_LOG
records scene masks by ID. Export one buffer per run, then use
`out/bin/ngtool audit out/scenes.txt run1.log run2.log` to check dependencies.
See the [assembly contract](docs/CONTRATS.md#ng_asset) and
[ST and STE transition test](tests/assets_scene.s).

### Linear cutscenes

With the manifest above, save this as `out/scene.txt`.

```text
backdrop 1 SKY
animate 2 PLAYER
move 3 PLAYER 80 -5
wait 3
wait 2
delay 50
```

```sh
out/bin/ngtool cutscene out/scene.txt --manifest out/scenes.txt --scene 2 -o out/scene.ngc
make test-cutscene
COAST_SCRIPT=1 TARGET=ste ruby examples/ui/build.rb
```

Include the generated IDs and enable NG_CUTSCENE. Call NgCutTick once per
logical step, then dispatch NgCutNext events until blocked or finished.
The application runs each effect and calls NgCutComplete with its operation ID.
See the [68000 contract](docs/CONTRATS.md#ng_cutscene) and [Coastal Radio](examples/ui/script.i).
For an existing image or video, run `ruby tools/ghostty.rb path/to/file.mp4`
directly in Ghostty 1.4 with FFmpeg installed. Silent playback targets 25 fps.
Press any key to exit.

### Interactive Coastal Radio

Run `make menu` and launch `out/menu/UI.PRG` on a color ST or STE.
Use the arrow keys or joystick to navigate and adjust settings. Press
Enter, Space or fire to confirm and Escape to go back. Pick a starting
scene or play all six. Space exits during playback. Finishing the last
scene shows the three highest scores and shortest times across sessions.
On exit the menu saves changed settings and rankings in `COAST1.SAV`
and `COAST2.SAV` in the current directory. Each copy takes 50 bytes.
An ST preserves the STE color preference. The demo also runs on a
read-only disk, where changes last for the current session.

The [page definitions](examples/ui/menu.rb) use the experimental
[NG_MENU interface](docs/CONTRATS.md#ng_menu). Each page retains its
selection. Run `make test-menu` for direct input, replay and video checks.

### Animation events, visible bounds and YM effects

```sh
out/bin/ngtool bounds out/walk.nga -o out/walk.ngd
out/bin/ngtool sequence walk.txt --anim out/walk.nga --loop -o out/walk.ngs
out/bin/ngtool fx step.txt -o out/step.ngf
make test-motion
```

Bounds are computed from the unshifted mask of each pose. Keep each NGD1
table with the animation that produced it. The preview automatically uses
tight bounds when NGTool 1.0 is built and both files fit its 512 KiB limit.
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

For fixed text baked into an indexed image, use
`NgUI::Font.draw_5x7(canvas.l, x, y, text, ink, scale: 2)`. Supply a single
colour index or one per scaled row. Each character occupies six columns
including the gap. To replace a glyph pass `glyphs: NgUI::Font::FIVE_BY_SEVEN.merge(...)`
with seven five-bit rows per character, bit 4 on the left.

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

## Replay profiling

Enable NG_RANDOM and initialize an even NG_RANDOM_BYTES buffer in A0
with the NGR1 seed in D1.L using NgRandomInit. Use NgRandomLogic for
game decisions and NgRandomVisual for optional effects.

```sh
PROFILE_REPORT=out/before.json make bench-profile
# Rebuild after a change.
make bench-profile
ruby tools/profile_diff.rb out/before.json out/profile.json
```

The benchmark runs the same inputs twice per machine, with particles
disabled and enabled. A deliberate slowdown at step 7 checks worst-case
attribution. The comparison prints signed changes (after minus before)
and rejects different logical checkpoints. See the [timing and memory
definitions](docs/CONTRATS.md#ng_profile) before comparing results.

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
`EtatMix` of NG_MIX_BYTES in ST RAM. Both mono NGP1 samples must match
NG_MIX_MODE (0 for 6,258 Hz by default, 1 for 12,517 Hz, 2 for 25,033 Hz,
3 for 50,066 Hz). At the highest rate, prime the mixer during loading.
Call `NgMixStart` with address and length pairs A0/D0.L and A2/D4.L.
Call `NgMixUpdate` once per PAL frame from the main loop, passing the
number of elapsed VBLs in D0.L. Keep both samples resident. Call
`NgDmaStop` when done. On ST, `NgMixStart` returns zero for a valid pair
so the application can play a YM effect instead.

Run `make test-mix` to generate `out/dma-mix.svg`. The chart tracks the
DMA and write cursors across three wraparound tests with a skipped update.
See the [mixer contract and measurements](docs/CONTRATS.md#ng_dma_mix).

### Sound priorities and latency

Enable NG_MIX_QUEUE with NG_DMA_MIX. Reserve an even-aligned
`EtatFile ds.b NG_MIX_QUEUE_BYTES`. After each mixer update, pass a sample
(A0/D0.L), priority (D4.W) and maximum wait in PAL frames (D5.W) to
`NgMixRequest`. A zero wait requests voice replacement. A positive wait
queues a background sound for a free voice. Keep the samples resident.
Voice replacement leaves already mixed audio intact, so prefer NG_YMFX
for immediate impacts. See the [priority rules](docs/CONTRATS.md#ng_mix_queue).

```sh
make test-impacts
make bench-pan
make bench-mix-rates
```

All three targets run as part of `make test-dma`. Stereo panning is a
benchmark only. The streaming mixer remains mono.
