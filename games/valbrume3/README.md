# Valbrume III · The Long Descent (prototype)

Bram rides his shield down the far side of the mountain with an avalanche behind him. This playable prototype for a colour PAL ST or STE with 1 MiB has a 50-level campaign and ten short lessons. Ski through 18 alpine landscapes, ride seven mounts, cross rope bridges and link flips and tricks.

To try the frost dragon straight away, press **Left** once at the title, release it and press **Fire**. Hold Fire to climb, release it to glide and hold Down to dive.

To start on any of the 50 slopes, press **Down** or **K** at the main title. Choose a level with **Left / Right** or **J / L**. Press **Fire** for a scored run or **Up** / **I** for a quiet **Scenic** descent.

From the repository root, `make run-valbrume-iii` builds and plays the disk in NeoST. `make test-valbrume-iii` runs the emulated descents. Use `LONG=1 make test-valbrume-iii` to play the first four levels in full, jumping at the cues. Use `MACHINES=ste ENDURANCE=1 make test-valbrume-iii` for two hours of simulated play on the STE, or set `MACHINES=st` for the ST. The automated skier reads obstacle positions from the emulator and sends only joystick inputs. It uses spare lives and starts a new run at the end of a game. The build needs VASM, Ruby, a C99 host compiler (`HOSTCC`, default `cc`), Node.js, ImageMagick 7 and mtools.

The SDK caches the tracks, landscapes, banners, font, music and sprites
independently. Changing `BRAM` rebuilds the sprites. The bank and program
are assembled on each build. Use `make FORCE=1 valbrume-iii` to regenerate
all six sets.

## Controls

Bram waits at the top until you start. In NeoST, give the game window focus and press **Fire**, **I**, **Up**, **Return** or **Space**. The first screen is the full descent. Left and Right at the title select short lessons.

Use either joystick port, the arrow keys or **I J K L**. Any of **A Z Q S W X** or **Return** acts as Fire. The same key block works on AZERTY and QWERTY. Hold **H** at the title for the controls and **IJKL FIRE** indicators. Release H to hide them. A quick tap of Fire jumps. Hold it for an assisted flip.

For a first run, leave the stick centred to feel how the slope affects speed. Try **J** to brake, release it on a downhill stretch, then hold **K** to tuck. **L** pushes forward. Tap **I** to hop. In the air, a fresh press of **I** starts a trick.

| Input | Action |
| --- | --- |
| Left or Right at the title | Cycle between the campaign and ten practice courses. Press Fire to start |
| Down at the main title | Open Free Ski. Press Down again to go back |
| Left or Right in Free Ski selection | Choose the starting level. Hold to scroll through the list. Fire starts a scored run |
| Up (I) in Free Ski selection | Start Scenic mode. Release Up before using it again to jump |
| Fire | Start or jump. At the results, continue the level with a spare life or start a new mountain after GAME OVER or ALL CLEAR. A press up to about 0.18 seconds before landing queues the next jump. After a hard landing the shield absorbs the impact for two steps before takeoff |
| Up (I) on the snow | Jump without holding Fire |
| P | Pause and check your goals. In Scenic mode, see the current landscape and level. Press P or Fire to resume |
| Left + Fire at campaign results | Reset to level 1 on the same mountain with three lives and the same goals |
| Right + Fire at campaign results | Return to the title to choose a practice course |
| Hold Fire in the air | One assisted backflip if there is room. Press again on the next jump to rearm it. A gold spark marks the moment to let go. Bram levels out even if you keep holding |
| Tap Down twice on the ground or press Space | Super speed after landing three flips |
| Left or Right on the snow | Brake or push. Holding the direction across a bump keeps the board steady |
| Left in the air (J) | Backflip. Release and Bram levels out by himself |
| Right in the air (L) | Frontflip |
| Down in the air | Shield grab, dwarf throne, hammer whirl, in turn at each push |
| Down just before landing | On a PERFECT, gain a burst of speed and 75 points times the tier |
| Up in the air | Superdwarf, handstand, spread eagle. They pay more. Release Up before landing in any of these poses or Bram crashes. Watch for RELEASE UP |
| Landing | Match the slope. Bram slows down around 20 degrees off. A manual rotation that lands at an angle of 58 degrees or more causes a crash in level 1. Each level tightens the angle by about 1.4 degrees until it reaches 36 degrees at level 16. Tap Fire to get up |
| Down on the snow | Tuck to open chests on the snow. Speed builds up while you hold it, and the next jump goes higher |
| Tap Fire after a crash | Press when the marker reaches gold for a QUICK RISE. Earlier or later taps still shorten the fall |
| Hold Fire on the raven | Climb. Release to glide |
| Fire again in the air on the wolf | Double jump |
| Tap Down when a giant comes alongside | Ride the visitor. Release Down first if you are already tucking |
| Fire or Up on the frost dragon | Climb. Release to glide or hold Down to dive |
| Fire twice in the air on the snow hare | Add two more jumps before landing |
| Escape | Return to the desktop |

