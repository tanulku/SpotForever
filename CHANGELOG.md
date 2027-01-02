# Changelog

## 1.1.5 - Gathering Node Icon Size & CI (2027-01-02)

### Added
- **Gathering Node Icon Size (`Core.lua`, `WorldMap.lua`, `Options.lua`):** Added an `Icon size` stepper (`6–20 px`, default `12 px`) in Settings → Maps → Gathering Nodes that live-scales gathering pins, difficulty rings, and shadows across world and cave maps.

### Fixed & Tooling
- **CI (`.luacheckrc` + cleanup):** Fixed Luacheck CI warnings, including `W111` for `_` in `GatherData.lua`.

## 1.1.4 - Fixes, Hot-Path Optimizations & CI (2026-12-29)

### Fixed & Hardened
- **Gather Data, Multi-Floor Caves & Secret Safety (`GatherData.lua`, `WorldMap.lua`, `MountSwap.lua`, `World.lua`):** Read live `EntryX`/`EntryY` coordinates in `PushRenderItem` so deduplicated nodes move immediately, fixed multi-floor cave auto-switching when exiting the active floor's bounds, added `issecret` guards in `MountSwap.lua` `HostileTarget()`, and guarded `UnitIsInInteractRange`/`UnitIsGameObject` with `SafeUnitBool` in `World.lua`.

### Optimized & Tooling
- **World & Maps (`World.lua`, `WorldMap.lua`, `CaveData.lua`, `DungeonData.lua`, `DungeonRenderer.lua`):** Short-circuited `UnitQuestObjective()` tooltips on known herb/ore/quest objects with negative caching, throttled `pinged` pruning (`30 s`), removed dead `since`, cached `RenderDungeonEntrances` per `mapID` (versioned by `DungeonData.packVersion`), unit-filtered `UNIT_SPELLCAST_SENT` to `"player"`, aligned the `SyncFollowPlayerMap` guard, and lazy-indexed `CaveData.lua`/`DungeonData.lua` with precomputed `boss.nameLow` and `ent.isPortal`.
- Added `.luacheckrc`, `.github/workflows/ci.yml`, and updated `.pkgmeta` ignores.

## 1.1.3 - Performance & GatherData Optimizations (2026-12-29)

### Optimized
- **Gather Data & Maps (`GatherData.lua`, `WorldMap.lua`, `DungeonData.lua`):** Migrated SavedVariables node entries transparently in place to compact arrays `{rx, ry, typeCode, nameOrCatIdx, req?}` with a `500`-node/map cap, O(1) `nameIndexByMap` deduplication, and incremental band-index inserts; replaced cave smooth `OnUpdate` with a `0.1 s` `C_Timer` ticker; added a cave floor bounding-box fast path; stopped the position ticker in dungeon view; change-guarded fallback player/group pins; and precomputed `d.levelNum` for dungeon sorting.
- **World Crystal & Track Swap (`World.lua`, `TrackSwap.lua`):** Cached quest-name and cleaned-word lookups (capped at `200`, invalidated on quest-log reads), throttled `TooLow` pruning to `30 s`, moved lit/hold checks to a `0.15 s` ticker (keeping `OnUpdate` strictly for smooth fades), and cancelled the `TrackSwap` ticker during combat and death.

## 1.1.2 - Map, MountSwap & CI Cleanup (2026-12-29)

### Changed & Cleaned Up
- **Map & Gather Cleanup (`WorldMap.lua`, `DungeonRenderer.lua`, `GatherData.lua`, `DungeonData.lua`, `Core.lua`):** Reused scratch tables, cached difficulty labels, gated outdoor cave checks, deduplicated `UpdateCavePlayerPinOnly` and `F.SyncFollowPlayerMap`, added `TRILINEAR` filtering on dungeon art, and removed unreachable pin-drag scaffolding and empty dungeon stubs.
- **Mount Swap (`MountSwap.lua`):** Extracted shared wait/retry helpers and short-circuited `BAG_UPDATE_DELAYED` when idle.
- **CI Hygiene:** Upgraded workflow to `actions/checkout@v5`.

