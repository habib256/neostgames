# Valbrume · The Goblin Raid

**Version 1.1 · 47 encounters** · [Controls](SERMENTS.md) · [Combat mechanics](RAID.md) · [Performance tests](raid/BANC.md)

Run `make valbrume-i` to build the disk or `make run-valbrume-i` to play. The released disk is [`releases/Valbrume.st`](../../releases/Valbrume.st). The screenshots below show the forest, the bridges, the city gate and the new sailors captured in NeoST.

Version 1.1 fits all 47 encounters and the complete ending on an 80-track disk (720 KiB). It leaves 33 KiB free before saving. Keep the launcher, `RAID.PRG`, `PORT.PAK` and `VAL.PAK` from the same build. The game expects `VBPC` for the harbor and `VBV2` for the valley. The version appears at the bottom right of the [loading screen](../../docs/releases/valbrume-loading.png).

**Keeping your saves**

Copy any `VALBRM1.SAV` and `VALBRM2.SAV` files from your previous disk to the root of a fresh, writable copy of `Valbrume.st`. Choose **Quit** in the game to save before closing the emulator.

![Forest, bridges, gate and sailors](../../docs/valbrume-rc22.png)

[Light changes at waves 1, 3 and 5](../../docs/valbrume-palettes-rc22.png) · [Interceptions and captain](../../docs/valbrume-rc21.png) · [RC19 tour](../../docs/valbrume-rc19.png) · [See the six harbor districts in combat](../../docs/valbrume-port-rc19.png) · [Eira at the windmill](../../docs/valbrume-rc16.png)

To check the harbor without playing through the campaign, build the disk and run `VALBRUME_I=1 ruby games/valbrume/raid/voyage.rb` with `NEOST_ROOT` set. The [voyage test](raid/voyage.rb) uses a temporary copy to check the full tour, the scenery masks and Eira’s ship. The [scene tests](raid/raccord.rb) check both edges of the screen and the [lighthouse test](raid/phare.rb) checks the three strikes, the four replies and the ending.

Bram steps out of his windmill overlooking the wheat fields, the forest and the city by the sea. Eira taps her gold bracelets three times. Watch for the same signal on the ship with the red sail.

Boot a writable copy on a 1 MB color Atari ST or STE. The game follows the TOS video mode. Gameplay runs faster at 60 Hz. At the title, press **Fire** or **Ctrl** to open the main menu. Press **D** or wait 30 seconds to watch the seven-minute demo. In the four vale stages, Bram chases two fleeing goblins, then fights three waves of foes, sixteen times over. Each fight shows one of his moves, named in the HUD: thrust, combo, jump smash, uppercut, low kick, shield, charge, guard break, counter, bomb kick, leap, backhand and storm. The demo never reads the floppy. Press **V** for the two-minute scenery tour of all eleven stages. During the tour, move to return to the title or press **Fire** for the menu. During the demo, either action opens the menu.

![Bram’s rising hammer strike](../../docs/valbrume-uppercut.gif)

[Two ways to interrupt the captain](../../docs/valbrume-rc24.png) · Run `VALBRUME_I=1 ruby tools/disks.rb check` from the repository root to compare the first disk with `releases/Valbrume.st`. Any difference is an error.

## Home Run

Line up a light enemy between Bram and an archer. Launch the enemy with **Up + Fire**, then release. As they start to fall, tap **Fire** at neutral or press **Fire** toward them. The goblin flies in the direction of Bram’s swing, even after a knockout. The hit earns 400 extra points and can cause one more collision worth another 400.

## Arena

Highlight **Arena** in the main menu, press **Left** or **Right** to choose any of the eleven locations and press **Fire** to fight. Your **Play** stage stays selected. The game draws opponents at random for each match. Only one shooter can join a pair. The Goblin King and the captain fight alone.

Win two rounds to take the match. The verdict shows your time and your best time against that pair. **Fire** starts a new draw at the same location. **Esc** returns to the Arena row. The Goblin King keeps his single duel. Switching between the valley and the coast reads the disk.

### Two-player duel

On **Arena**, press **2** or **Fire on joystick 0** (the mouse port). P1 starts as Bram. P2 plays one goblin at a time, taking over the second on the first knockout. On the coast, the two fighters are a sailor and a deckhand. Defeat both with Bram or knock him out with either fighter to win a round. You swap roles every round and keep your own score. First to two wins.

| Player | Joystick port | Keyboard |
| --- | --- | --- |
| P1 | 1 | Arrow keys and Ctrl |
| P2 | 0 | I, J, K, L and Space |

