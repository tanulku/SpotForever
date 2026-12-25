# Changelog

## 1.0.0 - Initial standalone release (2026-12-24)

Standalone extraction of the gathering and world helper bundle from Arsenal Forever v1.3.0 for WoW Forever (`Interface: 16001`).

### Added
- **Floating World Crystal (`World.lua`):** Floating 3D jewel over nearby herbs, ore veins, chests, and unfinished quest objective objects, matching distant mouseover cursor marks (blue: usable, red: skill too low or locked, black: profession not learned), optional sound ping with repeat cooldown, and automatic CVar restoration on disable/logout.
- **Herb & Mineral Tracking Switcher (`TrackSwap.lua`):** Automatically alternates *Find Herbs* and *Find Minerals* out of combat every `2–10 s` (default `3 s`) when both professions are learned, pausing during combat, casting, looting, or other tracking abilities, with `/click SpotForeverTrackBtn` keypress fallback.
- **Mount Trinket Swap (`MountSwap.lua`):** Automatically equips chosen trinkets when mounting and restores previous trinkets on dismount or when targeting an enemy while mounted, safely deferring swaps during combat, casting, channeling, or looting.
- **Standalone World Map Window (`WorldMap.lua`):** Resizable (`260–960 px`), opacity-adjustable (`30%–100%`), draggable floating map window (`/spot map`, minimap Right-click) with rounded corners, fade-on-hover header, exploration overlays, Battleground objectives/flags/vehicles, corpse marker, coordinates, rotating player arrow, and class-colored group dots — completely separate from Blizzard's `M` map.
- **Standalone Settings UI & Packaging (`Options.lua`, `Minimap.lua`):** Unified parchment settings window (`/spot`) with top-right header **Minimap button** toggle, Blizzard **Options → AddOns → Spot Forever** panel, AddOn Compartment entry, finalized Spot crystal branding assets (`Media/icon.tga`, `Media/minimap.tga`), `SpotForeverDB` / `SpotForeverCharDB` SavedVariables, `.pkgmeta`, and BigWigs packager workflow.
- **Arsenal Forever coexistence:** Detects Arsenal Forever at login, prints a one-time reminder, pauses duplicate crystal/tracking/mount-swap/auto-open-map behavior, and avoids restoring or overwriting Arsenal's CVars on logout.
- **WoW Forever (`16001`) compliance:** Preserves secret-value (`issecretvalue`) guards, never uses `COMBAT_LOG_EVENT_UNFILTERED` or `C_DeathRecap`, and unregisters events/timers when features are disabled or closed.
