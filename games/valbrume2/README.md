# Valbrume II · Beyond the Seas

Bram leaves the lighthouse in **I · The Beacon**. At the first bolt of lightning, he faces a wall of water. The camera pulls back threefold for **II · The Open Sea**, then returns to the original view as the storm clears off **Coral Cove**. Cross ten coastal stages, take the mountain pass and clear ten dwarven mine chambers. The last gate opens on **The Heart of the Mountain**, a tower that turns as Bram climbs it. Ice, then snow, takes over floor by floor. The reunion takes place at the summit, in the snow.

The game has three parts: **the sea**, **the platform rooms** and **the climb**.

The crossing lasts about four minutes at full sail and closer to five or six while you are learning. It has three equal legs of 20,480 distance units each, split into ten short lessons. Two white marks divide the gold line into thirds for the lighthouse, the storm and the approach to the island. Your speed determines how long each leg takes.

**Press 2** at the title or during the demo to land at Coral Cove. **Press 3** to enter the mines at the Pithead. Pick **Climb** on the menu to go straight to the tower. With a joystick, move right from **Set Sail** to reach the other entries, then press fire. The main adventure still starts at sea.

From the repository root, run `make run-valbrume-ii` to play in NeoST. `make valbrume-ii` builds `games/valbrume2/out/Beyond.st` independently of the original campaign. Use a copy of the disk on a colour PAL ST or STE with 1 MiB. Build dependencies are VASM, Ruby, a host C compiler, Node.js, ImageMagick 7, mtools and [Pack68](../../sdk/tools/pack68/UTILISATION.md). Set `PACK68_HOME` if it is not in `~/.cache/pack68`.

## Controls

| Input | Action |
| --- | --- |
| Left / right on the menu | Choose **Set Sail**, **Coral Cove**, **Climb**, **Demo** or, once a room has been reached, **Continue**. Release the direction between choices. |
| Fire, Ctrl or Space | Confirm the selection, take over from the demo, enter the mines from the pass or return to the menu after the ending. |
| 2 / 3 at the title, in the demo or at the overlook | Start the coast / enter the mines. |
| Hold fire, Space or Return at sea | Catch more wind. Release to coast. |
| Joystick at sea | Hold fire and tap Up to set full sail, then tap Up again before each white crest to jump. Keep fire pressed while you steer. Release fire to drop sail. |
| Keyboard at sea | Same rule: hold Space or Return, tap Up for full sail and tap it again before each jump. Release Space or Return to drop sail. |
| Down in flight | Dive to land sooner. Keep fire held to gain speed during the dive. |
| Left / right at sea | Shift weight aft / forward. Lean back as the bow digs in, then ease forward over the crest. |
| R at sea | Toggle rain, lightning and thunder. The sea route stays the same. |
| Left / right on land | Walk or steer in the air. Tap twice and hold to sprint. |
| Up or Space | Jump. Use Space to jump at the foot of a ladder. |
| Up / down at a ladder | Climb or descend. Release to stop on a rung. |
| Down | Crouch. Add left or right to move low. In the air, drop faster. |
| Fire or Ctrl on land | Tap to swing the hammer. Hold at neutral, then release for a charged smash. |
| Up + fire / down + fire | Uppercut / low kick. Hold Down and tap Fire to strike at ankle height. |
| Forward + fire | Thrust with the dagger. Press fire during a sprint to lead with the shoulder. |
| Fire in the air | Dive with the hammer. |
| Hold fire, then push left or right | Raise the shield on that side, as in the first Valbrume. It stops everything from the front. Back + fire and Shift raise it at once. Let go within 0.12 seconds of back + fire for a backhand. |
| Fire three times | Hammer, backhand, overhead smash. |
| Hold Return on land | Choose a gesture with left / right, then release to perform it. |
| Esc | Return to the menu. Press again to quit to TOS. |

**To jump from wave to wave**, hold fire and tap Up as the boat climbs towards a white plume. Each tap is good for one jump and stays armed for 0.9 seconds, so you can press a little early, even before you land. Holding Up only counts once. Without a tap the boat rides over the crest and meets whatever waits in the trough. The turquoise line under **UP+FIRE JUMP** shows that full sail is still active. A white plume marks each takeoff. Aim for the turquoise streaks on the far side of the very next crest. Follow the slope downhill to build speed for the next pair. For shorter hops, release fire and press it again with the stick centred.

