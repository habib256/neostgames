# Vibe — A Signal from the Stars

A new 68000 production for a colour PAL ST or STE, 1 MiB. Boot a copy of VibeDemo.st or run VIBE.PRG in low resolution. Press Space to return to the desktop.

A wireframe cube opens into 320 particles. A spiral, knot and flower fold back into the cube over 768 video fields. The original YM2149 score *Orbite de cuivre* runs at 50 Hz and repeats after two visual cycles. The renderer selects one of 384 poses from the video clock and may skip poses under load.

Run `make vibe`, `make run-vibe` or `make test-vibe` at the repository root. Building needs Python 3, VASM and mtools. No imported artwork, font, playback engine or historical demo binary is required. The demo uses three independent SDK includes and its own TOS entry and music.

The host projects the 3D geometry into screen coordinates. A pose uses 640 bytes for the particles. Only the first 56 poses carry line segments. Three 32,000-byte pages protect the displayed frame while the next video address takes effect. The 48-line text area is redrawn on each PAL vertical blank. The message moves left by two pixels per field while the wave travels right by two. Each letter rises and falls through 20 pixels in 64 fields (1.28 seconds). The 2,048-pixel message loops after 20.48 seconds. The disk holds a 15,560-byte alphabet and seven more alignments use 108,920 bytes at runtime. No Blitter or STE fine scrolling is required.
