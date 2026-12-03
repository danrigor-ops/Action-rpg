# Grimhollow custom cast atlas

Custom pixel artwork for the Chapter 1 animation pass, using the existing in-game designs as references. All canvases are PNG, nearest-filtered and bottom-anchored. The original sprites remain for existing dialogue portraits.

| File | Cell size | Frame order |
| --- | --- | --- |
| ray_idle.png | 40 × 32 | Down, left, right, up |
| ray_walk.png | 40 × 32 | Rows: down, left, right, up; four steps per row |
| ray_combat.png | 40 × 32 | Same four rows; strike, follow-through, guard, dodge |
| brakka_uncle.png | 32 × 28 | Brakka above Uncle; idle, working or pointing, speaking or listening |
| kettle_mimic.png | 36 × 26 | Idle, scuttle, tell, bite, recovery, exposed belly |
| boiler_basilisk.png | 88 × 54 | Idle, wind-up, charge, stunned, recovery, defeated |

The combat poses follow existing gameplay state. Steam and damage reuse a pose with separate existing or state-specific effects. Other Chapter 2–6 enemy art and animations are unchanged. SpriteCook CC0 furnace props are tracked separately under `art/props/spritecook/`.
