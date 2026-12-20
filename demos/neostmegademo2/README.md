# NeoST Megademo II

![Megademo II main menu on a PAL ST](../../docs/megademo2.png)

Boot a copy of [MegademoII.st](../../releases/MegademoII.st) on a colour PAL ST or STE with 1 MiB. All 26 effects and the game fit on one 720 KiB disk. Every item opens directly from the same six-page list.

| Keys | Action |
| --- | --- |
| Up / Down | Move through the list, wrapping at both ends |
| Left / Right | Turn the page |
| Return / Space | Launch the highlighted item |
| 1–5 | Launch by row position on the current page (1 = top row) |
| A | Play all 26 effects in sequence and return to the menu |
| M | Toggle menu music |
| S on page 6 | Cycle through four starting speeds for Étincelle |
| Escape in the menu | Return to the desktop |

The menu numbers run across all six pages. Play All is 1, the effects are 2–27 and Étincelle is 28. For example, press 5 on page 2 to launch Unlimited Bobs (10).

The menu, Inside the Atari, Vibe, Valbrume, Forges and Givre feature new YM2149 arrangements. Néon keeps its original score. The standalone Scrolling disk also includes the new Valbrume, Forges and Givre tracks.

An individual [Inside the Atari](SPECTACLE.md) chapter loops until Space. N skips to the next chapter. Each [Vibe](../vibedemo/README.md) shape loops independently. Space returns from Vibe and individual [scrolling scenes](SCROLLING.md). During the automatic scrolling tour, Space advances and Escape cancels. In [Étincelle](../../games/etincelle/README.md), press Fire or Space to start and Escape to leave. The menu remembers the selected row.

![Disk loading and unpacking on a PAL ST](../../docs/megademo2-loading.png)

Install [Pack68](../../sdk/tools/pack68/UTILISATION.md) once with `PACK68_HOME="$HOME/.cache/pack68" sh sdk/tools/pack68/setup.sh` from the repository root with VASM on PATH. The collection uses LZ4 Fastest for six programs and ZX0 for Vibe. See [decoder credits and licenses](PACK68.TXT).

Run `make megademo2` at the repository root. The build also keeps `Inside.st` for the [show timeline](docs/PLAN.md) and [motherboard](docs/CARTE.md) tests. [Scrolling.st](../../releases/Scrolling.st) is an optional standalone edition with the original thumbnail menu.

Run `NEOST_ROOT=/path/to/neost sh verify-menu.sh` here after building. See the [compression study](docs/COMPRESSION.md) for disk timings and byte comparisons with `mesure.rb`.

[Scrolling menu](scrolling/) and individual scenes in playback order

| Scene | Sources | Guide |
| --- | --- | --- |
| Néon | [neon](neon/) | [City](docs/NEON.md) |
| Valbrume | [valbrume](valbrume/) | [Panorama](docs/VALBRUME.md) |
| Forges | [forges](forges/) | [Forge](docs/FORGES.md) |
| Givre | [givre](givre/) | [Mountains](docs/GIVRE.md) |

Run the commands in the individual guides from this directory. The [playable Valbrume campaign](../../games/valbrume/) lives under games.
