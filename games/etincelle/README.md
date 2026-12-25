# Étincelle

Guide a young dragon across the copper sky. Pick up blue ice crystals, dodge fireballs and keep your three hearts. Every eight crystals the sky gets faster, up to three speed increases. A hit grants a brief reprieve.

- Joystick 1 or arrow keys move in eight directions.
- Fire or Space starts a flight and retries after a loss.
- Escape returns to the desktop.

## Build

Run `./build.sh` with Ruby, mtools, a host C99 compiler and `vasmm68k_mot` on PATH. Set `VASM` to an absolute path to override the assembler and `HOSTCC` to override `cc`. The script keeps `out/SPARK.PRG` for debugging and places `out/packed/SPARK.PRG` in AUTO on the bootable 720 KiB image `out/Etincelle.st`. Use a copy on a colour PAL ST or STE with 1 MiB.

## SDK

Ruby encodes the background and HUD as colour runs. It checks all sixteen horizontal alignments of each sprite and stores the first alignment with the visible extent of each column. The SDK's [column renderer](../../sdk/README.md#contiguous-sprite-columns) builds the remaining shifts once at startup. The game saves the background under moving columns, restores them in reverse order and updates the HUD independently on each page. It reuses the compressed background storage for the first screen. It programs the display address before vertical blank and waits until the page has changed before recycling the old one. The YM2149 plays pickup and damage cues.

Set `NEOST_ROOT` to an external NeoST checkout and run `./test.sh` after building. The smoke test uses local PAL TOS 1.04 and 1.62 ROMs. It checks the joystick start, diagonal movement and first point on both emulated machines. Use `SPARK_DISK=1 ./test.sh` for the longer test from a read-only floppy copy. It also checks the three lost hearts, game over, retry and return to the desktop.

## Performance

Run `ruby bench.rb` after building. The benchmark checks the executable against a fresh assembly and times 74 consecutive updates on each emulated 1 MiB machine. The interval starts at `Boucle` and ends at `FinDessin`, before page presentation and the VBL wait. The game still runs at 50 Hz.

| Metric | Masked | Packed columns | Contiguous columns | Compact lookup |
| --- | ---: | ---: | ---: | ---: |
| ST cycles per update, mean / max | 68,734 / 70,348 | 28,089 / 30,648 | 21,140 / 27,340 | 20,679 / 26,796 |
| STE cycles per update, mean / max | 68,727 / 70,256 | 28,085 / 30,176 | 21,339 / 26,596 | 20,874 / 26,160 |
| Unpacked PRG bytes | 99,158 | 48,920 | 15,943 | 15,579 |
| TEXT + DATA + BSS bytes | 163,544 | 129,604 | 111,392 | 109,168 |
| AUTO program bytes | 99,158 | 14,940 | 8,694 | 8,508 |
| PRG bytes with the same dense packer | 20,122 | 14,940 | 8,694 | 8,508 |

The two sprite banks use 2,620 bytes plus 34,154 bytes for expanded shifts and their pointers. Once the shifts are ready, the game keeps two 8-byte headers and reuses the source space for two 1,122-byte background buffers. The sky and HUD occupy 9,301 bytes before packing, down from 36,352. The floppy image remains 720 KiB. The [boot benchmark](../../sdk/benchmarks/boot.rb) detects the game's VBL handler at frame 285 on ST and 785 on STE.

From the repository root, `make bench-poses COLUMNS=1 STRIPS=1 COMPACT=1 FULL=1` profiles this game and Givre. It compares masked sprites, packed columns and contiguous columns across all 16 alignments. The first projectile takes 4,963, 3,229 and 2,592 cycles respectively. The cabin takes 11,877, 10,009 and 7,824. These timings cover drawing alone. The game unrolls up to 24 rows with background saves, keeps all shifts ready and stores vertical positions as screen byte offsets.

The contiguous and compact builds produced matching screen hashes for 1,100 consecutive frames on each machine, including a retry. Both ran from disk with identical joystick input relative to VBL handler installation. This required a one-frame adjustment on STE. All measurements use NeoST emulation.