As a goblin or sailor, move left or right to close in or retreat. Tap **Fire** to thrust, **Forward + Fire** to lunge, **Down + Fire** to sweep or **Up + Fire** for a heavy strike. **Back + Fire** gives you a quick backstep. Try it as Bram releases his hammer, then close in while he recovers.

Bram keeps his one-button controls. In a duel, use **Down**, then **Back + Fire** to cast a storm. Either joystick can start a rematch. **Esc** returns to Arena and **Fire on joystick 1** starts a solo match.

## RC30

**Arena** replaced Combat School. Coins wait off screen at jump height until you walk towards them. The market thief is gone. When a move lands in the arena, the HUD names it for a second in place of the round: thrust, combo, uppercut, low kick, kick guard, counter and more. With one hammer lit, the storm now throws a bolt at every engaged foe. With two, the hammers land on the foes around Bram and lightning runs along the ground. The harbor water has been redrawn in perspective, and a coin taken while an arrow or a bomb is in flight no longer leaves a copy behind.

The shield stops everything that comes from the front, at any height. Raising it at the last moment gives the perfect parry, with a window of six ticks on Easy, four on Normal and three on Hard.

RC30 also follows an adversarial review of the rules. The plunging strike needs a real jump to hit hard. Forward + Fire now triggers the veteran's guard. The Goblin King no longer falls to three full charges before he can attack, and the captain's second guard lasts at least two blows. Bram meets the captain with full life. The Ember rune fills a charge in 37 ticks instead of 29.

The game was too easy, so the three levels move up one step. The former Normal is now **Easy**, the former Hard is now **Normal** and the default, and **Hard** is new: four health points, a three-tick parry and faster shooters. On Normal and Hard the first swordsman of every encounter can raise a guard, on Hard from your very first thrust. Answer with a low kick, an uppercut, a charge, a plunging strike or a blow from behind. [RAID.md](RAID.md) lists each rule with its old and new value.

The HUD is now a single bar over a frameless text line. Bram's life is a bar of segments instead of hearts, and the words BRAM, BEST, SCORE and MAG are gone. The main menu is centred. **Quit** returns to the title by default and saves your profile either way.

The idle demo lasts about six minutes and stays in the valley. Each of its sixteen sequences opens like the title screen, the two goblins panic and flee, then Bram fights and names the technique shown. Opening a chest plays a fanfare and throws gold sparks. The barrel is one still drawing with a turning yellow bung. The sentry interceptions are removed with the thief: on the coast you walk the obstacle route, then meet the patrol.

The ending now cuts the departing ship with six three-second close-ups, Bram then Eira, from sorrow to collapse to resolve. Each pair falls in the silence between two of Eira's replies, so the three chimes of a reply are always heard whole, over the sea. The goblin ship is a clinker-built longship sitting in the water. The credits add a GPL-3 copyright line and thanks, and state that AI was used in the making process. The original RC30 disk used 82 tracks (738 KiB). Version 1.1 keeps all six portraits on 80 tracks. Tests used emulated ST and STE machines.

A picture and its palette now always arrive together, at launch included. The ending close-ups fade in from black and back, and the demo moves from one sequence to the next through a tile wipe. Hooks, icicles and high coins no longer leave a block of misplaced boats and water on the far layer behind them. Harbor light now glitters across the whole water surface: the old columns of reflected light split in two when the near and far water scrolled at different speeds.

Fixed in this candidate: a wrong sky band at the beacon during the demo, flickering credits after the tour, a captain's rank that leaked into a random rematch, and coins that carried over from one game to the next.

## RC29

Bram can raise his shield mid-charge. The combat demo gives you time to read the scene, birds fly higher and the city gate reloads its moving layers after the bridges. The king stays visible after defeat. Archers move their feet when tracking Bram, and kicked barrels roll off screen. Look for a second coin after a successful jump in the fields. Ground coins replace healing gems.

## RC28

RC28 keeps all eleven locations and their feats while cutting eight harbor encounters. Dim arrows ask you to release Right. Bright arrows invite you forward. Heavy hammer blows have a larger head, a short gold trail and a longer impact pause.

## RC27

The title wings are clean, Eira’s face stays visible as she tilts her head, and patrols step back in combat.

## RC26.4

The [six chest emblems](../../docs/valbrume-coffres.png) identify the districts. At the [lighthouse](../../docs/valbrume-braseros.png), dive onto broken masonry or kick a bronze brazier. On the second market route, only the coin beyond the two barrels charges your hammer.

## RC26.3

