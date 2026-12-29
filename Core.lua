-- SpotForever - Core: startup, defaults, AddOns panel, coexistence guard, and /spot

local ADDON, ns = ...
_G.SpotForever = ns

local function Print(...)
  print("|cffd93a3aSpot|r |cffe7c45bForever|r:", ...)
end
ns.Print = Print

-- Shared WoW Forever (16001) secret-value guards
local issecret = issecretvalue or function() return false end
ns.IsSecret = issecret

function ns.CleanNum(v)
  if not issecret(v) and type(v) == "number" then return v end
  return nil
end

function ns.CleanStr(v)
  if not issecret(v) and type(v) == "string" and v ~= "" then return v end
  return nil
end

ns.DEFAULTS = {
  minimapButton = true,         -- Spot Forever button on the minimap
  minimapAngle = 250,           -- angle around the minimap
  world = true,                 -- floating crystal on useful objects near you (World.lua)
  worldSound = false,           -- optional ping when the crystal lands on an object
  worldPingAgain = 2,           -- s; same object pings again only after this long
  worldMapOpen = false,         -- standalone floating map open state (WorldMap.lua)
  worldMapWidth = 440,          -- floating map width in px (260-440)
  worldMapAlpha = 1.0,          -- floating map opacity (0.10-1.00)
  autoSwitchCaves = true,       -- auto-switch to Blizzard cave/mine micro-dungeon maps indoors
  autoSwitchDungeon = true,     -- switch to matching dungeon map upon entering a dungeon or raid
  autoOpenDungeon = false,      -- opt-in auto-open floating map on entering a dungeon/raid (0% CPU when off)
  dungeonShowBosses = true,     -- show numbered boss, rare boss, and entrance markers on dungeon maps
  dungeonTrackBossKills = true, -- auto-check defeated bosses on BOSS_KILL / ENCOUNTER_END / saved lockouts
  dungeonPinsUnlocked = false,  -- unlock dungeon boss/rare/entrance pins so they can be dragged
  gatherShowMining = true,      -- show saved Mining nodes on world & cave maps
  gatherShowHerbs = true,       -- show saved Herbalism nodes on world & cave maps
  gatherRecordNodes = true,     -- auto-record nodes when mining or gathering herbs (event-only)
  gatherSkillFilter = "all",    -- "all" | "gatherable" | "skillup"
  gatherMinSkill = 0,           -- minimum node skill level shown (0-350)
  gatherMaxSkill = 350,         -- maximum node skill level shown (0-350)
  trackSwap = false,            -- alternate Find Herbs & Find Minerals automatically (TrackSwap.lua)
  trackSwapInterval = 3,        -- s; delay between tracking swaps (2-10)
  mountSwap = true,             -- wear mount trinkets while mounted (MountSwap.lua)
  mountSwapTarget = true,       -- restore worn trinkets when targeting an enemy while mounted
}

local function IsAddonLoadedByName(name, globalRef)
  if globalRef ~= nil then return true end
  if C_AddOns and C_AddOns.IsAddOnLoaded then
    local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, name)
    if ok and loaded then return true end
  elseif IsAddOnLoaded then
    local ok, loaded = pcall(IsAddOnLoaded, name)
    if ok and loaded then return true end
  end
  return false
end

function ns:ApplySettings()
  if ns.Minimap then ns.Minimap:Init() end
  if ns.MountSwap then ns.MountSwap:Update() end
  if ns.World then ns.World:Apply() end
  if ns.WorldMap then ns.WorldMap:ApplySettings() end
  if ns.TrackSwap then ns.TrackSwap:ApplySettings() end
end

function ns:OpenSettings(tab)
  if ns.Options then ns.Options:Toggle(tab) end
end