A fresh press of Left or Right in the air takes manual control for the rest of the jump, including multiple turns. A gold spark on each manual turn shows when to release the stick and let the board level out. You still need enough height to finish the turn. Landing parallel to the slope is a PERFECT and gives speed.

### Linking tricks

Tap Fire to jump. In the air, hold **Up** until the trick name turns gold, then switch to **Down** and hold it until you see **LINK**. Land on the shield to collect the bonus. You can also start with Down and finish with Up, as long as you release Up before touching the snow.

- White dots show how long you have held the current pose. A gold check marks a pose after 0.24 seconds. RELEASE UP appears when a high pose qualifies, or sooner if the snow is already close.
- One high and one low pose in a single jump earn one extra combo step up to X9 and 150 points times the resulting combo and tier. The bonus pays once per jump. Two poses from the same direction still earn their individual points.
- Once a pose qualifies, the combo timer waits for the landing. A crash loses the chain and the unclaimed tricks. Taking a mount in midair ends the shield trick attempt.
- The landing readout shows the actual landing points, including flips, tricks and landing bonuses. LINK marks the extra bonus. REPEAT flags a reduced move value.

For a **PERFECT PUSH**, press Down as Bram descends, within the last 0.24 seconds of a jump, and hold it through a perfect landing. Only the first tap during the descent counts. Bram starts the next stretch in a full tuck. This works on the shield, without a mount.

**P** freezes the descent, including the avalanche, boost, combo timer and music. The pause panel shows your full score, distance, session best, rune target and progress towards the three goals. Resume with P or Fire. A Fire press used to resume does not queue a jump.

## Free Ski

Press **Down** on the campaign title to see the last level you reached this session. The selector shows the starting level, landscape and terrain. Stop scrolling for a moment to see the opening view behind the menu. The [first 14 levels](art/README.md) show all 14 starting views. From level 1, tap **Left** to wrap to level 50. Tap **Down** again to return to the title for a full campaign.

Free Ski starts a new run at the selected level with three lives, full hearts and a fresh score. The slope starts gently, then uses that level's terrain, avalanche and obstacle spacing. The rest of the mountain follows in order. A spare life returns you to the start of the current level. **Left + Fire** at the results restarts from the level you originally selected. To leave early, press **P**, then **Left + Fire**.

Each starting level has its own best score and distance for the session. These records and the distance pennant are separate from the full campaign. The game keeps them in RAM. After quitting, you can select the same starting level again, with a new course and score.

### Scenic

Press **Up** or **I** in Free Ski to ski from the chosen level through level 50. Try level 2 for the glacier, ice arch and cornices. You can let gravity carry you, brake, tuck, jump and turn in the air. Bram rights himself after a bad landing. The only objects on the snow are occasional trees and ice formations. The avalanche, obstacles, mounts, collectibles and status bar are absent. You keep all your lives. The level clock, changes of light and mountain passes follow the regular route.

Press **P** to see where you are. **P** or **Fire** resumes the descent. **Left + Fire** while paused returns to the title. Finishing level 50 takes you back to the Free Ski selector. Scenic runs leave campaign progress and personal bests untouched.

To browse the scenery without the foreground slope, run `ruby games/valbrume3/atlas.rb` from the repository root after building the disk. Open `games/valbrume3/out/atlas.html` in a browser. Drag **Descent** to see how the light changes over 108 seconds. The three thumbnails jump to the start, second slope and pass. Use the level selector to compare different routes at the same point in the descent. The atlas reads the ST bitplanes and lighting tables and works offline.

## Practice

Press **Right** at the title for the first lesson or **Left** for the last. Each lesson runs for 400 metres on a fixed course. The top right shows goal progress and metres remaining. Crashes still cost speed and break combos. You can always get up again, with no heart loss or avalanche to end your attempt.

