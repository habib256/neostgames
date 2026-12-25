# Valbrume II · Beyond the Seas

Bram leaves the lighthouse in **I · The Beacon**. At the first bolt of lightning, he faces a wall of water. The camera pulls back threefold for **II · The Open Sea**, then returns to the original view as the storm clears off **Coral Cove**. Cross ten coastal stages, take the mountain pass and clear ten dwarven mine chambers. The last gate opens on **The Heart of the Mountain**, a tower that turns as Bram climbs it. Ice, then snow, takes over floor by floor. The reunion takes place at the summit, in the snow.

The game has three parts: **the sea**, **the platform rooms** and **the climb**.

Allow about three minutes for a clean run at full sail and close to five while learning. Each of the three legs covers 14,336 units in seven short lessons. Two white marks divide the gold line into thirds for the lighthouse, the storm and the approach to the island. Your speed determines how long each leg takes.

**Press 2** at the title or during the demo to land at Coral Cove. **Press 3** to enter the mines at the Pithead. **Press 4** to go straight to the tower. With a joystick, move right from **Sail** to reach the other entries, then press fire. The main adventure still starts at sea.

From the repository root, run `make run-valbrume-ii` to play in NeoST. `make valbrume-ii` builds `games/valbrume2/out/Beyond.st` independently of the original campaign. Use a copy of the disk on a colour PAL ST or STE with 1 MiB. Build dependencies are VASM, Ruby, a host C compiler, Node.js, ImageMagick 7, mtools and [Pack68](../../sdk/tools/pack68/UTILISATION.md). Set `PACK68_HOME` if it is not in `~/.cache/pack68`.

The build checks the contents of the source files and generated assets for the sea and rooms, Bram and the tower. If you only change assembly code, it reuses all three sets. Use `make FORCE=1 valbrume-ii` to regenerate them. The assembler and disk builder run every time.

The build also creates `out/HDD`. Copy the whole folder to a hard disk and launch **`VAL2.PRG`** in low resolution. Keep the three PAK files beside it. The original `VALBRUM2.PRG` is an identical copy for existing shortcuts. Use the short name for NeoST autostart on STE with TOS 1.62 so that quitting returns to the desktop. Allow 2 MiB when starting from the GEM desktop. The floppy edition starts from AUTO on a 1 MiB machine. Each mark in the loading bar represents up to 64 KiB read from disk. Unpacking and building the tower take a little more time after the last mark.

Bram's animations load once per session, even on a 1 MiB ST. With enough free memory, the game also keeps both programs in RAM after their first use. Returning to the title then takes about 1.5 seconds in NeoST. The loading bar only appears when the game reads a file. Inside the tower, press **Esc** then **R** to retry from your checkpoint or **N** to rebuild the tower without reading the disk.

## Controls

