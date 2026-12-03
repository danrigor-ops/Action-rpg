# Chapter 1 final art pass
New sprite references and material swatches were generated in ChatGPT for this game. No paid SpriteCook generations were used. The existing CC0 chests, crates, barrels and torch stands keep their separate SpriteCook credit in `../props/spritecook/`.

- **props.png**: 4 × 8 cells, 48 px per cell; the `Art` enum in `game.gd` records the order. Story objects, puzzle fixtures, furnace doors and shop props are shared at native scale without changing any gameplay coordinates. Icons come from the same atlas.
- **people.png**: 4 × 2 cells, 36 px per cell. First row: Ray, Uncle, Brakka, Ration Vendor. Second: vendor body idle and speaking, Dama, Boiler Basilisk. Separate in-world animations for the existing cast remain in `../cast/`.
- **Surfaces**: generated metal, timber and stone textures are baked onto the existing main-room masks for the furnace, ward, lift and pump route. Original room dimensions, walls, landmarks, interaction positions and collision data were preserved. Previously approved shop, workshop and market backdrops, the title, and the animated opening are retained.
- **Interface**: the existing HUD, dialogue and map layout stays readable at 384×216; health, prompts and item highlights now use native pixel art.