Only the shipyard, foundry and lock have crane hooks. Look for an extra high coin in the market and a flame and a high coin on the lighthouse approach.

## RC26.2

[See the new obstacles in NeoST](../../docs/valbrume-objets.png) · Missed pickups stay on the path. Jumped barrels keep rolling and open chests stay in place. Press **Forward + Fire** near a rolling barrel to kick it back. In the cave, step closer to shake an icicle loose, then stop short or use **Up + Fire** as it falls.

## RC26.1

[The lighthouse and the bell in NeoST](../../docs/valbrume-phare.png) · Bram swings upward into the bronze. Short taps count even during a swing. Each strike advances the counter and makes the bell sway.

## RC26

The home menu offers **Play**, **Arena**, **Options** and **Quit**. Left and right on **Play** select an unlocked stage. **Options** still holds the mode, difficulty and rune.

![Stage rank, forest fight, foundry shortcut and the captain’s salute](../../docs/valbrume-exploits.png)

Strike the first goblin with Fire. A perfect high block against the second encounter’s heavy blow primes lightning. Try **Up + Fire** as the first goblin winds up in the third field encounter. A well-timed uppercut defeats him and can knock him into his partner. Practice a charged strike against the fourth pair and vary attack heights in the final duel. On bridges, launching a light opponent over the edge earns 400 points.

On routes marked **RUN PAST**, sprint through the last ground coin to bypass the patrol. Look for rising hooks in the shipyard and cooling grates in the foundry. Allow four pixels to stop after sprinting on ice.

Hold Fire as the first goblin approaches in the third field fight. Let the second one line up behind him and release at full charge. The collision empowers your next strike. In the harbor, jump over barrels for speed or kick them back with **Forward + Fire** or **Down + Fire**. The first return per wave earns 400 points and takes one hit point from the first melee enemy with at least two.

At each exit, **CLEAN** counts flawless waves and **TECH** counts 400-point feats. **SLAM** and **BOMB** show how many came from collisions and successful bomb returns. Multiply CLEAN by five, divide by the stage length, round down and add up to three TECH points. Ranks B, A and S start at 3, 5 and 7 respectively. In Story mode, press **P** to see your current rank, clean waves (C), technique points (T) and the stage feat. A plus sign marks success. At the exit, **FEAT WON** replaces the SLAM and BOMB breakdown. At the exit, the chime plays one note for C through four for S. Select **Level** to see your best rank and completed feat for each difficulty. Finish the stage to claim the feat. Choose **Quit** on a writable disk to keep your results across restarts.