| Input | Action |
| --- | --- |
| Left / right on the menu | Choose **Surf**, **Sail**, **Beach**, **Mines**, **Climb**, **Demo** or, once a room has been reached, **Continue**. Release the direction between choices. |
| Fire, Ctrl or Space | Confirm the selection, take over from the demo, enter the mines from the pass or return to the menu after the ending. |
| 2 / 3 / 4 | Start the coast, mines or tower. |
| C on the menu | Enter a four-digit chapter code using the top row of number keys. Esc cancels. |
| P | Pause at sea, in a room or in the tower. Press P to resume or Esc for the menu. |
| R while paused on land | Retry the room immediately. Treasures, enemies and puzzle floors reset. In the tower, return to the last door for the cost of one fall. |
| Right / left in Sail | Push right to accelerate, left to brake and back up. Centre the stick to stop on the water or carry your momentum in the air. |
| Hold fire in Sail | Sink the hull, then release to jump. On the keyboard use Space, Ctrl, Return or the Up arrow. |
| Down in flight | Dive to land sooner. Diving under sail also builds speed. |
| Hold fire in Surf | Keep sailing forward. Left and right trim the bow. Tap Up to arm a jump at the next white crest. |
| R at sea | Toggle rain, lightning and thunder. The sea route stays the same. |
| Left / right on land | Walk or steer in the air. Tap twice and hold to sprint. |
| Up or Space on land | Jump. Use Space to jump at the foot of a ladder. |
| Up / down at a ladder | Climb or descend. While descending, hold fire to slide faster. Release the stick to stop on a rung. |
| Fire or Space on a rung | Jump off. Add left or right to leap sideways. |
| Tap straight Up while falling past a ladder | Catch a rung. Holding Up through a jump leaves you in the air. |
| Down | Crouch. Add left or right to creep up to a ledge. In the air, drop faster. |
| Fire or Ctrl on land | Tap to swing the hammer. Hold at neutral, then release for a charged smash. |
| Up + fire / down + fire | Uppercut / low kick. Hold Down and tap Fire to strike at ankle height. |
| Forward + fire | Thrust with the dagger. Press fire during a sprint to lead with the shoulder. During an arrow warning, pressing towards the shot with fire raises the shield. |
| Fire in the air | Dive with the hammer. |
| Hold fire, then push left or right | Raise the shield on that side. Shift + left or right turns and guards in one move. Shift alone or Back + fire guards the side Bram faces. Let go within 0.12 seconds of back + fire for a backhand. |
| Tap Down with the shield already raised | Step back behind the shield. Keep holding fire or Shift to stay on guard. |
| Fire three times | Hammer, backhand, overhead smash. |
| H in a room or in the tower | Hold for a hint. With a joystick, stand still for two seconds. |
| Hold Return on land | Choose a gesture with left / right, then release to perform it. |
| M or joystick Down at the title | View challenges and room medals. Finish the climb to unlock play. |
| At challenge results | Fire retries the same challenge. Down opens the mode picker. Esc returns to the title. |
| Esc | Return to the menu. Press again to quit to TOS. In the tower the first press opens the local menu. |

**Chapter codes** appear during a pause on land. In a room, press **P** to compare your time with the speed star goal. Use **1357** for Coral Cove, **2648** for Windmills, **3719** for Pithead, **4826** for Magma Vein and **5963** for the tower. Codes start a new score at the chapter entrance. Choose **Continue** to keep your current score and resume at the last room or tower door instead.

### Sail · direct control

**Sail** is selected at the title. Press fire to start and release it once. Hold Right to move forward. Left brakes and then backs up. When you let go on the water, the boat stops where you left it. You can back up to the start of the current leg. The swell keeps rolling towards shore.

**Hold fire, then release to jump.** Watch the hull sink and the coral line fill. A tap gives you a hop. Full charge takes 0.4 seconds. Hold it as long as you like, even at a standstill or in reverse. You can steer throughout. A diagonal on the stick keeps your charge. On the keyboard, use Space, Ctrl, Return or the Up arrow.

**Try it at the lighthouse.** Hold Right. Press fire on **HOLD FIRE** and release on **RELEASE!** to collect the high coins or clear a hazard. To fly over the next wave, charge as you approach the white spray. Let go as the bow climbs into it, when **LET GO!** appears. **GLIDE!** confirms the extra lift. Let go of Right to coast in the air, press Down to dive, or start charging the next jump before you land.

### Surf · assisted sailing

Move one place left from **Sail** at the title and confirm **Surf**. Esc returns you to the menu. Centre the stick before making a new selection. Hold fire and tap Up as the boat climbs towards a white plume. Each tap arms one jump for 0.9 seconds. You can press early, even before you land. The line under **TAP UP JUMP** turns turquoise when a jump is queued or the boat is airborne. Aim for the turquoise streaks on the far side of the next crest.

**TOO EARLY** and **TOO LATE** describe where you landed relative to the next crest. A gold wake appears at five consecutive surfs. The tenth gives you an extra burst of speed. At the island the game shows your surf percentage, collisions and longest streak for this voyage.

