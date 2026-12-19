# Valbrume

[Play the campaign](../../releases/Valbrume.st) · [Controls and combat](RAID.md) · [Performance tests](raid/BANC.md)

Bram and Princess Eira are due to wed at dusk. When the Goblin King takes Eira to forge an army, Bram follows her trail from the bridge to the harbor and into the Ash Mines. Listen for three taps of a hammer. In their forge, that means “I’m here.”

At the title screen, tap **Down** on the joystick or keyboard to cycle through **Normal**, **Hard** and **Easy**. Press **Fire** or **Ctrl** to start. Easy lets you retry a boss with the score you had when you entered the arena. Hard gives you six gems for each boss and no healing between waves.

From the repository root, use `make run-valbrume` to launch the development build, `make test-valbrume` to replay the joystick tests and `make prototypes` to rebuild the earlier studies.

| Area | Source | Guide |
| --- | --- | --- |
| Campaign, bosses and combat | [68000 code](raid/asm/) · [Bank and graphics generators](raid/generators/) · [Build and tests](raid/) | [Campaign](RAID.md) |
| Sprite poses and collision boxes | [mouvements](mouvements/) | [Animation](docs/MOUVEMENTS.md) |
| Controls and arena | [salle](salle/) | [Arena](docs/SALLE.md) |
| Scrolling and terrain | [traversee](traversee/) | [Journey](docs/TRAVERSEE.md) |

The campaign assembles from `salle/salle.s` with ROUTE and RAID enabled. The three earlier studies still supply code to the game. [Shared art generators](../../assets/valbrume/) also serve the [medieval panorama](../../demos/neostmegademo2/valbrume/). The panorama has its own build and is separate from the playable campaign.

## Motion Forge

Run `make update-valbrume` to rebuild the workshop, prototypes and campaign, run the joystick and campaign tests, and refresh `releases/Valbrume.st` locally. The campaign and animation atlas use Node.js 20 to render all 111 animations offline. Run `make migration` to inspect the 14 characters, their silhouettes and rendering sources. Explicit frame edits take precedence in the game. Run `make run-forge` at the repository root to edit the dwarf's guard, walk, run and charged smash with a 2.5D skeleton. Use `make test-forge` to check constraints and `make bake-forge` to prepare a separate Motion Studio project. See the [Forge guide](docs/FORGE.md).

## Motion studio

From the repository root, run `make run-animations` to build and open the offline editor. Playback starts at half speed. Choose **Edit motion** for joint controls, keyframes, timing, pixel tools and side-by-side comparison.
With Ruby and Node 20, `make animations` writes `games/valbrume/out/Animations.html`.
Use `make import-animations EDITS=/path/to/edits.json` with Node 20 to validate a saved project and install it for the next build. Only dwarf motions labelled **Game pixels** feed the game banks. The [studio guide](docs/ATLAS.md) covers controls, export and timing.

Run commands in the French guides from this directory unless otherwise indicated.
