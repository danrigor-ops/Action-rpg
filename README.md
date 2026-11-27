# The Last Tape to Grimhollow

An original top-down Godot action RPG. Ray is 16 and repairs cassette players in Melaka in 1997. An unlabelled tape sends him to Grimhollow, a medieval ogre kingdom that runs on steam and salvage.

## Play

Unzip the project, import `project.godot` in Godot 4, and press **F5**. Tested in Godot 4.7.2 using the Compatibility renderer. The project needs no add-ons or external assets.

- Press **E** on the title screen to start in Melaka and play the chapters in order.
- Press **2** to go straight to **The Ironwood Road**, with the Steam Pommel equipped.
- Press **3** to go straight to **The City of Empty Wells**, with the Steam Pommel and Bridgehook equipped.

| Key | Action |
| --- | --- |
| WASD or arrows | Move and aim |
| E or Enter | Interact or advance dialogue |
| Z | Swing |
| X | Dodge |
| C | Guard. Time it with a creature's tell for a perfect guard. After crafting the Ink Guard, use it to reveal hidden marks. |
| V | Fire steam after acquiring a pressure tool or the Steam Pommel |
| B | Fire the Bridgehook after crafting it |
| Esc | Pause or resume |

Follow the gold markers for interactions. Walk over glowing loot to collect it. Face carts or distant rings before using a weapon fitting.

## Chapters included

**1. A Stranger in the Furnace.** In the boiler room, open the marked valve, stand on the painted lane until the basilisk locks on, then dodge aside. Strike when it gets stuck. Bring its pressure bladder and two scrap bronze to Brakka to craft the Steam Pommel. Open the market shortcut and take the east exit to Chapter 2.

**2. The Ironwood Road.** Find the valve wheel and drive belt, fix the tram, and fight off two bramble imps on the ride. In Splitrail Depot, ring the carriage bell during the Troll Twins' windup. Each opening gives Ray time to land up to two hits. Retrieve their bent toll-bar hook, craft the Bridgehook at Brakka's bench, and use it to cross Signal Gorge. Sir Gorrin lets Ray and Brakka take the reservoir plans into the capital.

**3. The City of Empty Wells.** Use both weapon fittings to reach the Drowned Guildhall and free Dama. At the Three-Well Court, watch the marked ripples. Dodge out of the slap radius or guard just before impact, then strike the exposed arm. Bring the ink pearl to Dama's workbench. The Ink Guard can interrupt the cistern wisp and expose a hidden survey mark that opens the crown engine's test window.

## Project layout

- `scenes/main.tscn` is the entry scene.
- `scripts/game.gd` contains shared systems and Chapter 1.
- `scripts/campaign.gd` contains Chapter 2 and its transition.
- `scripts/empty_wells.gd` contains Chapter 3 and its transition.
- `scripts/tone.gd` generates the sound effects.
- `art/` contains the pixel-art backgrounds and sprites.