| Course | Goal | How to do it |
| --- | --- | --- |
| 1 | Land two flips | Hold Fire through a jump. Release, then press and hold again for the second jump |
| 2 | Open two chests | Stay on the snow and hold Down under the crowns. There are three chances |
| 3 | Clear both rocks | Tap Fire at each JUMP cue. Leave time to land between the rocks |
| 4 | Ride a cable | Tap Fire at JUMP, land on the wire and ride it to the end. There are two cables |
| 5 | Fly through the crown | Stay on the snow to catch the raven. Hold Fire briefly to climb, then let go and glide through the crown |
| 6 | Ride the high platform | Catch the wolf, jump at the cue, then press Fire again in the air. Land on the platform and ride to its end |
| 7 | Link two tricks | Tap Fire, hold Up in the air until gold, switch to Down until gold, then land |
| 8 | Smash two rocks | Stay on the snow and ride the polar bear through both markers |
| 9 | Triple hop | Jump on the snow hare, then tap Fire two more times in the air, leaving a short gap between taps |
| 10 | Fly high | Hold Fire on the frost dragon until HIGH FLIGHT. Keep flying above the treetops for a full second to earn it |

Courses 8 to 10 start in the saddle. From the campaign at the title, press **Left** three times for the bear, twice for the hare or once for the dragon, then press **Fire**.

Once the goal is complete, keep scoring until the finish. A check mark at the title shows which lessons you have cleared. Each lesson keeps the best score from successful attempts this session. Practice leaves the campaign records and goal rotation unchanged.

At the practice results, **Fire** retries the same course, **Right + Fire** moves to the next one and **Left + Fire** returns to the title. During a lesson, press **P** to review the instructions. From pause, use **Right + Fire** to restart or **Left + Fire** to leave.

## Campaign, lives and hearts

Bram has **three lives** for the campaign. The number beside the gold helmet includes the current life. Each life starts with **three hearts**. Empty hearts turn violet and the last heart flashes.

- When the last half heart goes, OUT OF HEARTS appears and the avalanche takes one life. From level 2 the avalanche can also catch a slow skier with hearts left.
- With lives left, press **Fire** at the results to restart the current level with full hearts and two seconds of protection. The game restores the terrain, score, distance and goals from the start of the level. This checkpoint lasts only in memory.
- Losing the third life ends the run with **GAME OVER**. Finish level 50 to see **ALL CLEAR**. Fire then starts a new mountain.

Bram starts at rest. The first 15 seconds are free of damaging obstacles. The first slope has gentle rollers, with a small takeoff possible after 30 seconds. Each level gives you **96 seconds on the main slope** followed by **12 seconds at a high pass**. The clock stops during a pause. A clean run through all 50 levels takes at least 90 minutes. Speed lets you cover more ground and earn more points.

At 48 seconds a thin mist reveals the second side of the mountain. Each of the 50 routes pairs two different views, and no pair repeats even in reverse. Four high passes finish the routes. In level 2, for example, the glacier gives way to an ice arch and then a ridge of snow cornices. Level 6 leads past a granite dome into a canyon and ends among spires.

The game builds each course from track segments. The first four levels schedule 3, 4, 5 and 6 isolated jumps respectively. The ram has a separate opening section in levels 2–4. When a scheduled obstacle follows a ramp, a stretch of even snow gives Bram room to land before the next jump. From level 5, the generator checks both time and distance before placing ordinary hazards. The minimum interval between placements decreases from 12 seconds at level 5 to 2 seconds at level 50. Paired jumps and mounted sections have their own spacing. Avalanche surges start weak and grow with each level. The tier number multiplies the points.

| Levels | Tier | What to learn |
| --- | --- | --- |
| 1 | 1 · First Snow | Jump two marked bushes, then a rock. Look for the red and white chevron |
| 2–4 | 2 · Jumps | Ride the ram through one wall in level 2, then two in levels 3 and 4. Practise a fast downhill, a short ramp and then steeper rollers |
| 5–9 | 3 · Rocks | Read the chevrons and rune arches. Practise paired jumps from level 7 |
| 10–15 | 4 · Beasts | Chain mounts and companions to protect the run |
| 16–23 | 5 · Ropes | Ride bridges and cables. Time jumps by sight from level 17 |
| 24–32 | 6 · Terraces | Control the landing angle on stepped terrain. Crashes hurt more |
| 33–42 | 7 · Ravines | Carry enough speed to climb the far side of the gap |
| 43–50 | 8 · Master | Combine jumps, mounted rides, ledges and ravines under the strongest avalanche surges |