## 1.1.1 - Coexistence, Performance & UI Polish (2026-12-29)

### Added
- **Niche Forever Coexistence (`Core.lua`, `MountSwap.lua`, `Options.lua`, `Minimap.lua`):** Pauses **Mount Trinket Swap** when standalone `NicheForever` is enabled so trinket swaps never collide.
- **Dungeon Picker Shortcut (`Minimap.lua`):** Added **Shift+Left-click** on the minimap button to open the dungeon & raid browser directly, matching Maps Forever.

### Changed
- **Paused Settings Opacity (`Options.lua`):** Removed whole-page `0.65` dimming when paused under **Arsenal Forever** or **Maps Forever** (the gold paused header subtitle stays intact).

### Fixed & Optimized
- **Guards & Performance (`WorldMap.lua`, `GatherData.lua`, `World.lua`, `TrackSwap.lua`, `Options.lua`, `Minimap.lua`):** Added `mapPaused` guards on manual `WorldMap` entry points, combat-lockdown guards on `HideUIPanel`, `Nodes` wheel/cache fixes, single-Esc MapPack popup, live `O:Show()` refresh, `TRILINEAR` icon filtering, and `DragOnUpdate`/`OnHide` minimap drag cleanup.

## 1.1.0 - Cave Maps, Dungeon Maps & Gathering Nodes (2026-12-28)

Integrates all new map, cave, dungeon, and gathering node features from **Maps Forever v1.0.0** directly into **Spot Forever** with zero-conflict coexistence.

### Added
- **Open-World Cave & Mine Maps (`CaveData.lua`, `WorldMap.lua`):** Automatic switching to native Blizzard floor maps with a smooth live rotating player arrow when entering Classic caves, mines, and pre-instance approaches (Deadmines exterior, Fargodeep Mine, Wailing Caverns exterior, Blackrock Mountain, etc.).
- **Floor-by-Floor Dungeon Maps (`DungeonData.lua`, `DungeonRenderer.lua`, `WorldMap.lua`):** Native multi-floor dungeon and raid layouts with numbered boss pins, rare spawn pins, clickable floor-jumping entrance/gate markers, automatic defeated-boss tracking (`BOSS_KILL`, `ENCOUNTER_END`, saved lockouts, Alt+Left-click toggle), opt-in auto-open on dungeon/raid entry (0% CPU when off), and full compatibility with the optional **Maps Forever Pack** addon (`9` additional custom-map dungeons) via a non-clobbering chained registration hook.
- **Gathering Node Database & Filters (`GatherData.lua`, `WorldMap.lua`, `Options.lua`):** Event-only auto-recording of Mining and Herbalism nodes (including custom WoW Forever nodes) on World and Cave maps, manual node placement (`Alt+Left-click` or `/spot addnode`), difficulty color filtering (`All`, `Can Gather`, `Skill-Ups`), Min/Max skill inputs (`0–350`), and a dedicated **Nodes** panel to toggle individual node types.
- **Two-Tab Settings UI (`Options.lua`) & New Slash Commands (`Core.lua`):** Organized settings into **`Spot | Maps`** tabs with matching Maps Forever row alignment, shared `MEDIUM` strata with `Raise()` so **Open Map** always opens cleanly in front of Settings, and added `/spot maps`, `/spot dungeons`, `/spot gather`, `/spot addnode`, `/spot cleargather`, `/spot reset`, and `/spot resetkills`.
- **Maps Forever Coexistence (`Core.lua`, `WorldMap.lua`, `Options.lua`, `Minimap.lua`):** Detects **Maps Forever** at login alongside **Arsenal Forever** and pauses Spot Forever's map, dungeon watcher, and gathering node recorder at 0% CPU when either is active (keeping World Crystal, Tracking Switcher, and Mount Swap running when only Maps Forever is loaded).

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