**Control the flight under sail.** Near the top of the jump, push right and hold it through the splash. Centre the stick as the spray rises. At full sail the bow settles into a forward lean, with a shallower angle in calmer water. Push left to lift the bow. The bar under **L/R TRIM** shows the weight shift. The gold chevrons by the bow suggest a direction and disappear when you follow it.

**Read the waves.** A curling white lip marks each launch. A short, low jump and a long leap follow one another along the coast. In the storm, the second wave lifts you above the deepest trough. The third landing comes sooner. When the chevrons point down, tap Down near the top of the jump, then hold right to meet the slope. A longer dive brings the boat down earlier. Keep fire pressed throughout. On the fourth jump, keep the sail up to cross the widest gap. Look for arcs of five coins along the coast and three at sea.

**Match the slope.** Lean back on the climb, ease the bow forward on the descent and line up both ends of the hull for landing. Riding the slope adds speed, especially downhill. Burying the bow costs twice as much speed as lifting it too high by the same angle. A fast, clean landing earns **PERFECT**, a burst of speed and gold streaks behind the boat. Take off near the crest and land cleanly on the downhill side of the very next wave to earn **SURF +2**. Each consecutive pair adds another coin to the bonus, up to **SURF +6**. The chime rises with the bonus. The two counters beside the leg name show the current surf chain on the left and the best chain on the right. A missed pair starts a new chain on the next surf. A collision breaks the chain. Hold the forward trim through a clean landing for a longer boost.

### The crossing

**The sea teaches one thing at a time.** Short tips at the top of the screen name each lesson.

| Leg | What you learn |
| --- | --- |
| The Beacon | Catch the wind on small waves, jump, then lean into the landing. Barrels come next, then reefs, then wrecks as the swell doubles in height. |
| The Open Sea | Surf waves up to twice the height of the mast and dive for the short landings. A calmer stretch halfway through lets you breathe before the biggest set. |
| Coral Cove | Leap over lone sharks, then packs mixed with barrels, wrecks and reefs. The water is clear for the final run to the pier. |

**Sharks swim towards you.** A growl and **SHARK!** warn you as the fin appears. It turns into open jaws as it closes in. Charge and release in time to clear it for three extra coins. A bite costs five coins and half your speed.

Watch the wave wash over the reefs and shipwrecks. Jump over the exposed tips. A collision costs half your speed. Choose the high coin arc or stay low over a barrel. Break it at planing speed for three coins and a second of extra speed. A slower hit costs a quarter of your speed. The counter at the top left records gold for this crossing. The adventure continues even if you miss every coin.

The shower builds offshore and clears near the landing. Gusts and boat speed change the angle of the rain. If you are airborne at the first white mark, you finish the jump before the lightning cuts to an illustrated view from the deck. Seven further bolts light up the sea, with thunder following each flash. Press **R** at the title or at sea to turn off rain, flashes and thunder. The illustration and waves remain.

The gold line shows distance covered. The clock stops at the pier and reads seconds to the nearest lower tenth. Leaving the menu idle for 12 seconds starts a sailing demo using the Surf controls. Press fire to start a fresh run in Sail.

**Going ashore is automatic.** Bram jumps out of the boat and lands on the sand. Use the same arrows or I/J/K/L and Ctrl as in the first Valbrume. The first key to the right of Tab also attacks. Walk right to the first ladder. Jump over a crab, bounce off its shell or knock it out of the way. In Coral Cove, getting caught sends Bram back to the last ladder he climbed. The chest stays open and Bram keeps any shells he collected.

**Watch the moving joystick** below the playfield. A dot beside the stick means fire. The first rooms demonstrate jumping, swinging the hammer, bouncing, parrying, sprinting and charging. The mines demonstrate the low kick and the key toss.

**Missing a treasure?** Hold **H** or let Bram rest on a platform for two seconds. Look below the playfield for a hint such as **CHEST UP LEFT**. It tells you where the object is, even if you have to take a detour. The hint follows moving treasures and dropped keys. It points to the gate once you have everything. Lessons, combat warnings and Eira’s signal take priority over automatic hints.