The first fork in level 1 shows a hint once per run. At each fork, a chest sits directly below a gold crown. The small flag marks the approach. Hold **Down** on the snow to take the chest, recover up to one heart, gain speed and get 1.5 seconds of protection. Hold Fire to jump for the crown and earn 250 base points, six runes and a combo step up to X6. These choices repeat roughly every 300 to 500 metres.

Through level 16, **JUMP** appears roughly three quarters of a second before a marked obstacle. The warning distance grows with speed. The cue disappears on takeoff and stays off during protection, super speed and rides on the ram or yeti. From level 17, use the red and white chevrons and rune arches.

- Ski straight through fir trees, bare trees, snowdrifts and frosted branches. They are scenery and have no effect on speed or health.
- A marked obstacle knocks Bram down and breaks his combo. A bush costs half a heart, a rock or ice wall one, a cairn one and a half. The ram, yeti and super speed can break through them.
- A bad landing costs one heart, a head-first landing one and a half. From level 24 each crash costs half a heart more. From level 5 a skewed manual landing can cost half a heart even without a crash. Watch for LEVEL THE BOARD.
- A companion takes the hit first (ALLY SAVE), then the mount itself (MOUNT LOST). Both protect your hearts, current combo and clean distance. Opening a chest or reaching a new level restores up to one heart.

## Mounts and boost

On a mount, a short gold bar beside the level counts down the ride. Up to two red diamonds beside it show your companions. Each can take one hit. For the first four seconds of a regular ride, another animal joins as a companion while you keep your mount. After that, switching mounts lets the previous one follow you. The introductory ram lasts five seconds. Later regular rides last up to fourteen seconds.

Two giants come alongside on every level, starting their approach at **26 and 60 seconds**. The first pair is a polar bear and a frost dragon. The next level brings the dragon and a snow hare, then the hare and the bear. The sequence repeats. Look for **DOWN** and the animal's name above the slope. Tap **Down** or **K** while touching the snow to hop on. Keep skiing to let the visitor pass. Each giant stays for up to 15 seconds. Other mounts you meet during the ride join as companions.

- The **polar bear** smashes rocks, bushes, cairns and ice walls. Stay low and aim straight through them.
- The **frost dragon** follows the terrain at cruising height. Hold **Fire** or **I** to climb and **K** to dive. It descends automatically during the last two seconds.
- The **snow hare** can change your landing point twice in midair. Save a hop for the far side of a gap.

From level 10, each level features one of four rides. The ram breaks ice walls, the raven follows a winding trail of runes, the yeti ploughs through a row of rocks and the wolf can double jump onto a high wooden platform with a chest. All four appear in rotation.

Each landed flip adds a flame. When you see three flames, press Space or tap Down twice within 0.36 seconds on the ground. Super speed lasts six seconds, leaves a trail of fire, hurries the music and smashes obstacles.

Watch for snow blowing in from the left during a surge. The view shakes slightly when the front gets close. A PERFECT on a deliberate jump or trick can drive it back while Bram still has health. Marked obstacles are harmless during transitions into and out of a pass and for one second afterwards. Stay alert in the mist halfway down the slope. Obstacles and the avalanche remain active there.

## Getting back on the shield

After a fall, the banner shows what happened. Check the hearts in the top right. Follow the moving marker and press **Fire** when it enters the gold strip. FIRE NOW marks a window from 0.40 to just under 0.88 seconds after impact. A fresh press gets Bram up immediately with extra speed and two seconds free of avalanche surges. The recovery press never queues a jump.

Each tap outside the window still cuts 0.24 seconds off the fall. Bram also gets up on his own. A normal recovery gives him a short lead and at least one second without surges. Neither recovery refunds lost hearts or restores a broken combo. With no hearts left there is no recovery window.

From level 2, when the avalanche is close and Bram is losing ground, watch for **HOLD DOWN** to tuck, **PUSH RIGHT** for more speed or **DOWN TWICE** to use a charged boost. Jump cues take priority. On the results screen, hold Up for a tip on avoiding the same ending next time.

