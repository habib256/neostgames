# NeoST Megademo II

![Megademo II main menu on a PAL ST](../../docs/megademo2.png)

This production is still in development. Build it with `make megademo2`, then boot a copy of `out/NeoST Megademo II.st` on a colour PAL ST or STE with 1 MiB. All 23 demo entries and the game fit on one 720 KiB disk. Every item opens directly from the same five-page list.

| Keys | Action |
| --- | --- |
| Up / Down | Move through the list, wrapping at both ends |
| Left / Right | Turn the page |
| Return / Space | Launch the highlighted item |
| 1–5 | Launch by row position on the current page (1 = top row) |
| A | Play all 23 entries in sequence and return to the menu |
| M | Toggle menu music |
| S on page 5 | Cycle through four starting speeds for Étincelle |
| Escape in the menu | Return to the desktop |

The menu numbers run across all five pages. Play All is 1, the effects are 2–24 and Étincelle is 25. For example, press 5 on page 2 to launch Unlimited Bobs (10).

The menu, Inside the Atari, Vibe, Valbrume, Forges and Givre feature new YM2149 arrangements. Néon keeps its original score. The standalone Scrolling disk also includes the new Valbrume, Forges and Givre tracks.

The 18 chapters of Inside the Atari now run for 8 minutes 4.8 seconds at 50 Hz, excluding loading. Memory City (4) scrolls three layers beneath the skyline. The 68000 (5) opens up between two close-ups of its pins. Player Piano (13) shows all three voices approaching the keyboard. In Shadow Theatre (14), the robot stops and its shadow carries on alone. The Great Wave (18) rolls the credits through the open borders.

Four Planes (7) separates and recombines the bitplanes of the workshop. Shifter (8) moves two plasma fronts across the screen. Rotozoom (9) changes speed and direction around a copper pad. Unlimited Bobs (10) advances through four phases across two buffers, adding a new ball every frame until the closing wipe. Four Planes and Unlimited Bobs use the Blitter when TOS reports it present, enabled and available. The 68000 path remains available on every machine.

Breaking Borders (17, page 4, key 2) twists two metallic spirals across the top and bottom borders. The logo flips in perspective, then ripples horizontally and vertically with pixel precision. The links on the two spirals travel in opposite directions, exactly two pixels per PAL frame. Timer B animates the chrome and three bands across the side margins at 50 Hz. The top border shows the three YM2149 volume registers on 15-segment meters. A seven-pixel-high message scrolls through the lower border.

An individual [Inside the Atari](SPECTACLE.md) chapter loops until Space. N skips to the next chapter. [Vibe](../vibedemo/README.md) is a single entry (20, page 4). It cycles through the cube, spiral, knot and flower with the original transitions. Space returns from Vibe and individual [scrolling scenes](SCROLLING.md). During the automatic scrolling tour, Space advances and Escape cancels. In [Étincelle](../../games/etincelle/README.md), press Fire or Space to start and Escape to leave. The menu remembers the selected row.

![Disk loading and unpacking on a PAL ST](../../docs/megademo2-loading.png)

Install [Pack68](../../sdk/tools/pack68/UTILISATION.md) once with `PACK68_HOME="$HOME/.cache/pack68" sh sdk/tools/pack68/setup.sh` from the repository root with VASM on PATH. The collection uses LZ4 Fastest for six programs and ZX0 for Vibe. See [decoder credits and licenses](PACK68.TXT).

Run `make megademo2` at the repository root. The build also keeps `Inside.st` for the [show timeline](docs/PLAN.md) and [motherboard](docs/CARTE.md) tests. `out/Scrolling.st` is an optional standalone edition with the original thumbnail menu.

Run `NEOST_ROOT=/path/to/neost sh verify-menu.sh` here after building. Run `NEOST_ROOT=/path/to/neost ruby controle-bordures.rb` to check 1,470 consecutive frames of Breaking Borders on each model. The test boots a copy of the collection and uses about 700 MiB of temporary storage. See the [compression study](docs/COMPRESSION.md) for disk timings and byte comparisons with `mesure.rb`.

[Scrolling menu](scrolling/) and individual scenes in playback order

| Scene | Sources | Guide |
| --- | --- | --- |
| Néon | [neon](neon/) | [City](docs/NEON.md) |
| Valbrume | [valbrume](valbrume/) | [Panorama](docs/VALBRUME.md) |
| Forges | [forges](forges/) | [Forge](docs/FORGES.md) |
| Givre | [givre](givre/) | [Mountains](docs/GIVRE.md) |

Run the commands in the individual guides from this directory. The [playable Valbrume campaign](../../games/valbrume/) lives under games.
