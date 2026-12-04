# Campaign story art and coded inserts

The flooded Melaka scenes are custom ChatGPT-generated variants of the approved repair shop. They keep the shelves, two counters and rug in the same positions so players recognize the place before the dialogue explains it. These are story-camera images, not replacement collision maps.

The campaign portrait sheet uses the character order documented in `scripts/game.gd`. Existing Chapter 1 Ray, Uncle, Brakka and Dama portraits remain the shared versions.

`scripts/story_interlude.gd` draws the inserts at the native 384×216 resolution: camera framing, the plan's route, the guildhall bars, window water, auction paper and stamp, toast sparks, and cassette waveform. They introduce or underline a gameplay-triggered story moment without changing quest conditions. Esc, Space, or the on-screen button skips only the animation; dialogue still plays. Ordinary rooms, encounters and chapter selection remain playable without an animation gate.