## Points, runes and goals

- Repeated assisted flips and simple tricks build up to X3. Vary tricks, land a deliberate jump or pose with a PERFECT, or take the crown to reach X6. Manual flips, double flips and CLOSE CALL passes over an obstacle can raise the combo to X9.
- A simpler move keeps an existing higher multiplier. The gold line below it counts down three seconds. Runes and chests refresh the timer. A crash ends the combo.
- Repeating a move in a combo earns half its base points the second time and a quarter thereafter. Switching moves restores full value. A PERFECT after a trick or flip adds 100 points times the combo and tier.
- Reaching a rune goal pays a bonus and pushes the avalanche back. The next goal asks for more. Eight runes in a row pay a bonus and a push.
- High passes between slopes hold the most runes and chests.

Each run has three extra goals. Press **P** to see all three and track your progress. A short **GOAL CLEAR** confirms each success during play. Clearing one pays 500 points times the current tier. The results keep the mountain visible. The top strip shows the remaining lives or final result, points and distance. The score uses K for thousands and M for millions when space runs out in play. Pause for the exact score, rune total and next target. The bottom strip shows the controls. Hold **Up** or **I** to see your personal bests, flips, perfect landings, mounts, best combo, completed goals and a tip. Release to hide the details. This also works for all ten practice courses. A pennant with a gold trophy marks your best distance this session. After GAME OVER or ALL CLEAR, press **Fire** for a new course and the next of four goal sets. Press **Left + Fire** to repeat the previous course and goals from the start. Press **D** at the title to watch a one-minute demo. Fire starts a run from the demo.

## Bram's animation

The disk uses **Givre** (B). To compare the three costumes after building the game, run `node games/valbrume3/squelette.js --apercu` from the repository root and open `games/valbrume3/out/bram.html`. Drag to scrub through a turn. **Pivot** shows the centre and **Skeleton** draws the joints. The page also includes three transparent PNG sheets, each with 24 frames of 40 × 40 pixels. The generator writes a side-by-side GIF and a separate Givre animation. These previews stay off the floppy. To try the other costumes in the game, use `BRAM=forge make valbrume-iii` or `BRAM=braise make valbrume-iii`.

The shield follows the slope on the snow. During a flip, the camera follows the centre of mass of the three Verlet points. The sprite turns around a fixed point at Bram's belt. The rig interpolates the arm, knee and hip targets before solving the limbs for each angle. All 24 angles use this same anchor, including the instant the shield passes through horizontal. Across one full turn the greatest distance from the pivot to the centre of the painted pixels fell from 7.14 pixels to 0.55 pixels with Givre.

## The view downhill

Each of the 50 levels pairs two different views for 48 seconds each, then crosses one of four high passes for 12 seconds. No pair repeats. The first run starts below the peaks, follows the larch valley and climbs above a sea of clouds. The glacier on level 2 opens under the same pink sky that lit the pass.

The peaks drift with distance. Sunlight follows the clock, warming the ridges at sunset and cooling the shadows through the blue hour. The cycle continues across level boundaries and stops when you pause. The Free Ski preview, a Scenic start and a checkpoint retry all use the same light as the campaign at that level.

## How it works

