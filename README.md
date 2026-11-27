# The Last Tape to Grimhollow

A Godot vertical slice of the prologue and Chapter 1, **A Stranger in the Furnace**. Ray is a 16-year-old cassette repair apprentice from Melaka in 1997. An unlabelled tape sends him into Grimhollow, a medieval ogre kingdom that runs on steam, salvage, and increasingly questionable engineering.

## Play

Import `project.godot` into Godot 4 and press **F5**. Tested in Godot 4.7.2. The game uses the Compatibility renderer and requires no plug-ins or external assets.

| Key | Action |
| --- | --- |
| WASD or arrows | Move and aim |
| E or Enter | Interact, advance dialogue, or replay after completion |
| Z | Swing |
| X | Dodge |
| C | Guard. Tap it when the kettle flashes for a perfect guard. |
| V | Fire steam after collecting the pressure tool |
| Esc | Pause or resume |

Follow the gold markers. Loot is collected by walking over it. In the boiler room, open the marked valve, stand on the painted lane until the basilisk locks onto you, and dodge aside. Strike while its head is stuck in the furnace. Bring the pressure bladder and two scrap bronze back to Brakka.

## Project layout

- `scenes/main.tscn` is the entry scene.
- `scripts/game.gd` contains the chapter progression, input, combat, room layout, and HUD.
- `scripts/tone.gd` generates the sound effects.
- `art/` holds the original pixel backgrounds and character sprites.

The prototype ends when the Steam Pommel opens the Cinder Ward shortcut.