**Jumping on land.** Tap Up while moving left or right to jump past a ladder. Push straight up at the foot of the ladder to climb. You can jump just after stepping off a platform or tap Up just before landing to spring straight into the next jump. Hold Up or Space as you land on an enemy to bounce higher. There is less headroom on the top ledges. Reverse the stick to brake quickly, even in mid-air. You can also tap Up as an attack ends to jump as soon as Bram finishes the move.

**Line up a jump.** Hold Down and move sideways to creep to the edge of a platform. Bram stops there even if you keep pushing. Roll the stick up towards the gap to jump. Moving belts, currents and crumbling floors still affect him.

**Use the rungs.** Push straight Up as you approach the foot of a ladder. Climb all the way to the top to set a checkpoint, or jump sideways with fire to leave early. To catch the ladder again, release Up and tap it straight up as you fall past the rungs. Close to the ground, the tap still prepares your next jump. For a fast descent, start down the ladder and then hold fire. Release fire to slow down or centre the stick to stop.

**Find three shells to lift the portcullis.** The first is on the beach. Cross the piers to the left and climb up to the palm. Face the chest, release the direction and tap Ctrl or fire to break the lock. Walk through the shell, then jump right across the gap. Climb the last ladder and jump through the shell above the final gap. Walk right through the open gate. If you missed a shell, the bottom of the screen tells you where to look. You can climb back down.

## From the sea to the throne

| Stage | Coast | Dwarven mines |
| --- | --- | --- |
| 01 | Coral Cove | Pithead |
| 02 | Sea Arch | Blue Quartz |
| 03 | Shipwreck | The Winch |
| 04 | Twin Falls | Drowned City |
| 05 | Bone Reef | Stone Kings |
| 06 | Windmills | Magma Vein |
| 07 | Skull Rock | Glowcaps |
| 08 | Night Watch | Great Forge |
| 09 | Ice Bridge | Dragon Vault |
| 10 | Kingsgate | Deep Throne |

Each gate needs **three treasures from its own room**. Look for shells on the coast and gems in the mines. Break a chest with the hammer to reveal the treasure inside. Follow the glowing edge of each platform and use the ladders in both directions. Walk into the arch once its bars have lifted. At the pass, press fire to continue.

**Blue Quartz and Glowcaps are key puzzles.** Find two gems, then carry the key to the gate. Walk into the key to lift it above Bram's head. While he carries it he can walk and jump, but he cannot climb, attack or guard. Tap fire to put it down. **Up + fire tosses it onto the platform above.** A dropped key returns to its starting place after ten seconds and blinks for the last three. It also returns if Bram takes a hit or if the floor beneath it vanishes. Hit the lever to swap the orange and blue floors: one colour turns solid and the other becomes a dashed outline. The way out always remains possible, so you can experiment. There is no race to the gate in these two rooms.

After Coral Cove, Bram starts each room with three hearts. Crabs and beetles take one on contact. Jump onto them from above or use the hammer. Losing the last heart or falling into a gap returns Bram to the start of the room or the last ladder he climbed. His hearts refill and the treasures already found in this room are safe. After four frames at the checkpoint, tap a direction, jump or fire to get moving again. Holding a direction through the fall keeps the usual recovery time. You can also tap jump in the last 0.12 seconds of an ordinary hit to spring away as soon as Bram recovers.

**Block an arrow.** The bottom strip shows **ARROW LEFT** or **ARROW RIGHT** for the side the shot comes from. Hold **fire** and push towards that side, in either order. On the keyboard, press **Shift** and the corresponding arrow key together. When **HOLD SHIELD** appears, centre the stick and keep holding fire or Shift. **BLOCKED** confirms a safe stop. Bram’s back stays exposed.