- [verlet.i](verlet.i) holds the physics. The shield and rider are three points and three rods, the scarf and the ropes are chains of points. New runs start with matching previous and current positions. Snow contact projects gravity along the slope. Drag grows with speed, a tuck reduces it and braking increases it. A small push helps a slow rider over flat or uphill ground. A bridge bends under the board and throws it back.
- The world is drawn at one third of its physical scale. During a descent the renderer aims for a new picture every two PAL frames (25 pictures per second). A heavy picture can take three frames. The next update runs one 20 ms physics step per elapsed frame, capped at three to avoid a burst of movement after loading a landscape. Scoring and fades still update every three steps. The first part of the slope steepens gradually from 1.5 to 5.4 world pixels per 16-pixel section.
- [pistes.rb](pistes.rb) defines the track and pass sections and the draw for each level. [piste.i](piste.i) chains them and keeps a minimum gap between obstacles. Snow particles have a separate random sequence. The terrain in each region depends on the seed and how far the rider gets before the next transition. The camera looks ten nodes ahead at speed. The record flag has its own slot so it cannot change the order of object contacts. Close calls use the interpolated clearance as Bram crosses the obstacle between two checks.
- [ecole.i](ecole.i) runs the practice courses. Each entry in [pistes.rb](pistes.rb) ties the track segments to a level, a gameplay counter, a target and the on-screen instructions. Each retry starts on the same physics step.
- The Free Ski selector in [ecole.i](ecole.i) reads names generated from the campaign table. The starting level selects a pair of 32-bit records. The current level controls terrain generation, checkpoints and animal visits.
- [acrobaties.i](acrobaties.i) records the six poses in the order they qualify. That order determines the multiplier on each pose and the last trick for the next repetition penalty. The displayed gain is the score change during landing, excluding distance and run goal bonuses.
- [secours.i](secours.i) times recovery from the impact using the physics clock. Tapping Fire changes the remaining fall time without moving the gold window. Pausing freezes both timers.
- [paysages.rb](paysages.rb) pairs the views and assigns a pass to each route. Changing the view halfway down leaves the terrain, avalanche and collision rules untouched.
- [fond.rb](fond.rb) compresses each looping panorama as one image of 158 rows of 160 bytes. It splits the stream at token boundaries so the 68000 writes at most 1,280 bytes per picture. Each block can refer to pixels already unpacked in the same view. If a single token would exceed this budget, the generator packs the remaining rows in independent blocks. The raster draws the top 30 sky rows. The renderer reads five aligned columns at once.
- [vues.i](vues.i) shares three 25,280-byte buffers between all 18 views. The 68000 shifts the current panorama into the second buffer one row at a time, advancing one pixel for every 32 screen pixels of travel when time permits. It unpacks the next view into the third buffer one strip per picture. Only complete views appear on screen. At the results it prepares the starting view for a retry.
- [rendu.i](rendu.i) draws the snow from the bottom up when the whole edge fits on screen. The surface and the three shadows share one 16-bit mask per row. Columns cut by the top or bottom of the screen use separate clipping for each layer.
- [squelette.js](squelette.js) animates painted cut-out parts with the [SDK rig](../../sdk/tools/rig/engine.js) and bakes 389 poses. Each 16-pixel column stores only the rows between its first and last painted pixels. Bram, the scenery and the avalanche share this format.
- [geants.js](geants.js) builds the three giants, with six strides or wing beats at three angles and seven riderless poses per species. The saddle carries Bram and his scarf through the same rotation. The `--apercu` command also writes `out/geants.gif`. [geants.i](geants.i) schedules the encounters and steers the dragon by adjusting vertical acceleration from the height above the slope and its rate of change.
- [glisse.s](glisse.s) keeps short button presses from both joystick ports between pictures. If a joystick packet is already arriving at input time, interrupts stay enabled for a bounded wait of about one byte. Short taps on P and Space are also latched.
- The two screen pages keep separate copies of the last values drawn on the status bar. Only changes require a redraw. Starting a run or restoring a checkpoint invalidates both copies.
- [encres.rb](encres.rb) precomputes a 48-step loop for each of four landscape palettes. Each step lasts four seconds. A level advances the loop by 27 steps, giving 16 distinct starting times. The 68000 reads one starting byte per route. The palette bank still occupies 12,288 bytes.
- [air.rb](air.rb) writes the two original tunes, 96 seconds for the slopes and 13 for the passes, as YM registers played at 50 Hz from the VBL. Sound effects only borrow the third voice.

The [source paintings](art/README.md) were generated with OpenAI ImageGen. [bram.js](bram.js) adds indexed pixel art for the costumes, faces and shields.

## Measured in NeoST

The descent targets 25 pictures per second on a PAL ST or STE with 1 MiB. The title and results stay at three frames per picture. The standard tests check that at least 95% of the pictures in each measured descent take two PAL frames and that the physics clock stays within three steps of elapsed time. The tests check the transitions on all 50 levels by moving the clock to just before each one. They compare the unpacked views with the original bitplanes and check the first pixel shift. These measurements come from NeoST. Testing on physical hardware is still needed.

With the first Scenic build, 13,415 of 13,437 pictures on ST and 13,285 of 13,311 on STE took two PAL frames across the standard skiing, stunt and demo sequences. The rest took three. Both machines averaged 24.98 pictures per second. Both neutral and full-tuck runs reached level 2 within two PAL frames of 108 seconds.

