# Valbrume · The Goblin Raid

**RC25** · [Controls](SERMENTS.md) · [Combat mechanics](RAID.md) · [Performance tests](raid/BANC.md)

Run `make valbrume-i` to build the disk or `make run-valbrume-i` to play. Download the [RC25 disk](../../releases/Valbrume-RC25.st) or the [RC25 package with a French guide and screenshots](../../releases/Valbrume-RC25.zip). The screenshots below show the forest, the bridges, the city gate and the new sailors captured in NeoST.

![Forest, bridges, gate and sailors](../../docs/valbrume-rc22.png)

[Light changes at waves 1, 3 and 5](../../docs/valbrume-palettes-rc22.png) · [Interceptions and captain](../../docs/valbrume-rc21.png) · [RC19 tour](../../docs/valbrume-rc19.png) · [See the six harbor districts in combat](../../docs/valbrume-port-rc19.png) · [Eira at the windmill](../../docs/valbrume-rc16.png)

To check the harbor without playing through the campaign, build the disk and run `VALBRUME_I=1 ruby games/valbrume/raid/voyage.rb` with `NEOST_ROOT` set. The [voyage test](raid/voyage.rb) uses a temporary copy to check the full tour, the scenery masks and Eira’s ship. The [scene tests](raid/raccord.rb) check both edges of the screen and the [lighthouse test](raid/phare.rb) checks the three strikes, the four replies and the ending.

Bram steps out of his windmill overlooking the wheat fields, the forest and the city by the sea. Eira taps her gold bracelets three times. Watch for the same signal on the ship with the red sail.

Boot a writable copy on a 1 MB color Atari ST or STE. The game follows the TOS video mode. Gameplay runs faster at 60 Hz. At the title, press **Fire** or **Ctrl** to open the main menu. Press **D** or wait 30 seconds to watch a two-minute tour of all eleven stages. The transitions count towards those two minutes in both PAL and NTSC. Move to return to the title, or press **Fire** for the menu.

![Bram’s rising hammer strike](../../docs/valbrume-uppercut.gif)

[Two ways to interrupt the captain](../../docs/valbrume-rc24.png) · Run `VALBRUME_I=1 ruby tools/disks.rb check` from the repository root to verify only the first disk.

## RC25

The full hammer gauge flashes without covering the fight with text. A charged blow can send a light opponent into the next enemy. At the end of each area, Bram walks out of the picture and returns from the left after the story panel. The lighthouse has an original two-voice YM2149 theme, *Trois coups au large*.

![Bram leaves the fields, crosses into the forest and strikes two enemies](../../docs/valbrume-rc25.png)

## Play the first raid

Use **I** to jump, **J/L** to move left/right and **K** to crouch. The first two keys to the right of Tab are **Fire** and **Storm**. Use **A/Z** on AZERTY or **Q/W** on QWERTY and QWERTZ. Fire also skips the prologue and confirms menu choices. The arrow keys, Ctrl and the original M shortcut on a UK keyboard still work.

**Story** takes Bram through the fields, the forest, the bridges and the city. Defeat the Goblin King, fight through the harbor and follow Eira's ship. The HUD names the area in Story. Each of the eleven stages contains five encounters. When you walk right to leave a stage, Bram walks off screen and enters the next scene from the left. Control returns at the center. The 35 waves at the docks, night market, shipyard, foundry, sea grotto, king’s lock and lighthouse take up most of a roughly 15-minute PAL playthrough. Choose **Level** to replay any unlocked location. The seven **Combat School** lessons cover the hammer, three shield positions, the flying counter against archers, the full storm spell and breaking a veteran's guard.

Take as long as you like between waves. One second after the last threat clears, **GO RIGHT** appears. Walk or run right until the gold line fills to call the next wave. If you see **RELEASE**, let go of Right first. Stopping resets the line. You can walk back to a potion without calling the next wave.

In the forest, rush the lone archer, parry his first arrow or hold **Up or I** to jump over it. Crouching leaves you exposed. On the bridges, watch for the second charge coming from behind. At the gate, two quick thrusts can make the guard raise his shield on Normal and Hard. Kick low to break his guard. At the docks, watch the sailor’s wrist. A lowered blade warns of a sweep.

Look for **HOLD FIRE** or **AIR FIRE** on the walking route. Release a fully charged hammer against a chest, or strike the ice in midair at the grotto or lighthouse. This starts the fight early and sacrifices the remaining pickups and clean detour bonus. Each district offers an advantage, from stopping the foundry bomber to charging your hammer at the lighthouse.

![Foundry patrol in RC23](../../docs/valbrume-rc23.png)

