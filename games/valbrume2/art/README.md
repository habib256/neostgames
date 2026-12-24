# Fjord, open sea, coast, mountain pass and dwarven mines

The source images are original artwork generated for Valbrume II with OpenAI ImageGen. They stay in the repository so the game can be built offline with ImageMagick 7. Only the indexed ST data goes on the disk.

## Art briefs

- [The fjord](fjord.png) frames an open stretch of sea between a castle with a waterfall and a lighthouse. Sunset falls on the mountains. The quiet upper sky leaves space for the title and the lantern aligns with its animated halo.
- [Bram facing the storm](furie.png) shows the first strike from the deck. [The storm sky](large.png) frames the sailing level. The game draws lightning, rain, spray and the moving swells at runtime. See the [two art briefs](origins.md).
- [Coral Cove](crique.png) shows a tropical lagoon at sunset, a distant city in the clouds, palms, a waterfall and a dwarven king carved into a headland. The second composition moves the king lower on the cliff, keeping his face visible between the pier and the high gate.
- [Platforms](passerelles.png) is a transparent sheet of grass and rock shelves, a timber pier, carved lintels, a log raft, a ladder, a torchlit archway and foliage. Each was designed in side view with room for a level walking surface.
- [The pass](col.png) shows an empty foreground ledge above a valley and a winding road leading to a mountain stronghold. The setting sun, cloud banks and carved profile continue the view from the cove.
- [The nineteen rooms](SALLES.md) after Coral Cove each have a full-frame painting in `salles/`. They replace the panels of the two sheets below, which served as composition references.
- [Coast](littoral.png) is a three-by-three sheet of side views with an open foreground for the platforms. The journey passes a stone arch, a shipwreck, jungle waterfalls, a whale skeleton, windmills and a skull-shaped cliff. The lighthouse, aurora and mountain gate mark the last stretch.
- [Dwarven mines](souterrains.png) sets ten chambers in two columns and five rows. Torchlight and the glow of quartz, magma and mushrooms distinguish the mine entrance, winch, flooded city, stone kings, forge, dragon bones and throne.

- The climb has three paintings in [montee/art](../montee/art), also generated with OpenAI ImageGen: [the shaft](../montee/art/puits.png), which rises from the forge through a crystal cave to snow-covered stone kings, [the pillar's carved stone](../montee/art/pilier.png) and [dawn at the summit](../montee/art/aube.png). The ledges are [drawn in code](../montee/dalles.rb) and lit at load time. The snow on the pillar is [computed](../montee/neige.rb).

## Repainted panoramas

The fjord, storm sky, cove and pass were repainted with OpenAI ImageGen as edits of the earlier paintings. Every landmark, the horizon and the water line kept their positions because the game animates over them. The shared brief asked for crisp gouache, three or four separated depth planes, a precise rim light, about eleven flat hues and calm areas behind the characters. Each subject was described as follows.

- Fjord: a gothic castle with lit windows above a two-step waterfall, lilac peaks, a low golden sun with its glittering path, a pagoda-roofed lighthouse and an empty indigo sky for the title.
- Storm sky: a turning shelf of indigo and violet thunderclouds with silver edges, veils of rain and a thin break of gold on the right.
- Coral Cove: banana leaves and vines, a shining city in the clouds, jungle terraces, a turquoise waterfall and the crowned dwarven king in the headland.
- The pass: the colossal king carved in the snowy mountain, a lit fortress gate, a golden road on arches, a sea of clouds and a pale sun.

## Conversion

[The landscape converter](../paysage.rb) crops each panel before filtering, then maps the colours to a dedicated sixteen-ink palette. It applies a light ordered pattern in the fjord, cove and pass. The original black ink stays available for the foreground. [The cove generator](../crique.rb) crops the individual platform pieces. It reserves dark inks for the foreground, draws the shore, rigging and wooden supports, and positions the layers from the [collision layout](../plage.rb). The boat comes from the same model used at sea. Bram and the moving creatures are drawn separately at runtime.

The chest and iron gate are drawn in indexed colours. Their closed versions are part of the background. The game draws the open lid after a hit and raises the bars once the third shell has been collected.

In Coral Cove, the camera reveals 173 rows of the 261-row landscape. The surf, falling water, fire bowls and distant mine lights use small animated patches. Keep their positions aligned with the copies in [plage.i](../plage.i) when changing a source illustration.

[The campaign generator](../campagne.rb) samples each room painting at 320 × 173 in the inks chosen by [encres.rb](../encres.rb), blends neighbouring inks with a one-pixel checkerboard in soft gradients, removes isolated background speckles and adds platforms, supports, ladders, chests and doors from [the room plans](../etapes.rb). The renderer animates water reflections, drifting particles and crystal highlights at eight locations per room. It restores those areas from the background before drawing interactive objects. The final scene uses the companion sprite from the [original Valbrume generator](../../valbrume/raid/generators/compagne.rb).