With continuous lighting, an uninterrupted Scenic run from level 1 rendered 2,800 pictures in 5,600 PAL frames on each machine. Both reached level 2 after 107.98 seconds. The 50-level test also checks the active palette on both slopes and at every pass.

In a separate level 1 run with the Giants build, both machines rendered all 374 pictures on the polar bear and all 374 on the dragon in two PAL frames each. From the title snapshot used by [test.rb](test.rb), the joystick sent Fire on frames 20–23, Down on 1460–1469 and 3145–3152, then Fire on 3160–3799. Both rides ended with Bram back on his shield.

The build splits high and low bytes into separate streams before compression and reassembles them at startup. The Givre build saved 115,984 bytes of RAM by storing only painted column spans, removing panorama padding and simplifying the drawing routines. The three giants and their lessons add 121,496 bytes of RAM and 40,877 bytes on disk.

| Bytes | Original | First renderer | Renderer and loader | Small banners | Givre | Giants |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Code, data and BSS | 963,848 | 867,750 | 868,028 | 857,246 | 741,262 | 862,758 |
| SNOW.PRG on disk | 377,657 | 368,784 | 324,083 | 314,338 | 310,578 | 351,455 |
| Unpacked bank | 521,174 | 486,102 | 486,102 | 475,470 | 388,016 | 507,820 |
| Packed bank | 249,504 | 249,080 | 204,098 | 194,510 | 188,970 | 228,078 |
| Snow edge masks | 16,382 | 8,318 | 8,318 | 8,318 | 8,318 | 8,318 |

The first alpine build used two shared buffers and kept eight uncompressed views in RAM. The 18-view builds keep the panoramas compressed in memory and use a third buffer to prepare the next view. Skiing and level changes need no disk reads.

The compressed build puts 83,316 bytes of track, lighting, interface, physics and sound data in the startup bank with the sprites. Sharing each panorama's compression dictionary across blocks saves another 24,718 bytes. The two changes save 87,402 bytes on disk and 24,722 bytes of RAM.

| Bytes | Free Ski | 8 views | First 18 views | Compressed | Scenic |
| --- | ---: | ---: | ---: | ---: | ---: |
| Code, data and BSS | 865,110 | 847,872 | 880,404 | 855,682 | 856,450 |
| SNOW.PRG on disk | 353,444 | 345,877 | 476,122 | 388,720 | 389,511 |
| Unpacked bank | 507,820 | 592,420 | 390,180 | 473,496 | 473,496 |
| Packed bank | 228,078 | 221,194 | 141,896 | 162,856 | 162,856 |
| Separate panorama streams | — | — | 205,652 | 180,934 | 180,934 |
| Panorama work buffers | 151,680 | 50,560 | 75,840 | 75,840 | 75,840 |

The [boot benchmark](../../sdk/benchmarks/boot.rb) uses normal floppy timing and checks all 473,496 unpacked bytes in memory. With the same 18 views, compression cut time to install the vertical blank handler from 48.46 to 41.14 seconds on ST and from 58.50 to 51.08 seconds on STE. The first Scenic build measured 40.96 seconds on ST and 50.96 seconds on STE.

Continuous lighting adds 88 bytes of RAM (856,538 total) and 706 bytes to SNOW.PRG (390,217 total). The packed bank occupies 163,472 bytes. Boot took 41.00 seconds on ST and 51.00 seconds on STE. The disk has 337,920 bytes free.

Run `CYCLES=1 make test-valbrume-iii` to measure the current build. Each sample covers 24 complete pictures from input polling through drawing, including interrupt time and excluding the final wait for display. The table shows 68000 cycles on the emulated ST.

| Scene | First 18 views mean / peak | Compressed mean / peak | Scenic mean / peak | Continuous light mean / peak |
| --- | ---: | ---: | ---: | ---: |
| Skiing | 251,123 / 258,736 | 251,132 / 258,740 | 251,346 / 258,952 | 251,389 / 259,012 |
| Jump | 247,736 / 259,368 | 247,737 / 259,372 | 247,968 / 259,580 | 248,004 / 259,664 |
| Demo | 255,246 / 265,876 | 255,237 / 265,868 | 255,450 / 266,100 | 255,450 / 266,112 |

The raster can still shift the left edge of a sky band by a few pixels depending on when the interrupt runs.

The tests also check that the first 160 PAL frames after a game over in the lake region advance the new run by at least 154 physics steps on both machines.