**Control the flight.** Near the top of the jump, push right and hold it through the splash. Centre the stick as the spray rises. At full sail the bow settles into a forward lean, with a shallower angle in calmer water. Push left to lift the bow. Watch the little bar under **L/R TRIM** for your weight shift. The gold chevrons by the bow suggest a direction and disappear when you follow it.

**Read the waves.** A curling white lip marks each launch. A short, low jump and a long leap follow one another along the coast. In the storm, the second wave lifts you above the deepest trough. The third landing comes sooner. When the chevrons point down, tap Down near the top of the jump, then hold right to meet the slope. A longer dive brings the boat down earlier. Keep fire pressed throughout. On the fourth jump, keep the sail up to cross the widest gap. Look for arcs of five coins along the coast and three at sea.

**Match the slope.** Lean back on the climb, ease the bow forward on the descent and line up both ends of the hull for landing. Riding the slope adds speed, especially downhill. Burying the bow costs twice as much speed as lifting it too high by the same angle. A fast, clean landing earns **PERFECT**, a burst of speed and gold streaks behind the boat. Take off near the crest and land cleanly on the downhill side of the very next wave to earn **SURF +2**. Each consecutive pair adds another coin to the bonus, up to **SURF +6**. The chime rises with the bonus. Missing a pair or hitting a hazard breaks the chain.

**The sea teaches one thing at a time.** Short tips at the top of the screen name each lesson.

| Leg | What you learn |
| --- | --- |
| The Beacon | Catch the wind on small waves, jump, then lean into the landing. Barrels come next, then reefs, then wrecks as the swell doubles in height. |
| The Open Sea | Surf waves up to twice the height of the mast and dive for the short landings. A calmer stretch halfway through lets you breathe before the biggest set. |
| Coral Cove | Leap over lone sharks, then packs mixed with barrels, wrecks and reefs. The water is clear for the final run to the pier. |

**Sharks swim towards you.** A growl and **SHARK!** warn you as the fin appears. It turns into open jaws as it closes in. Tap Up in time to sail over it for three extra coins. A bite costs five coins and half your speed.

Watch the wave wash over the reefs and shipwrecks. Jump over the exposed tips. A collision costs half your speed. Hitting a barrel at planing speed breaks it for three extra coins. A slower hit costs a quarter of your speed. The counter at the top left records gold for this crossing. The adventure continues even if you miss every coin.

The shower builds offshore and clears near the landing. Gusts and boat speed change the angle of the rain. If you are airborne at the first white mark, you finish the jump before the lightning cuts to an illustrated view from the deck. Seven further bolts light up the sea, with thunder following each flash. Press **R** at the title or at sea to turn off rain, flashes and thunder. The illustration and waves remain.

The gold line shows distance covered. The clock stops at the pier and reads seconds to the nearest lower tenth. Leaving the menu idle for 12 seconds starts a sailing demo using the same controls and physics. Take over with fire to start a fresh run.

**Going ashore is automatic.** Bram jumps out of the boat and lands on the sand. Use the same arrows or I/J/K/L and Ctrl as in the first Valbrume. The first key to the right of Tab also attacks. Walk right to the first ladder. Jump over a crab, bounce off its shell or knock it out of the way. In Coral Cove, getting caught sends Bram back to the last ladder he climbed. The chest stays open and Bram keeps any shells he collected.

**Jumping on land.** Tap Up while moving left or right to jump past a ladder. Push straight up at the foot of the ladder to climb. You can jump just after stepping off a platform or tap Up just before landing to spring straight into the next jump. Reverse the stick to brake quickly, even in mid-air. You can also tap Up as an attack ends to jump as soon as Bram finishes the move.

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

After Coral Cove, Bram starts each room with three hearts. Crabs and beetles take one on contact. Jump onto them from above or use the hammer. Losing the last heart or falling into a gap returns Bram to the start of the room or the last ladder he climbed. His hearts refill and the treasures already found in this room are safe.

