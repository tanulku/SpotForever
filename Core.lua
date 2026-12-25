-- SpotForever - Core: startup, defaults, AddOns panel, coexistence guard, and /spot

local ADDON, ns = ...
_G.SpotForever = ns

local function Print(...)
  print("|cffd93a3aSpot|r |cffe7c45bForever|r:", ...)
end
ns.Print = Print

ns.DEFAULTS = {
  minimapButton = true,   -- Spot Forever button on the minimap
  minimapAngle = 250,     -- angle around the minimap
  world = true,           -- floating crystal on useful objects near you (World.lua)
  worldSound = false,     -- optional ping when the crystal lands on an object
  worldPingAgain = 2,     -- s; same object pings again only after this long
  worldMapOpen = false,   -- standalone floating World Map window open state (WorldMap.lua)
  worldMapWidth = 480,    -- standalone World Map width in px (260-960)
  worldMapAlpha = 1.0,    -- standalone World Map opacity (0.30-1.00)
  trackSwap = false,      -- alternate Find Herbs & Find Minerals automatically (TrackSwap.lua)
  trackSwapInterval = 3,  -- s; delay between tracking swaps (2-10)
  mountSwap = true,       -- wear mount trinkets while mounted (MountSwap.lua)
  mountSwapTarget = true, -- restore worn trinkets when targeting an enemy while mounted
}

local function IsArsenalLoaded()
  if _G.ArsenalForever ~= nil then return true end
  if C_AddOns and C_AddOns.IsAddOnLoaded then
    local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "ArsenalForever")
    if ok and loaded then return true end
  elseif IsAddOnLoaded then
    local ok, loaded = pcall(IsAddOnLoaded, "ArsenalForever")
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

function ns:OpenSettings()
  if ns.Options then ns.Options:Toggle() end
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
  desc:SetText("Floating crystal for herbs, ore, chests and quest objects, tracking switcher, mount trinket swap, and standalone World Map.")

  local open = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  open:SetSize(210, 24)
  open:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
  open:SetText("Open Spot Forever settings")
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
    if ns.Options then ns.Options:Show() end
  end)

  local mapBtn = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  mapBtn:SetSize(160, 24)
  mapBtn:SetPoint("LEFT", open, "RIGHT", 8, 0)
  mapBtn:SetText("Toggle World Map")
  mapBtn:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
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
      SpotForeverCharDB = SpotForeverCharDB or {}
    end
  elseif event == "PLAYER_LOGIN" then
    ns.arsenalActive = IsArsenalLoaded()
    pcall(RegisterSettings)
    ns:ApplySettings()
    if ns.arsenalActive then
      Print("Arsenal Forever is already enabled and includes Spot Forever's features. Pausing Spot Forever's crystal, tracking switcher, mount trinket swap, and auto-open map to avoid duplicates — you can safely disable standalone Spot Forever.")
    end
  end
end)

---------------------------------------------------------------------------
-- /spot, /spotforever
---------------------------------------------------------------------------
SLASH_SPOTFOREVER1 = "/spot"
SLASH_SPOTFOREVER2 = "/spotforever"
SlashCmdList.SPOTFOREVER = function(msg)
  msg = strtrim(msg or ""):lower()
  if msg == "" or msg == "settings" or msg == "options" then
    if ns.Options then ns.Options:Toggle() end
  elseif msg == "map" or msg == "worldmap" then
    if ns.WorldMap then ns.WorldMap:Toggle() end
  elseif msg == "worlddebug" then
    if ns.World then ns.World:Debug() end
  elseif msg == "mapdebug" then
    if ns.WorldMap then ns.WorldMap:Debug() end
  elseif msg == "trackdebug" then
    if ns.TrackSwap then ns.TrackSwap:Debug() end
  else
    Print("herbs, ore, chests, quest objects, tracking switcher, mount trinket swap, and standalone World Map.")
    print("  /spot - settings   /spot map - toggle standalone World Map")
    print("  /spot worlddebug - world crystal trace   /spot mapdebug - world map info   /spot trackdebug - tracking switcher info")
  end
end
