# Spot Forever

**Version:** `1.1.5`  
**Target Client:** World of Warcraft Forever (`Interface: 16001`)  
**Author:** tanulku  
**License:** MIT (see [LICENSE](LICENSE))  
**Support / Donations:** [Buy me a coffee on Ko-fi](https://ko-fi.com/tanulku)

The gathering and world helper bundle from **Arsenal Forever**, packaged as its own lightweight standalone addon.

## Features
- **Floating World Crystal:** Marks herbs, ore veins, chests, containers, and unfinished quest objective objects in front of you — plus matching distant mouseover cursor marks (blue: usable, red: skill too low or locked chest, black: profession not learned). Includes an optional sound ping with a configurable repeat cooldown.
- **Herb & Mineral Tracking Switcher:** Automatically alternates *Find Herbs* and *Find Minerals* out of combat every `2–10 s` (default `3 s`) when both professions are learned. Pauses during combat, casting, looting, dead, or while another tracking ability (such as *Track Humanoids*) is active, and idles at 0% CPU when disabled or missing either skill. Includes a `/click SpotForeverTrackBtn` macro fallback if the client requires a keypress.
- **Mount Trinket Swap:** Automatically swaps selected trinkets on mount and restores your previous trinkets on dismount or when targeting an enemy while mounted. Defers swaps safely during combat, casting, channeling, or looting.
- **World, Cave & Dungeon Maps + Gathering Nodes:** Clean borderless floating map window (`/spot map` or minimap Right-click; width `260–440 px`, opacity `10%–100%`) with open-world cave and mine maps, floor-by-floor dungeon and raid layouts (boss/rare/entrance markers, automatic kill tracking, optional **Maps Forever Pack** support), event-only Mining & Herbalism node recording with difficulty (`All`, `Can Gather`, `Skill-Ups`), skill-range, and per-node-type filters, plus Battleground objectives, flags, vehicles, corpse marker, coordinates, rotating player arrow, and class-colored group dots. Completely isolated from Blizzard's `M` map.

## Using with Arsenal Forever / Maps Forever / Niche Forever
Spot Forever uses its own folder, SavedVariables (`SpotForeverDB` / `SpotForeverCharDB`), frames, and slash commands so it never conflicts with **Arsenal Forever**, **Maps Forever**, or **Niche Forever**. If **Arsenal Forever** is enabled, Spot Forever prints a one-time login reminder and automatically pauses its crystal, tracking switcher, mount trinket swap, and map features (leaving CVars untouched on logout). If **Maps Forever** is enabled without Arsenal Forever, Spot Forever pauses only its map, dungeon watcher, and gathering node recorder at 0% CPU while keeping the World Crystal, Tracking Switcher, and Mount Swap active, and `maps-forever-pack` registers safely into both addons via a chained hook. If **Niche Forever** is enabled without Arsenal Forever, Spot Forever pauses only its **Mount Trinket Swap**.

## Controls & Commands
| Input | Action |
|---|---|
| `/spot` | Open or close Spot Forever settings |
| `/spot maps` | Open settings directly on the **Maps** tab |
| `/spot map` | Open or close the standalone World, Cave & Dungeon Map window |
| `/spot dungeons` | Browse dungeon & raid floor maps |
| `/spot gather` | Print saved Mining & Herbalism node stats and skill levels |
| `/spot addnode <mining\|herb> <name> [req]` | Manually record a gathering node at your position |
| `/spot reset` | Reset floating map size, opacity, and position |
| `/spot resetkills` | Clear saved dungeon boss kills |
| Minimap **Left-click** | Open or close settings |
| Minimap **Shift+Left-click** | Browse dungeon & raid floor maps |
| Minimap **Right-click** | Toggle the standalone Map |
| Minimap **Drag** | Move the button around the minimap |

Also registered in Blizzard's **Options → AddOns → Spot Forever** and the **AddOn Compartment** menu.

## Install
1. Copy or extract the `SpotForever` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Launch the game or type `/reload`.

## Releasing
Releases are built by [BigWigs' packager](https://github.com/BigWigsMods/packager) (`.github/workflows/release.yml`, `.pkgmeta`) whenever a `v*` tag is pushed.
