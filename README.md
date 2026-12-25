# Spot Forever

**Version:** `1.0.0`  
**Target Client:** World of Warcraft Forever (`Interface: 16001`)  
**Author:** tanulku  
**License:** MIT (see [LICENSE](LICENSE))  
**Support / Donations:** [Buy me a coffee on Ko-fi](https://ko-fi.com/tanulku)

The gathering and world helper bundle from **Arsenal Forever**, packaged as its own lightweight standalone addon.

## Features
- **Floating World Crystal:** Marks herbs, ore veins, chests, containers, and unfinished quest objective objects in front of you — plus matching distant mouseover cursor marks (blue: usable, red: skill too low or locked chest, black: profession not learned). Includes an optional sound ping with a configurable repeat cooldown.
- **Herb & Mineral Tracking Switcher:** Automatically alternates *Find Herbs* and *Find Minerals* out of combat every `2–10 s` (default `3 s`) when both professions are learned. Pauses during combat, casting, looting, dead, or while another tracking ability (such as *Track Humanoids*) is active, and idles at 0% CPU when disabled or missing either skill. Includes a `/click SpotForeverTrackBtn` macro fallback if the client requires a keypress.
- **Mount Trinket Swap:** Automatically swaps selected trinkets on mount and restores your previous trinkets on dismount or when targeting an enemy while mounted. Defers swaps safely during combat, casting, channeling, or looting.
- **Standalone World Map Window:** Clean borderless floating map window (`/spot map` or minimap Right-click) with rounded corners, soft drop shadow, fade-on-hover header, parent-map zoom, explored overlays, live Battleground objectives, flags, vehicles, corpse marker, coordinates, rotating player arrow, and class-colored group dots. Completely isolated from Blizzard's `M` map and idles at 0% CPU while closed.

## Using with Arsenal Forever
Spot Forever uses its own folder, SavedVariables (`SpotForeverDB` / `SpotForeverCharDB`), frames, and slash commands so it never conflicts with **Arsenal Forever**. If both addons are enabled at the same time, Spot Forever prints a one-time login reminder and automatically pauses its crystal, tracking switcher, mount trinket swap, and auto-open map (leaving CVars untouched on logout) — disable whichever one you don't need.

## Controls & Commands
| Input | Action |
|---|---|
| `/spot` | Open or close Spot Forever settings |
| `/spot map` | Open or close the standalone World Map window |
| Minimap **Left-click** | Open or close settings |
| Minimap **Right-click** | Toggle the standalone World Map |
| Minimap **Drag** | Move the button around the minimap |

Also registered in Blizzard's **Options → AddOns → Spot Forever** and the **AddOn Compartment** menu.

## Install
1. Copy or extract the `SpotForever` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Launch the game or type `/reload`.

## Releasing
Releases are built by [BigWigs' packager](https://github.com/BigWigsMods/packager) (`.github/workflows/release.yml`, `.pkgmeta`) whenever a `v*` tag is pushed.