RC26 adds [eleven stage feats](SERMENTS.md#les-onze-exploits-de-story). In the market, clear the three barrels of the last gangway unhurt. At the shipyard, reach the high coin before the bar runs out. Kick out three fires at the foundry, smash two icicles with **Up + Fire** in the cave, or kick both barrels at the lock to weaken the next patrol. Kick the beacon fire to keep the scout away, then interrupt the captain’s signal. Lure a pursuing melee fighter onto a flame or ice patch you jumped over to stun him. The credits show your score, ranks and feat count for this run.

[Watch the S rank in the fields](../../docs/valbrume-rang-s.mp4) · [See the timer, pause screen and best rank](../../docs/valbrume-rangs.png)

The second cave patrol offers a choice before the two falling icicles in the third. Dive on the ice to weaken the patrol or go for the extra life in the chest. At the foundry, forcing the chest releases steam that holds the bomber back. At the lighthouse, the captain salutes before fighting. Watch the blade when his scarf lifts.

Type **TRAINER** at the title in either case to open the menu with all eleven stages selectable on **Play**. This lasts until quit and disables profile writes for the session.

Press **D** at the title to see four fights. In the fields, watch the rising strike and the charged follow-up. In the forest, Bram jumps over an arrow and dives at the archer. He then waits for a bomb to bounce and kicks it back at the thrower. On the bridges, he summons Odin.

A full charge can send a light enemy into a second one. If the second enemy is light and survives, it can hit a third. Each collision earns 400 extra points. Outside the story bridges, the last airborne enemy bounces back at the edge of the arena without scoring another hit. You can also earn 400 by catching a falling opponent with a thrust, jumping over an arrow (once per wave), or kicking a bomb back into an enemy (once per blast). Dive on the archer after clearing the arrow to earn another 400 on the same wave.

In the third field encounter a collision primes lightning. At the city gate, break the guard to get the same effect. In the market, collect the high coin after the triple barrel run without taking damage to carry lightning into the fight. At the lighthouse, a clean fourth crossing also arms lightning for the patrol before the captain. He remembers repeated thrusts longer than a guard. Watch his blade when he calls for help and attack the opposite height.

Since RC30, every coin follows one rule. A coin never moves by itself. At the start of each encounter, one is set just off the right edge at jump height, fixed to the scenery. Walk on and it scrolls into view. Jump to take it, and two more follow. It stays when the next fight begins, unless a foe lingers on it and takes it. No coin appears in the middle of the screen or rises from the ground any more. The demo and the ending now lead into scrolling credits, including special thanks to Reservoir Gods for GODLIB. Press Fire to skip the credits.

Each heart is one health point. The gold heart counts retries. Crossed swords mark the target’s health. Each blue potion lights one hammer with a higher chime. All three shimmer when Odin is ready.

With at least one lit hammer, press **Space** or the **left mouse button** to cast. NeoST maps Space to button 2 on a simple joystick or X on a standard gamepad. A request during a jump or attack waits until Bram is free on the ground. Either **Shift** key guards.

## RC25

The full hammer gauge flashes without covering the fight with text. A charged blow can send a light opponent into the next enemy. At the end of each area, Bram walks out of the picture and returns from the left after the story panel. The lighthouse has an original two-voice YM2149 theme, *Trois coups au large*.

![Bram leaves the fields, crosses into the forest and strikes two enemies](../../docs/valbrume-rc25.png)

## Play the first raid

Use **I** to jump, **J/L** to move left/right and **K** to crouch. The first two keys to the right of Tab are **Fire** and **Storm**. Use **A/Z** on AZERTY or **Q/W** on QWERTY and QWERTZ. Fire also skips the prologue and confirms menu choices. The arrow keys, Ctrl and the original M shortcut on a UK keyboard still work.

**Story** takes Bram through the fields, the forest, the bridges and the city. Defeat the Goblin King, fight through the harbor and follow Eira's ship. The HUD names the area in Story. The first four stages have five encounters each. When you walk right to leave a stage, Bram walks off screen and enters the next scene from the left. Control returns at the center. The remaining 27 encounters span the docks (4), night market (4), shipyard (4), foundry (3), sea grotto (3), king’s lock (4) and lighthouse (5). Choose **Level** to replay any unlocked location.

Take as long as you like between waves. One second after the last threat clears, gold chevrons appear. Walk or run right until the gold line fills to call the next wave. If the arrows are dim, let go of Right first, or simply keep walking three times as far. Stopping resets the line. You can walk back to a potion without calling the next wave.

In the forest, rush the lone archer, parry his first arrow or hold **Up or I** to jump over it. Crouching leaves you exposed. On the bridges, watch for the second charge coming from behind. At the gate, two quick thrusts can make the guard raise his shield on Normal and Hard. Kick low to break his guard. At the docks, watch the sailor’s wrist. A lowered blade warns of a sweep.

Look for **HOLD FIRE** or **AIR FIRE** on the walking route. Release a fully charged hammer against a chest, or dive onto ice in the grotto or rubble at the lighthouse. This starts the fight early and sacrifices the remaining pickups and clean detour bonus. Each district offers an advantage, from stopping the foundry bomber to charging your hammer at the lighthouse.

![Foundry patrol in RC23](../../docs/valbrume-rc23.png)

Beyond the docks, check the enemy named after **RUN** before waves two through four where available. Walk right for loot and a 400-point bonus if you get through unhurt. On Normal, hints disappear as you master each obstacle.

At the lighthouse, the captain fights alone first. Repeated thrusts make him advance behind his blade. Break his guard with a kick or block high as he retaliates. When he rallies, watch his sabre. If it covers his legs, use **Up + Fire** to swing the hammer under his chin. If it covers his face, kick with **Down + Fire**. Land the counter before he drops his guard to stop him calling the grenadier. Bram walks into the lighthouse. Once he reaches the bell, release Fire and tap it three times. You can also use Ctrl, Space, Enter or A on AZERTY (Q on QWERTY). Listen for Eira’s reply.

Jump over rolling barrels and crawl under hooks. A low kick (**Down + Fire**) breaks ice or rubble and puts out flames. Jumping over them leaves them dangerous on the way back. Each district has one chest. Land on its lid to jump higher or hit it with **Fire** for an extra retry. A diving hammer strike opens it too. Spinning coins appear from the first field and award 50 points each. Ground coins are worth the same. Red potions restore health. A retry in combat preserves the loot collected on the way to the ambush.

Watch the grenadier's throwing arm. He aims at you when he releases the bomb, either over the melee or along the ground. The fuse burns down and four lights go dark one by one. When the last light flashes, get clear or jump. **Down + Fire** kicks a grounded bomb back without resetting the fuse. The last goblin can panic after seeing others fall. Even if he runs, a lit bomb stays dangerous.

Hold **Fire** at neutral to charge the hammer. When the full bar flashes above Bram and the rising tone sounds, release Fire for eight points of damage against an unguarded target. Hold the charge until two light enemies line up. The first can knock a point of health off the second as it flies back.

Hold **Shift** to guard. On a joystick, hold **Fire** at neutral, then push forward or back. Keep holding Fire to aim the shield. Since RC30, a raised shield stops any blade or arrow from the front, whatever its height. Matching the height at the last moment still earns the perfect block. Hits from behind and bomb blasts still hurt. Pressing **Up** while charging cancels even a full charge and raises the shield high. Press **Up + Fire** together for an uppercut. Pressing **Forward + Fire** together still thrusts. **Back + Fire** also raises the shield immediately. On a precise arrow block, release Shift or Fire while moving toward the archer when **Leap** appears and tap Fire again in the air. When a veteran braces after two thrusts, use **Down + Fire** or **Up + Fire** to break through. A well-timed counter or guard break earns 400 extra points once per enemy.

Bram starts with six health points on Easy, five on Normal or four on Hard, plus three retries. In Story mode, the counter beside the hearts shows the current step in the area, out of three, four or five. Each retry restores the score and magic from the start of the wave or duel. Stop over a potion and hold **Down or K** alone for 0.2 seconds at 50 Hz. Moving or attacking interrupts the pickup. A red potion restores one heart on Normal and up to three on Easy or Hard. Only the first encounter in each area drops a blue potion, worth one magic charge. Red potions drop in the second and fourth encounters. Store up to three, then press **Space** or **Storm** or tap **Down** followed by **Back + Fire** to summon the storm. **Down + Fire** together still kicks. With one charge the spinning hammer fires lightning in all directions. Two bring a hammer down on either side of Bram. With three, Odin strikes with three hammers and charges the next melee hit.

During play, press **Esc** to return to the main menu. In the menu, set **Quit** to **Title Screen** with left or right and press Fire, or press **Esc** again to return to the title. From the harbor, the game reloads the valley and keeps the selected level and settings. Choose **Quit** to save changes and exit to TOS. Keep the disk writable and let the game finish writing before closing the emulator. It alternates between `VALBRM1.SAV` and `VALBRM2.SAV` and reads earlier profiles.

## Build and test

From this directory, run `ruby raid/traversee_test.rb` for the development build or `ruby raid/traversee_test.rb out/Continent.st` for the matching floppy on a temporary writable copy. Set `NEOST_ROOT` to the emulator checkout. This test follows the live encounter state, sends joystick and space key events, and reports knockouts, game overs, both bosses and Eira’s twelve taps.

From the repository root, `make test-valbrume-story` builds the first disk, tests profile recovery, ambush timer, stage transitions and district interactions, then plays through Story on both ST and STE. It saves and restarts a temporary disk copy to check the results.

From the repository root, `make valbrume-i` produces `games/valbrume/out/Continent.st`. `make run-valbrume-i` launches the GEMDOS build in NeoST and keeps saves under `games/valbrume/.local/raid/continent/`. `make test-valbrume-i` checks controls, wave starts, archers, grenadiers, fleeing enemies, retries, save recovery, the entire campaign, floppy boot and the demo. These targets build and test just the first episode.

For the video tests, provide the NeoST headless binary and TOS 1.04 and 1.62 ROMs in UK and US versions. ImageMagick 7 converts the [opening art](raid/art/OUVERTURES.md) and [harbor scenes](raid/art/MAREES.md) to ST bitplanes. The build uses a C99 compiler on the host for the [compressed executable](../../sdk/tools/dense.rb) and the optimal RaidPack encoder. Set `HOSTCC` to change the compiler. The [SDK selector](../../sdk/tools/select.rb) compares the loading picture and its reader together. Run `ruby games/valbrume/raid/frises.rb` after building to compare the 68000 renderer with a pixel reference across all 256 scroll positions.

With `NEOST_ROOT` set, run `ruby games/valbrume/raid/controle_moulin.rb` to compare all 424 opening frames from the disk against the original artwork. The older full-game joystick recordings in `campagne_i.rb` and `campagne_st.rb` still follow the earlier timings and cannot validate RC29. Use the reactive joystick test in `raid/traversee_test.rb` instead.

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