---------------------------------------------------------------------------
-- Options > AddOns > Spot Forever
---------------------------------------------------------------------------
local function RegisterSettings()
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
  local canvas = CreateFrame("Frame")
  local title = canvas:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Spot Forever")
  local desc = canvas:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  desc:SetText("Floating crystal for herbs, ore, chests and quest objects, tracking switcher, mount trinket swap, and World, Cave & Dungeon Maps with gathering nodes.")

  local open = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  open:SetSize(210, 24)
  open:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
  open:SetText("Open Spot Forever settings")
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
    if ns.Options then ns.Options:Show() end
  end)

  local mapBtn = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  mapBtn:SetSize(130, 24)
  mapBtn:SetPoint("LEFT", open, "RIGHT", 8, 0)
  mapBtn:SetText("Toggle Map")
  mapBtn:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
    if ns.WorldMap then ns.WorldMap:Toggle() end
  end)

  local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, canvas, "Spot Forever")
  if ok and cat then pcall(Settings.RegisterAddOnCategory, cat) end
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, arg)
  if event == "ADDON_LOADED" then
    if arg == ADDON then
      SpotForeverDB = SpotForeverDB or {}
      ns.db = SpotForeverDB
      for k, v in pairs(ns.DEFAULTS) do
        if ns.db[k] == nil then ns.db[k] = v end
      end
      if type(ns.db.pinOverrides) ~= "table" then ns.db.pinOverrides = {} end
      if type(ns.db.gatherHiddenNodes) ~= "table" then ns.db.gatherHiddenNodes = {} end
      SpotForeverCharDB = SpotForeverCharDB or {}
    end
  elseif event == "PLAYER_LOGIN" then
    ns.arsenalActive = IsAddonLoadedByName("ArsenalForever", _G.ArsenalForever)
    ns.mapsActive = IsAddonLoadedByName("MapsForever", _G.MapsForever)
    ns.nicheActive = IsAddonLoadedByName("NicheForever", _G.NicheForever)
    ns.mapPaused = (ns.arsenalActive or ns.mapsActive) and true or false
    ns.mountPaused = (ns.arsenalActive or ns.nicheActive) and true or false
    pcall(RegisterSettings)
    ns:ApplySettings()
    if ns.arsenalActive then
      Print("Arsenal Forever is already enabled and includes Spot Forever's features. Pausing Spot Forever's crystal, tracking switcher, mount trinket swap, and map features to avoid duplicates — you can safely disable standalone Spot Forever.")
    elseif ns.mapsActive and ns.nicheActive then
      Print("Maps Forever and Niche Forever are also enabled. Pausing Spot Forever's map, dungeon watcher, gathering node recorder, and mount trinket swap to avoid duplicates — your World Crystal and Tracking Switcher remain active.")
    elseif ns.mapsActive then
      Print("Maps Forever is also enabled. Pausing Spot Forever's map, dungeon watcher, and gathering node recorder to avoid duplicates — your World Crystal, Tracking Switcher, and Mount Swap remain active.")
    elseif ns.nicheActive then
      Print("Niche Forever is also enabled. Pausing Spot Forever's mount trinket swap to avoid fighting over trinket slots — your World Crystal, Tracking Switcher, and Maps remain active.")
    end
    frame:UnregisterEvent("ADDON_LOADED")
    frame:UnregisterEvent("PLAYER_LOGIN")
  end
end)

---------------------------------------------------------------------------
-- /spot, /spotforever
---------------------------------------------------------------------------
SLASH_SPOTFOREVER1 = "/spot"
SLASH_SPOTFOREVER2 = "/spotforever"
SlashCmdList.SPOTFOREVER = function(msg)
  local rawMsg = strtrim(msg or "")
  msg = rawMsg:lower()
  if msg == "" or msg == "settings" or msg == "options" then
    if ns.Options then ns.Options:Toggle() end
  elseif msg == "maps" then
    if ns.Options then ns.Options:Show("maps") end
  elseif msg == "map" or msg == "worldmap" then
    if ns.WorldMap then ns.WorldMap:Toggle() end
  elseif msg == "dungeons" or msg == "dungeon" or msg == "browse" then
    if ns.WorldMap then ns.WorldMap:OpenDungeonPicker() end
  elseif msg == "reset" or msg == "mapreset" then
    if ns.WorldMap then ns.WorldMap:Reset() end
  elseif msg == "resetkills" or msg == "clearkills" then
    if ns.WorldMap and ns.WorldMap.ResetBossKills then ns.WorldMap:ResetBossKills() end
  elseif msg == "gather" or msg == "nodes" then
    if ns.WorldMap and ns.WorldMap.PrintGatherStats then ns.WorldMap:PrintGatherStats() end
  elseif msg:match("^addnode") then
    local kind, rest = rawMsg:match("^[Aa][Dd][Dd][Nn][Oo][Dd][Ee]%s+(%S+)%s+(.+)$")
    local name, reqStr = rest, nil
    if rest then
      local nPart, rPart = rest:match("^(.+)%s+(%d+)$")
      if nPart and rPart then name, reqStr = nPart, rPart end
    end
    if ns.WorldMap and ns.WorldMap.AddGatherNodeAtPlayer then
      ns.WorldMap:AddGatherNodeAtPlayer(kind, name, reqStr)
    end
  elseif msg == "cleargather" or msg == "cleargather all" then
    if ns.WorldMap and ns.WorldMap.ClearGatherNodes then ns.WorldMap:ClearGatherNodes(false) end
  elseif msg == "cleargather zone" then
    if ns.WorldMap and ns.WorldMap.ClearGatherNodes then ns.WorldMap:ClearGatherNodes(true) end
  elseif msg == "worlddebug" then
    if ns.World then ns.World:Debug() end
  elseif msg == "mapdebug" then
    if ns.WorldMap then ns.WorldMap:Debug() end
  elseif msg == "trackdebug" then
    if ns.TrackSwap then ns.TrackSwap:Debug() end
  else
    Print("herbs, ore, chests, quest objects, tracking switcher, mount trinket swap, and World/Cave/Dungeon Maps.")
    print("  /spot - settings   /spot maps - Maps tab   /spot map - toggle map   /spot dungeons - browse dungeons")
    print("  /spot gather - node stats   /spot addnode <mining|herb> <name> [req]   /spot reset - reset map   /spot resetkills - clear boss kills")
    print("  /spot worlddebug   /spot mapdebug   /spot trackdebug")
  end
end
