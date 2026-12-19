# Étincelle

Guide a young dragon across the copper sky. Pick up blue ice crystals, dodge fireballs and keep your three hearts. Every eight crystals the sky gets faster, up to three speed increases. A hit grants a brief reprieve.

- Joystick 1 or arrow keys move in eight directions.
- Fire or Space starts a flight and retries after a loss.
- Escape returns to the desktop.

## Build

Run `./build.sh` with Ruby, mtools and `vasmm68k_mot` on PATH. Set `VASM` to an absolute path to override the assembler. The script produces `out/SPARK.PRG` and the bootable 720 KiB image `out/Etincelle.st`. Use a copy on a colour PAL ST or STE with 1 MiB.

## SDK

The game uses the SDK's system entry and restoration routines and its masked sprite renderer. Ruby generates the background, HUD and sixteen horizontal alignments of each sprite. The 68000 restores four rectangles on the back buffer, then presents the completed frame at vertical blank. The YM2149 plays pickup and damage cues.

Set `NEOST_ROOT` to an external NeoST checkout and run `./test.sh` after building. The smoke test uses local PAL TOS 1.04 and 1.62 ROMs. It checks the joystick start, diagonal movement and first point on both emulated machines.
