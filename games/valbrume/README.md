# Valbrume I · The Goblin Raid

**[RC16 disk](../../releases/Valbrume-I-RC16.st)** · [Disk and quick guide](../../releases/Valbrume-I-RC16.zip) · [Controls](SERMENTS.md) · [Combat mechanics](RAID.md) · [Performance tests](raid/BANC.md)

![Eira signals to Bram at the windmill in NeoST](../../docs/valbrume-rc16.png)

[See the harbor, Eira’s ship and Bram’s departure](../../docs/valbrume-port-rc16.png)

To check the harbor without playing through the campaign, build the disk and run `VALBRUME_I=1 ruby games/valbrume/raid/voyage.rb` with `NEOST_ROOT` set. The [voyage test](raid/voyage.rb) opens all five levels on a temporary copy and checks the demo, both ships and the return to the menu.

Bram steps out of his windmill overlooking the wheat fields, the forest and the city by the sea. Eira taps her gold bracelets three times. Watch for the same signal on the ship with the red sail.

Boot a writable copy on a 1 MB color Atari ST or STE. The game follows the TOS video mode. Gameplay runs faster at 60 Hz. At the title, press **Fire** or **Ctrl** to open the main menu. Press **D** or wait 30 seconds for the seven landscapes and transitions. Move to return to the title.

## Play the first raid

**Story** takes Bram through the fields, the forest, the bridges and the city. Defeat the Goblin King, fight through the harbor and follow Eira's ship. Each of the five locations has five waves. Choose **Level** to replay any unlocked location. **Combat School** teaches the hammer, three shield positions, archery defense and the full storm spell.

In Normal, Bram has eight health gems and three retries. Each retry restores the score and magic from the start of the wave or duel. Walk over a red potion to recover up to three gems. A blue potion gives one crystal. Store up to three, then press **M** or tap **Down** followed by **Back + Fire** to summon the storm. **Down + Fire** together still kicks.

During play, press **Esc** to return to the main menu. In the menu, choose **Title Screen** or press **Esc** again to return to the title. From the harbor, the game reloads the valley and keeps the selected level and settings. Choose **Quit** to save changes and exit to TOS. Keep the disk writable and let the game finish writing before closing the emulator. It alternates between `VALBRM1.SAV` and `VALBRM2.SAV` and reads earlier profiles.

## Build and test

From the repository root, `make valbrume-i` produces `games/valbrume/out/Continent.st`. `make run-valbrume-i` launches the GEMDOS build in NeoST and keeps saves under `games/valbrume/.local/raid/continent/`. `make test-valbrume-i` checks controls, the archers, retries, save recovery, the entire campaign, floppy boot and the demo. These targets build and test just the first episode.

For the video tests, provide the NeoST headless binary and TOS 1.04 and 1.62 ROMs in UK and US versions. ImageMagick 7 converts the [original sheets](raid/art/OUVERTURES.md) to ST bitplanes. Only the converted artwork and game data go on the disk.

| Area | Source | Guide |
| --- | --- | --- |
| Campaign, bosses and combat | [68000 code](raid/asm/) · [Bank and graphics generators](raid/generators/) · [Build and tests](raid/) | [Campaign](RAID.md) |
| Sprite poses and collision boxes | [mouvements](mouvements/) | [Animation](docs/MOUVEMENTS.md) |
| Controls and arena | [salle](salle/) | [Arena](docs/SALLE.md) |
| Scrolling and terrain | [traversee](traversee/) | [Journey](docs/TRAVERSEE.md) |

The campaign assembles from `salle/salle.s` with ROUTE and RAID enabled. The three earlier studies still supply code to the game. [Shared art generators](../../assets/valbrume/) also serve the [medieval panorama](../../demos/neostmegademo2/valbrume/). The panorama has its own build and is separate from the playable campaign.

## Motion Forge

The campaign and animation atlas use Node.js 20 to render all 111 animations offline. Run `make migration` to inspect the 14 characters, their silhouettes and rendering sources. Explicit frame edits take precedence in the game. Run `make run-forge` at the repository root to edit the dwarf's guard, walk, run and charged smash with a 2.5D skeleton. Use `make test-forge` to check constraints and `make bake-forge` to prepare a separate Motion Studio project. See the [Forge guide](docs/FORGE.md).

## Motion studio

From the repository root, run `make run-animations` to build and open the offline editor. Playback starts at half speed. Choose **Edit motion** for joint controls, keyframes, timing, pixel tools and side-by-side comparison.
With Ruby and Node 20, `make animations` writes `games/valbrume/out/Animations.html`.
Use `make import-animations EDITS=/path/to/edits.json` with Node 20 to validate a saved project and install it for the next build. Only dwarf motions labelled **Game pixels** feed the game banks. The [studio guide](docs/ATLAS.md) covers controls, export and timing.

Run commands in the French guides from this directory unless otherwise indicated.