**Time a reflection.** The gold bar shrinks as the arrow approaches. Raise the shield in the last 0.24 seconds to send the shot back. **REFLECTED** confirms the parry. Turning an already raised shield keeps the original timing. To duck instead, hold Down when **DUCK NOW** appears.

**Watch the goblin archers on raised platforms.** They appear in Shipwreck, Windmills and Night Watch, then in Drowned City, Stone Kings, Great Forge and Deep Throne. Watch the bow draw back and the arrowhead flash. You can also jump over the shot. At close range a low kick works well. An archer who is hit falls off his platform and stays down until Bram leaves the room.

The coastal crabs use the original walk and pincer animations from Valbrume. Jump on the shell or strike before the claws reach Bram. The beetles live underground.

**Chain attacks.** During the last 0.28 seconds of a swing, tap the command for your next attack. Bram remembers the direction even if you release the stick before the swing ends. Try a hammer tap followed by Down + fire for a sweep. A jump ordered at the end of the swing replaces a queued attack.

**Defend after striking.** Once the hammer has passed its target, use Back + fire or Shift to raise the shield during recovery. With the shield up, tap Down to retreat up to 24 pixels. Bram stops at the edge of the platform and keeps facing the same way. The shield still covers his front. Stepping back gives no extra parry window. Pressing Down and fire together from rest still kicks.

**Charge the hammer** by holding Fire or Ctrl without moving. After 0.2 seconds a bar appears above Bram. At 48 ticks (0.96 seconds), it flashes and a rising chime sounds. Release to strike. A full-power smash lunges forward up to 24 pixels. Bram stops at the edge of his platform.

**Up + Fire** throws an uppercut on the ground. If you have trouble pressing both together, start with fire and push up within 80 ms. For a high guard, let Bram start charging before you push up.

**Down + Fire** uses the sixteen-frame low kick from the first campaign. Press both together or tap Fire while crouching. The shorter eight-frame kick is still available in the gesture selector.

**Make every hit count.** A plain hit or a stomp stuns a patrol for four seconds. Watch for it blinking just before it returns. If you land on its spot, it stays harmless until you move clear. A fully charged smash, or any hit on a flipped patrol, removes it until Bram leaves the room. Raise the shield just before contact for a precise parry. It flips a patrol onto its back for two seconds, and the next hit finishes it. Precise parries, knockouts and charged hits freeze the action for 80 ms, with a spark at the point of contact.

**Watch for the charge.** From Sea Arch onwards, crabs and beetles stop and raise their claws before rushing along the platform. The warning lasts from 0.8 seconds on the coast to 0.6 seconds in the last mines. Only one of them charges at a time. Jump, strike first or parry.

**Crabs and beetles need different answers.** Any blow works on a crab. In the mines, a beetle's shell turns aside hammer taps, uppercuts and dagger thrusts from the front. The beetle then turns away without hurting Bram, and **DOWN FIRE** appears at the bottom of the screen. Kick low, stomp, parry, use a full charge or strike from behind. Its belly is exposed while it rears up before a charge and while it catches its breath afterwards.

**Listen at the gates.** In the first Valbrume, Eira taps her bracelets three times to say she is there. The same three chimes answer Bram when the gates open at Kingsgate, Stone Kings and Dragon Vault, with a star above the arch each time. They ring once more when the two are reunited at the summit.

**Springs and conveyor belts.** A spring throws Bram past his normal jump, up to the next floor. Five rooms have one: Twin Falls, Skull Rock, Kingsgate, Magma Vein and Dragon Vault. In the mines, chevrons on a platform show which way its belt runs. It carries Bram along when he stands still and speeds up or slows down his walk.

**Find the way out.** In Bone Reef the high shell releases the chest lock. In Blue Quartz and Glowcaps the key symbol lights up while you carry the key. At the end of a ladder Bram has 1.2 seconds to look around before enemies can hit him. Moving away or attacking ends that protection. The right ladder at Pithead has a fixed landing beside the belt.