**Watch the goblin archers on raised platforms.** They appear in Shipwreck, Windmills and Night Watch, then in Drowned City, Stone Kings, Great Forge and Deep Throne. Watch the bow draw back and the arrowhead flash. Crouch under the shot, jump over it or face the archer with your shield up. At close range a low kick works well. An archer who is hit falls off his platform and stays down until Bram leaves the room.

The coastal crabs use the original walk and pincer animations from Valbrume. Jump on the shell or strike before the claws reach Bram. The beetles live underground.

**Charge the hammer** by holding Fire or Ctrl without moving. After 0.2 seconds a bar appears above Bram. At 48 ticks (0.96 seconds), it flashes and a rising chime sounds. Release to strike. A full-power smash lunges forward up to 24 pixels. Bram stops at the edge of his platform.

**Up + Fire** throws an uppercut on the ground. If you have trouble pressing both together, start with fire and push up within 80 ms. For a high guard, let Bram start charging before you push up.

**Down + Fire** uses the sixteen-frame low kick from the first campaign. Press both together or tap Fire while crouching. The shorter eight-frame kick is still available in the gesture selector.

**Make every hit count.** A plain hit or a stomp knocks an enemy away for four seconds. A fully charged smash, or any hit on a flipped patrol, removes it until Bram leaves the room. Raise the shield just before contact for a precise parry. It flips a patrol onto its back for two seconds, and the next hit finishes it. Precise parries, knockouts and charged hits freeze the action for 80 ms, with a spark at the point of contact.

**Watch for the charge.** From Sea Arch onwards, crabs and beetles stop and raise their claws before rushing along the platform. The warning lasts from 0.8 seconds on the coast to 0.6 seconds in the last mines. Only one of them charges at a time. Jump, strike first or parry.

**Crabs and beetles need different answers.** Any blow works on a crab. In the mines, a beetle's shell turns aside hammer taps, uppercuts and dagger thrusts from the front. The beetle then turns away without hurting Bram, and **KICK LOW** appears at the bottom of the screen. Kick low, stomp, parry, use a full charge or strike from behind. Its belly is exposed while it rears up before a charge and while it catches its breath afterwards.

**Listen at the gates.** In the first Valbrume, Eira taps her bracelets three times to say she is there. The same three chimes answer Bram when the gates open at Kingsgate, Stone Kings and Dragon Vault, with a star above the arch each time. They ring once more when the two are reunited at the summit.

**Springs and conveyor belts.** A spring throws Bram past his normal jump, up to the next floor. Five rooms have one: Twin Falls, Skull Rock, Kingsgate, Magma Vein and Dragon Vault. In the mines, chevrons on a platform show which way its belt runs. It carries Bram along when he stands still and speeds up or slows down his walk.

**Four rooms have their own rules.** Gusts push Bram in Windmills, with the windsock as a warning. Ice Bridge is slippery. A platform rises and falls in The Winch. Hot plates glow before they burn in Great Forge.

**Climb the Heart of the Mountain.** Bram stays in the middle of the screen while the tower turns around him. Push Up in front of a door to cross to the far side. Every door is a checkpoint. Three keys open the three locked doors. Pull the levers to swap the ember and quartz slabs, ride the lifts and wait out the gusts near the top. Cracked slabs fall shortly after Bram lands on them. The hammer, shield, low kick and key toss work as they do in the rooms.

**Win three waves in Deep Throne.** Each gem calls the next wave, and the gate opens after the last one. A flipped beetle must still be finished off.

**Race to the gate if you like.** Once the bars lift, a countdown offers 25 to 100 bonus points for a quick exit. Running out of time costs nothing.

**Ranks run from S to C.** They depend on time and hits taken. Precise counters can make up for up to two mistakes, but only a room without damage earns an S. **Continue** returns to the latest room with the running total. Progress and best score last until you quit to TOS. Nothing is written to the disk.

**Three original tunes follow Bram.** A rolling 6/8 shanty plays on the menu and at sea, a bright march along the coast and a slow, heavy tune in the mines. The mines theme recalls the ballad from the first Valbrume, which returns for the reunion with Eira. Music carries on while a room loads and falls silent for the storm illustration. Coins, impacts and combat sounds always take priority.