Beyond the docks, check the enemy named after **RUN** before waves two, three and four. Walk right for loot and a 200-point bonus if you get through unhurt. Double-tap right and hold to intercept a lone guard. Break the guard’s stance with a low kick in **DUEL**, kick back the bomb in **BOMB**, or time your shield against the arrow in **BOW**. **NO BACKUP** means you stopped both reinforcements. If they arrive, you can still win the fight. On Normal, hints disappear as you master each obstacle and return if you get stuck.

At the lighthouse, the captain fights alone first. Repeated thrusts make him advance behind his blade. Break his guard with a kick or block high as he retaliates. When he rallies, watch his sabre. If it covers his legs, use **Up + Fire** to swing the hammer under his chin. If it covers his face, kick with **Down + Fire**. Land the counter before he drops his guard to stop him calling the grenadier. Bram walks into the lighthouse. Once he reaches the bell, release Fire and tap it three times. Listen for Eira’s reply.

Jump over rolling barrels and crawl under hooks and icicles. A low kick (**Down + Fire**) breaks ground ice and puts out flames. Jumping over them leaves them dangerous on the way back. Each district has one chest. Land on its lid to jump higher or hit it with **Fire** for an extra retry. A diving hammer strike opens it too. Spinning coins appear from the first field and award 50 points each. Low pickups give 50 points and restore one health gem. A retry in combat preserves the loot collected on the way to the ambush.

Watch the grenadier's throwing arm. He aims at you when he releases the bomb, either over the melee or along the ground. The fuse burns down and four lights go dark one by one. When the last light flashes, get clear or jump. **Down + Fire** kicks a grounded bomb back without resetting the fuse. The last goblin can panic after seeing others fall. Even if he runs, a lit bomb stays dangerous.

Hold **Fire** at neutral to charge the hammer. When the full bar flashes above Bram and the rising tone sounds, release Fire for eight points of damage against an unguarded target. Hold the charge until two light enemies line up. The first can knock a point of health off the second as it flies back.

Hold **Space** to guard. On a joystick, hold **Fire** at neutral, then push forward or back. Keep holding Fire to aim the shield. Pressing **Forward + Fire** together still thrusts. **Back + Fire** also raises the shield immediately. On a precise arrow block, release Space or Fire while moving toward the archer when **Leap** appears and tap Fire again in the air. When a veteran braces after two thrusts, use **Down + Fire** or **Up + Fire** to break through. A well-timed counter or guard break earns 200 extra points once per enemy.

In Normal, Bram has eight health gems and three retries. Each retry restores the score and magic from the start of the wave or duel. Stop over a potion and hold **Down or K** alone for 0.2 seconds at 50 Hz. Moving or attacking interrupts the pickup. A red potion restores one gem on Normal and up to three on Easy or Hard. A blue potion gives one crystal. Store up to three, then press **Storm** or tap **Down** followed by **Back + Fire** to summon the storm. **Down + Fire** together still kicks. With one crystal the spinning hammer fires lightning in all directions. Two bring a hammer down on either side of Bram. With three, Odin strikes with three hammers and charges the next melee hit.

During play, press **Esc** to return to the main menu. In the menu, choose **Title Screen** or press **Esc** again to return to the title. From the harbor, the game reloads the valley and keeps the selected level and settings. Choose **Quit** to save changes and exit to TOS. Keep the disk writable and let the game finish writing before closing the emulator. It alternates between `VALBRM1.SAV` and `VALBRM2.SAV` and reads earlier profiles.

## Build and test

From the repository root, `make valbrume-i` produces `games/valbrume/out/Continent.st`. `make run-valbrume-i` launches the GEMDOS build in NeoST and keeps saves under `games/valbrume/.local/raid/continent/`. `make test-valbrume-i` checks controls, wave starts, archers, grenadiers, fleeing enemies, retries, save recovery, the entire campaign, floppy boot and the demo. These targets build and test just the first episode.

For the video tests, provide the NeoST headless binary and TOS 1.04 and 1.62 ROMs in UK and US versions. ImageMagick 7 converts the [opening art](raid/art/OUVERTURES.md) and [harbor scenes](raid/art/MAREES.md) to ST bitplanes. The build uses a C99 compiler on the host for the [compressed executable](../../sdk/tools/dense.rb). Set `HOSTCC` to change the compiler. Only the converted artwork and game data go on the disk.

With `NEOST_ROOT` set, run `ruby games/valbrume/raid/controle_moulin.rb` to compare all 424 opening frames from the disk against the original artwork. The older full-game joystick recordings in `campagne_i.rb` and `campagne_st.rb` still follow the earlier timings and cannot validate RC25.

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