**Stay ahead of the lava in Magma Vein.** Take the bottom gem, climb on the left, open the chest and take the right ladder to the top gem. Ride the conveyor left to the gate. If the lava reaches Bram he returns to the last landing with his gems and the lava drops again.

Gusts push Bram in Windmills, with the windsock as a warning. A platform rises and falls in The Winch.

| Room | What to watch for |
| --- | --- |
| Shipwreck | The central logs crack underfoot, then give way for two seconds. |
| Twin Falls | Push right against the current on the middle step. |
| Bone Reef | Use the hammer on the barricade or let the crab break it. |
| Night Watch | The outline of each darkened platform stays visible between flashes. |
| Ice Bridge | Cross the cracked ice quickly. It breaks sooner than the logs. |
| Drowned City | Strike the lever near the entrance to drain the water and make the way back easier. |
| Stone Kings | Break the statue with the hammer or leave its ledge as its eyes light up. |
| Great Forge | Descending hammers mark the moment the plates turn hot. |
| Dragon Vault | A glow on the left warns of a jet of fire. Crouch or raise the shield. |

**Climb the Heart of the Mountain.** Bram stays in the middle of the screen while the tower turns around him. Push straight Up at a door to cross to the far side. Use a diagonal or Space to jump past it. Every door is a checkpoint. Three keys open the three locked doors. Pull the levers to swap the ember and quartz slabs, ride the lifts and wait out the gusts near the top. Cracked slabs fall shortly after Bram lands on them. The hammer, shield, low kick and key toss work as they do in the rooms.

**Find the next ledge.** Hold **H** or stand still for two seconds. The hint follows the ledge under Bram, including the far side of the tower. At a lever it takes account of the lit slabs and whether you are carrying the key. To pick a key back up, step away from it first. Hold **Down + left or right** to creep to the edge of a slab or lift, even with a key. Release Down to walk off. After a fall, wait four frames and tap left, right, jump or fire to take control early.

**Read the bar above the hint.** On a cracked slab the red bar counts down to collapse. Jump in the direction shown. In the wind, gold counts down to the gust and red shows how long it will last. Stay on solid ground until it passes. In calm conditions, hold fire at rest to fill the hammer bar. Release at white for full power. If you tap a directional attack during a swing, Bram remembers the direction even after the stick returns to neutral.

At floor 21 take the left fork and jump back to the right for the optional gem at floor 23. Drop back to the door to rejoin the main route. The balcony on floor 25 saves another checkpoint. The wind dies down at floor 28. Press **Esc** during the climb to resume with fire, retry the checkpoint with **R** for one fall, start a fresh climb with **N**, or return to the title with a second **Esc**. Retrying and restarting both work without reading the disk. Before the first snowfall, **N** reuses the stone tower. After snow has settled, the game takes a few seconds to restore the stone.

**Defeat the guardians.** Collect three shells at Kingsgate to wake the giant crab. In Deep Throne each gem summons a wave of guards. Finish off flipped beetles and defeat the third wave to face the mountain guardian. **LOW WAVE** and **HIGH BOLT** tell you what is coming. Wait for the gold bar to run out. Tap Up at **JUMP NOW** or hold Down at **DUCK NOW**. The timing follows your distance from the guardian. When the heart opens, the ivory bar shows how much time you have to strike. Face right on the final ledge. A charged smash takes two life bars. A precise parry sends the shot back for one bar. Retreat to the previous ledge for **CLAW BACK** or **ROCK BACK**, then jump back to the right. At one bar, the crab sends two waves and the stone king fires high then low. Wait for **STRIKE NOW** before swinging.

**Challenges and stars.** Each room awards a star for collecting all three treasures and reaching the exit, one for taking no damage and one for beating or matching the time shown beside **TIME** in the challenge menu. Stars accumulate across attempts. After the reunion press **M** or pull the stick down on the title screen. Left and right change modes. Up and down select a room. Fire starts the challenge and Esc cancels it. Your adventure checkpoint and score return when you leave.

