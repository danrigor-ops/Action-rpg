# The Last Tape to Grimhollow

A complete six-chapter top-down Godot action RPG. Ray is 16 and repairs cassette players in Melaka in 1997. An unlabelled tape sends him to Grimhollow, a medieval ogre kingdom that runs on steam and salvage.

## Play

Unzip the project, import `project.godot` in Godot 4, and press **F5**. Tested in Godot 4.7.2 using the Compatibility renderer. The project needs no add-ons or external assets.

- Choose **Start Game** to begin in Melaka. Use the arrow keys and **Enter**, or click a menu option.
- Choose **Chapter Select** to jump to a chapter. Press **Esc** to return. Number keys **1–6** are also direct shortcuts.
- Press **2** to go straight to **The Ironwood Road**, with the Steam Pommel equipped.
- Press **3** to go straight to **The City of Empty Wells**, with the Steam Pommel and Bridgehook equipped.
- Press **4–6** to go straight to **The Dragon’s Fine Print**, **The Siege of Flint Keep**, or **Side B**, with the appropriate earlier fittings equipped.

| Key | Action |
| --- | --- |
| WASD or arrows | Move and aim |
| E or Enter | Interact or advance dialogue |
| Z | Swing |
| X | Dodge |
| C | Guard. Time it with a creature's tell for a perfect guard. After crafting the Ink Guard, use it to reveal hidden marks. |
| V | Fire steam after acquiring a pressure tool or the Steam Pommel |
| B | Fire the Bridgehook after crafting it |
| G (hold) | Plant the Counterweight Core to stand firm against the current |
| X then Z | Use the Feather Spring for a longer dodge strike |
| T | Use the Walkman to switch between eras in the Crown Engine Tower |
| R | Open the postgame Clockwork Annex from the ending screen |
| Z (hold) | Charge the Rewind Ratchet in the annex after crafting it |
| Esc | Pause or resume |

Follow the gold markers for main interactions. When **E Inspect** appears, you can examine a prop for optional dialogue. Press **E** or **Enter** to advance each story page. Walk over glowing loot to collect it. Face carts or distant rings before using a weapon fitting.

## Chapters included

**1. A Stranger in the Furnace.** In the boiler room, open the marked valve, stand on the painted lane until the basilisk locks on, then dodge aside. Strike when it gets stuck. Bring its pressure bladder and two scrap bronze to Brakka to craft the Steam Pommel. Open the market shortcut and take the east exit to Chapter 2.

**2. The Ironwood Road.** Find the valve wheel and drive belt, fix the tram, and fight off two bramble imps on the ride. In Splitrail Depot, ring the carriage bell during the Troll Twins' windup. Each opening gives Ray time to land up to two hits. Retrieve their bent toll-bar hook, craft the Bridgehook at Brakka's bench, and use it to cross Signal Gorge. Sir Gorrin lets Ray and Brakka take the reservoir plans into the capital.

**3. The City of Empty Wells.** Use both weapon fittings to reach the Drowned Guildhall and free Dama. At the Three-Well Court, watch the marked ripples. Dodge out of the slap radius or guard just before impact, then strike the exposed arm. Bring the ink pearl to Dama's workbench. The Ink Guard can interrupt the cistern wisp and expose a hidden survey mark that opens the crown engine's test window.

**4. The Dragon’s Fine Print.** Reveal the erased ledger entry with the Ink Guard and hook the catwalk to reach the auction. Guard or dodge the flaming invoices, move away from marked lots, then strike when the Auditor Wyrm’s stamp jams. Collect the counterweight and pressure regulator. After crafting the Counterweight Core, use the dry bank to get beside each drain latch, step into the channel, and press E while holding G.

**5. The Siege of Flint Keep.** Install the regulator and anchor beside the sluice to get water flowing. When Sir Crumbs prepares to dive, use the toast launcher to bring him down and strike while he eats. Craft the Feather Spring and use a dodge strike to release the east rampart bridge.

**6. Side B.** Use the Walkman to restore the broken landing. Dodge the Minute Moth’s early shadow, match its era, and strike while it is exposed. Pull the clutch in the earlier era, then take the upper passage before the crossing closes. Play the cassette at the shop counter to finish the campaign.

**Postgame.** From the ending screen, press R to open the Clockwork Annex. Craft the Rewind Ratchet from the Minute Moth’s cocoon, then hold Z while facing the loose beam to restore the crossing to the hidden cache.

## Project layout

- `scenes/main.tscn` is the entry scene.
- `scripts/game.gd` contains shared systems and Chapter 1.
- `scripts/campaign.gd` contains Chapter 2 and its transition.
- `scripts/empty_wells.gd` contains Chapter 3 and its transition.
- `scripts/ledger_vault.gd` contains Chapter 4 and its transition.
- `scripts/flint_keep.gd` contains Chapter 5 and its transition.
- `scripts/side_b.gd` contains Chapter 6, the ending, and the postgame annex.
- `scripts/title_menu.gd` draws the title screen and handles menu navigation.
- `scripts/story.gd` holds the dialogue in gameplay order, including optional inspections and retry hints.
- `scripts/tone.gd` generates the sound effects.
- `art/` contains the pixel-art backgrounds and sprites.