The gesture selector comes from the original practice room. It plays extra animations such as mining, drinking, lifting, lighting a torch and saluting in place. These gestures do not add items or new objectives to the beach.

## Implementation and tests

The disk holds a small [launcher](lanceur.s) and two programs: the sea with the rooms, and [the climb](montee/MONTEE.md). They share one copy of Bram's frames on disk. The launcher passes the score from one to the other.

The game uses the NeoSTGames SDK. [The coastal artwork](art/README.md) is bundled for offline builds. [The scenery generator](crique.rb) assembles the background, docks, ladders and carved gate, then converts the result to four ST bitplanes. The game updates the waterfall, surf, torches, chest and rising portcullis in small regions of the screen. [Bram's bank](bram.rb) is built from the same 64 × 48 frames as [Valbrume](../valbrume/salle/banques.rb), including local frame edits. It adds the free jump from the motion atlas. Bram climbs ladders [with his back to the player](echelle.js), hand over hand, on the skeleton used by the hybrid animations. The shore palette maps the colours to the sixteen inks available on screen. The generator checks the pixels in all 576 frames after packing.

The [room plans](etapes.rb) specify platforms, ladders, patrols, treasures and exits in the same coordinates used by the [art generator](campagne.rb). The game stores the 19 additional rooms, mountain pass and ending as compressed pairs of colour indices. The [68000 loader](campagne.i) decodes a single scene into a reusable 32 KB buffer between rooms. No disk reads are needed during play.

The fixed-point solver draws on the Verlet approach in [DirtBike](https://github.com/habib256/pom2games/tree/main/games/dirtbike), with water immersion and relative drag in place of wheel contacts. The [sea course](chenal.i) and [art generator](chenal.rb) share the same wave positions. The [open sea code](large.i) reuses the hull solver, swaps the scenery in RAM and draws a second moving swell in front of the playable waves. The [storm generator](tempete.rb) checks the steepest slopes before packing the [storm artwork](art/origins.md). See the [physics and rendering notes](FLOTTAISON.md).

`make test-valbrume-ii` boots a disk copy in NeoST on ST and STE. It checks 40 ms stick taps, rapid reversals, sprint resets, jumps at the end of an attack, full sail after releasing Up, buffered jumps, dives, flight cues, surf chains over two complete crossings steered by a [closed-loop sailor](barreur.rb) with early and late trim, the order of the lessons, shark warnings, dodges and bites, obstacle motion, camera changes, the still frame, acceleration on a matching slope, drag, hull length at both scales, heave, pitch, equal route lengths, at least ten consecutive downhill landings off the lighthouse, two in the storm and ten on the approach to the island, low-speed coasting and re-entry, changing weather, rain controls, frame pacing, joystick and keyboard input, docking, walking, climbing, sprinting, ducking, guarding, attacking, all three ladders, the chest, shell collection, the locked and open gate, the beach shortcut, checkpoints, the mountain pass, replay, demo, menu and return to TOS. A [joystick replay](test_parcours.rb) also clears all twenty gates in order, starts the next chapter from the pass, checks the ending and tests both the low kick and the charged hammer against the same beetle after taking the mine shortcut. Ten focused tests then cover [counters](test_contre.rb), [ranks](test_rang.rb), [room rules](test_mecanismes.rb), [waves](test_vagues.rb), the [race to the gate](test_retour.rb), [hit impact](test_impact.rb), [enemy charges](test_reaction.rb), [beetle shells and Eira's signal](test_scarabee.rb), the [music](test_musique.rb) and the [key rooms](test_enigmes.rb). A [handover test](test_passage.rb) goes from the last room to the tower, the reunion, the menu and TOS. A [pilot](montee/test.rb) climbs the whole tower with the joystick on ST and STE. Set `MACHINES=st` or `ste` and `PARTIES=mer`, `pilote`, `tardif`, `gestes` or `terre` to run part of `test.rb`. See the [repository requirements](../../README.md#run-and-test) for emulator binaries and ROMs.