* **Practice** starts any of the twenty rooms.
* **Time Trial** records your best time per room.
* **Boss Rush** links the two guardians without treasure hunts or guard waves.
* **Expert** runs from Coral Cove to Deep Throne with faster patrols starting from the opposite side in the fixed rooms.

**Read the results.** In Practice and Time Trial, **GOAL** is the time to earn the speed star. For example, **0010S34** means 10.34 seconds. Time Trial and Boss Rush show **NEW BEST**, **BEST TIED** or how far behind your record you finished. Boss Rush shows each fight separately too. Expert compares points over the full route.

Release the stick and button after crossing the gate. Press **fire** for another attempt from the start of the same challenge, **Down** to switch modes or rooms, or **Esc** for the title. Records, stars and the unlock last until you quit to TOS.

**Race to the gate if you like.** Once the bars lift, a countdown offers up to 50 extra points for a quick exit. Running out of time costs nothing.

**A full voyage is worth 10,000 points.** The sea is worth up to 2,000 for gold, surfs and time. The coast and the mines are worth 2,500 each, with a cap of 250 per room including bonuses. Reaching the summit pays 1,200 points, plus 150 per gem and up to 450 for a clean climb. Each fall costs 75 of that bonus.

**Ranks run from S to C.** They depend on time and hits taken. Precise counters can make up for up to two mistakes, but only a room without damage earns an S. At the summit the rank is relative to the points available from your starting chapter. S starts at 85%, A at 65% and B at 45%. Each starting chapter has its own best score. Progress and records last until you quit to TOS. Nothing is written to the disk.

**Three original tunes follow Bram.** A rolling 6/8 shanty plays on the menu and at sea, a bright march along the coast and a slow, heavy tune in the mines. The mines theme recalls the ballad from the first Valbrume, which returns for the reunion with Eira. Music carries on while a room loads and falls silent for the storm illustration. Coins, impacts and combat sounds always take priority.

The gesture selector comes from the original practice room. It plays extra animations such as mining, drinking, lifting, lighting a torch and saluting in place. These gestures do not add items or new objectives to the beach.

## Implementation and tests

The disk holds a small [launcher](lanceur.s) and two programs: the sea with the rooms, and [the climb](montee/MONTEE.md). They share one copy of Bram's frames on disk. The launcher keeps the score, records and last tower checkpoint in RAM. From this directory, run `HDD=1 ruby test_passage.rb` to check the hard disk build with 2 MiB. The same test with HDD unset checks the floppy build with 1 MiB. Both use the emulator and ROMs in `NEOST_ROOT`.

The game uses the NeoSTGames SDK. [The coastal artwork](art/README.md) is bundled for offline builds. [The scenery generator](crique.rb) assembles the background, docks, ladders and carved gate, then converts the result to four ST bitplanes. The game updates the waterfall, surf, torches, chest and rising portcullis in small regions of the screen. [Bram's bank](bram.rb) is built from the same 64 × 48 frames as [Valbrume](../valbrume/salle/banques.rb), including local frame edits. It adds the free jump from the motion atlas. Bram climbs ladders [with his back to the player](echelle.js), hand over hand, on the skeleton used by the hybrid animations. The shore palette maps the colours to the sixteen inks available on screen. The generator checks the pixels in all 576 frames after packing.

The [room plans](etapes.rb) specify platforms, ladders, patrols, treasures and exits in the same coordinates used by the [art generator](campagne.rb). The game stores the 19 additional rooms, mountain pass and ending as compressed pairs of colour indices. The [68000 loader](campagne.i) decodes a single scene into a reusable 32 KB buffer between rooms. No disk reads are needed during play.

The fixed-point solver draws on the Verlet approach in [DirtBike](https://github.com/habib256/pom2games/tree/main/games/dirtbike), with water immersion and relative drag in place of wheel contacts. The [sea course](chenal.i) and [art generator](chenal.rb) share the same wave positions. The [open sea code](large.i) reuses the hull solver, swaps the scenery in RAM and draws a second moving swell in front of the playable waves. The [storm generator](tempete.rb) checks the steepest slopes before packing the [storm artwork](art/origins.md). See the [physics and rendering notes](FLOTTAISON.md).

`make test-valbrume-ii` boots a disk copy in NeoST on ST and STE. It checks 40 ms stick taps, rapid reversals, sprint resets, jumps at the end of an attack, full sail after releasing Up, buffered jumps, dives, flight cues, surf chains over two complete crossings steered by a [closed-loop sailor](barreur.rb) with early and late trim, the order of the lessons, shark warnings, dodges and bites, obstacle motion, camera changes, the still frame, acceleration on a matching slope, drag, hull length at both scales, heave, pitch, equal route lengths, at least ten consecutive downhill landings off the lighthouse, two in the storm and ten on the approach to the island, low-speed coasting and re-entry, changing weather, rain controls, frame pacing, joystick and keyboard input, docking, walking, climbing, sprinting, ducking, guarding, attacking, all three ladders, the chest, shell collection, the locked and open gate, the beach shortcut, checkpoints, the mountain pass, replay, demo, menu and return to TOS. A [joystick replay](test_parcours.rb) also clears all twenty gates in order, starts the next chapter from the pass, checks the ending and tests both the low kick and the charged hammer against the same beetle after taking the mine shortcut. Ten focused tests then cover [counters, backsteps, queued attacks and combat cues](test_contre.rb), [ranks](test_rang.rb), [room rules](test_mecanismes.rb), [waves](test_vagues.rb), the [race to the gate](test_retour.rb), [hit impact](test_impact.rb), [enemy charges](test_reaction.rb), [beetle shells and Eira's signal](test_scarabee.rb), the [music](test_musique.rb) and the [key rooms](test_enigmes.rb). The [room tests](test_salles.rb) exercise ladder jumps and catches, fast descents, crouching at ledges, hazards, directional hints, recovery after a fall, rapid retries, records and all four challenge modes. A [handover test](test_passage.rb) goes from the last room to the tower, the reunion, the menu and TOS. It compares all of Bram's animation data after every switch and checks the pillar, ledges and mirrored frames after a fresh climb. A [pilot](montee/test.rb) climbs the whole tower with the joystick on ST and STE. It checks all four door transitions at 25 fps and compares the cached wall edges with a full redraw as snow falls against the rock. It also checks door jumps, careful steps, the two sides of the tower, lever hints, recovery, warning bars and buffered attacks. Set `MACHINES=st` or `ste` and `PARTIES=mer`, `pilote`, `tardif`, `commandes`, `libre`, `gestes` or `terre` to run part of `test.rb`. See the [repository requirements](../../README.md#run-and-test) for emulator binaries and ROMs.

Run `PARTIES=commandes ruby test.rb` in this folder to check steering, charging a second jump in the air and returning to the title with the stick held. Use `PARTIES=libre ruby test.rb` for the whole crossing with direct controls. It checks changes of direction on screen, jumps with the arrow keys, Space and the joystick button, then reacts to the charge and release cues with a 200 ms delay. It compares each result with the same coin arc, reef, wreck or shark without jumping. It also checks that a diagonal cannot engage Surf, the two wave layers keep rolling the same way when backing up, and a charged launch at a white crest clears the following wave.

After building, run `ruby banc_mer.rb` in this folder with Pack68’s `probe` installed. It checks all 32 boat poses at nine horizontal positions, the foreground, the sky and both HUD pages against a reference image and reports 68000 cycles.

To check frame pacing in every room, run `CADENCE=1 ruby test_rang.rb` in this folder after building the disk. It adds 384 PAL refreshes of movement and combat in each room and checks that every complete frame lasts two refreshes. The regular test also checks pause and retry in all 20 rooms. For a separate check of Bram’s sprites, run `ruby banc_bram.rb` with the Pack68 probe installed.
