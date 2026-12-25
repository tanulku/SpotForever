-- SpotForever - Settings window (/spot, minimap Left-click, Options > AddOns > Spot Forever)
-- Dark metal window frame over a dark stone body, dark crimson header band with
-- the Spot crystal emblem and Minimap button toggle, and an aged-parchment page.

local ADDON, ns = ...

local O = {}
ns.Options = O

local SERIF = "Fonts\\MORPHEUS.TTF"
local SANS = "Fonts\\FRIZQT__.TTF"
local WHITE = "Interface\\Buttons\\WHITE8x8"

local C = {
  INK = { 0.14, 0.09, 0.04 },
  INK_MUTED = { 0.36, 0.27, 0.19 },
  PARCHMENT = { 0.90, 0.81, 0.61 },
  PARCHMENT_EDGE = { 0.35, 0.23, 0.09 },
  SECTION = { 0.13, 0.05, 0.05 },
  RULE = { 0.75, 0.16, 0.13 },
  GOLD = { 0.91, 0.77, 0.36 },
  LIGHT_TITLE = { 0.91, 0.83, 0.63 },
  LIGHT_TEXT = { 0.85, 0.78, 0.63 },
}

local CHROME_LAYOUTS = { "ButtonFrameTemplateNoPortrait", "PortraitFrameTemplateMinimizable" }
local PARCHMENT_ATLASES = { "QuestBG-Parchment", "QuestDetailsBackgrounds", "Professions-Recipe-Background" }

local frame

---------------------------------------------------------------------------
-- Small widget helpers
---------------------------------------------------------------------------
local function Text(parent, size, color, serif, justify)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFont(serif and SERIF or SANS, size, "")
  fs:SetTextColor(color[1], color[2], color[3])
  fs:SetShadowOffset(0, 0)
  fs:SetJustifyH(justify or "LEFT")
  return fs
end

local function Rule(parent, color, alpha, height)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetColorTexture(color[1], color[2], color[3], alpha or 0.6)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(true) end
  if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
  local h = height or 1
  if PixelUtil and PixelUtil.SetHeight then
    PixelUtil.SetHeight(t, h, h)
  else
    t:SetHeight(h)
  end
  return t
end

local function Window(f)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, -8)
  bg:SetPoint("TOPLEFT", 3, -3)
  bg:SetPoint("BOTTOMRIGHT", -3, 3)
  bg:SetColorTexture(0.07, 0.06, 0.06, 0.97)
  local rock = f:CreateTexture(nil, "BACKGROUND", nil, -7)
  rock:SetAllPoints(bg)
  rock:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock", "REPEAT", "REPEAT")
  rock:SetHorizTile(true)
  rock:SetVertTile(true)
  rock:SetVertexColor(0.42, 0.38, 0.38, 0.6)

  local applied = false
  if NineSliceUtil and NineSliceUtil.ApplyLayoutByName then
    local ok, border = pcall(CreateFrame, "Frame", nil, f, "NineSlicePanelTemplate")
    if ok and border then
      border:SetAllPoints()
      border:SetFrameLevel(f:GetFrameLevel() + 20)
      for _, layout in ipairs(CHROME_LAYOUTS) do
        if pcall(NineSliceUtil.ApplyLayoutByName, border, layout) then
          applied = true
          break
        end
      end
      if not applied then border:Hide() end
    end
  end
  if not applied then
    f:SetBackdrop({ edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
      insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    f:SetBackdropBorderColor(0.6, 0.58, 0.55, 1)
  end
  f.inset = applied and { top = 26, side = 8, bottom = 8 } or { top = 26, side = 10, bottom = 10 }

  local titleLayer = CreateFrame("Frame", nil, f)
  titleLayer:SetAllPoints()
  titleLayer:SetFrameLevel(f:GetFrameLevel() + 25)
  local title = Text(titleLayer, 12, C.LIGHT_TITLE, false, "CENTER")
  title:SetPoint("TOP", 0, applied and -5 or -9)
  title:SetText("Spot Forever")

  local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  close:SetFrameLevel(f:GetFrameLevel() + 30)
  close:SetPoint("TOPRIGHT", applied and 1 or -4, applied and 0 or -4)
  close:SetScript("OnClick", function() f:Hide() end)
end

local function EdgeShade(parent, point, size, vertical, flip, alpha)
  local c = C.PARCHMENT_EDGE
  local t = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
  t:SetTexture(WHITE)
  if vertical then
    t:SetPoint(point .. "LEFT")
    t:SetPoint(point .. "RIGHT")
    t:SetHeight(size)
  else
    t:SetPoint("TOP" .. point)
    t:SetPoint("BOTTOM" .. point)
    t:SetWidth(size)
  end
  local dark, clear = CreateColor(c[1], c[2], c[3], alpha), CreateColor(c[1], c[2], c[3], 0)
  local ok = pcall(t.SetGradient, t, vertical and "VERTICAL" or "HORIZONTAL",
    flip and dark or clear, flip and clear or dark)
  if not ok then t:SetColorTexture(c[1], c[2], c[3], alpha * 0.4) end
end

local function Page(parent)
  local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  f:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  f:SetBackdropBorderColor(0.12, 0.09, 0.06, 1)
  local page = CreateFrame("Frame", nil, f)
  page:SetPoint("TOPLEFT", 3, -3)
  page:SetPoint("BOTTOMRIGHT", -3, 3)
  page:SetFrameLevel(math.max(0, f:GetFrameLevel()))
  local base = page:CreateTexture(nil, "BACKGROUND", nil, 0)
  base:SetAllPoints()
  base:SetColorTexture(C.PARCHMENT[1], C.PARCHMENT[2], C.PARCHMENT[3], 1)
  if C_Texture and C_Texture.GetAtlasInfo then
    for _, name in ipairs(PARCHMENT_ATLASES) do
      local ok, info = pcall(C_Texture.GetAtlasInfo, name)
      if ok and info then
        local art = page:CreateTexture(nil, "BACKGROUND", nil, 1)
        art:SetAllPoints()
        pcall(art.SetAtlas, art, name)
        break
      end
    end
  end
  EdgeShade(page, "TOP", 30, true, false, 0.55)
  EdgeShade(page, "BOTTOM", 30, true, true, 0.55)
  EdgeShade(page, "LEFT", 34, false, true, 0.6)
  EdgeShade(page, "RIGHT", 34, false, false, 0.6)
  return f
end

local function Section(parent)
  local f = CreateFrame("Frame", nil, parent)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
  bg:SetAllPoints()
  bg:SetColorTexture(C.SECTION[1], C.SECTION[2], C.SECTION[3], 0.94)
  local top = Rule(f, C.RULE, 0.7)
  top:SetPoint("TOPLEFT")
  top:SetPoint("TOPRIGHT")
  local bottom = f:CreateTexture(nil, "ARTWORK")
  bottom:SetColorTexture(0, 0, 0, 0.8)
  bottom:SetPoint("BOTTOMLEFT")
  bottom:SetPoint("BOTTOMRIGHT")
  bottom:SetHeight(1)
  return f
end

local function Heading(parent, text, x, y, width)
  local h = Text(parent, 15, C.INK, true)
  h:SetPoint("TOPLEFT", x, y)
  h:SetText(text)
  local r = Rule(parent, C.RULE, 0.55, 2)
  if PixelUtil and PixelUtil.SetPoint then
    PixelUtil.SetPoint(r, "TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    PixelUtil.SetWidth(r, width)
  else
    r:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    r:SetWidth(width)
  end
  return h
end

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

local function AttachTooltip(widget, tip)
  if not tip then return end
  widget:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(tip, 1, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  widget:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function Set(key, value)
  ns.db[key] = value
  ns:ApplySettings()
end

local function Check(parent, label, key, tip)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(24, 24)
  cb.label = Text(cb, 12, C.INK)
  cb.label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  cb.label:SetText(label)
  cb:SetScript("OnClick", function(self) Set(key, self:GetChecked() and true or false) end)
  AttachTooltip(cb, tip)
  function cb:Refresh() self:SetChecked(ns.db[key] and true or false) end
  return cb
end

local function LightCheck(parent, label, key, tip)
  local cb = Check(parent, label, key, tip)
  cb.label:SetTextColor(C.LIGHT_TITLE[1], C.LIGHT_TITLE[2], C.LIGHT_TITLE[3])
  return cb
end

local PING_AGAIN = { 2, 5, 10, 15, 30, 60, 120, 300 }
local function PingStepper(parent)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(340, 24)
  f:EnableMouse(true)
  local label = Text(f, 12, C.INK)
  label:SetPoint("LEFT")
  label:SetText("Same object pings again after")
  local plus = Button(f, "+", 24)
  plus:SetPoint("RIGHT")
  local value = Text(f, 12, C.INK, false, "CENTER")
  value:SetWidth(68)
  value:SetPoint("RIGHT", plus, "LEFT", -6, 0)
  local minus = Button(f, "-", 24)
  minus:SetPoint("RIGHT", value, "LEFT", -6, 0)
  local function Index()
    local v = ns.db.worldPingAgain or PING_AGAIN[1]
    for i, s in ipairs(PING_AGAIN) do
      if s >= v then return i end
    end
    return #PING_AGAIN
  end
  function f:Refresh()
    local s = PING_AGAIN[Index()]
    value:SetText(s < 60 and (s .. " s") or ((s / 60) .. " min"))
    local on = ns.db.worldSound and true or false
    minus:SetEnabled(on)
    plus:SetEnabled(on)
    f:SetAlpha(on and 1 or 0.45)
  end
  local function Step(d)
    local i = math.max(1, math.min(#PING_AGAIN, Index() + d))
    Set("worldPingAgain", PING_AGAIN[i])
    f:Refresh()
  end
  minus:SetScript("OnClick", function() Step(-1) end)
  plus:SetScript("OnClick", function() Step(1) end)
  AttachTooltip(f, "How long before the same object can ping again. Walking away and back sooner stays quiet; other objects still ping.")
  return f
end

local function TrackIntervalStepper(parent)
  local list = (ns.TrackSwap and ns.TrackSwap.INTERVALS) or { 2, 3, 4, 5, 6, 8, 10 }
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(328, 24)
  f:EnableMouse(true)
  local label = Text(f, 12, C.INK)
  label:SetPoint("LEFT")
  label:SetText("Swap every")
  local plus = Button(f, "+", 24)
  plus:SetPoint("RIGHT")
  local value = Text(f, 12, C.INK, false, "CENTER")
  value:SetWidth(68)
  value:SetPoint("RIGHT", plus, "LEFT", -6, 0)
  local minus = Button(f, "-", 24)
  minus:SetPoint("RIGHT", value, "LEFT", -6, 0)
  local function Index()
    local v = ns.db.trackSwapInterval or 3
    for i, s in ipairs(list) do
      if s >= v then return i end
    end
    return #list
  end
  function f:Refresh()
    value:SetText(list[Index()] .. " s")
    local on = ns.db.trackSwap and true or false
    minus:SetEnabled(on)
    plus:SetEnabled(on)
    f:SetAlpha(on and 1 or 0.45)
  end
  local function Step(d)
    local i = math.max(1, math.min(#list, Index() + d))
    Set("trackSwapInterval", list[i])
    f:Refresh()
    if f.onChange then f.onChange() end
  end
  minus:SetScript("OnClick", function() Step(-1) end)
  plus:SetScript("OnClick", function() Step(1) end)
  AttachTooltip(f, "Seconds between Find Herbs and Find Minerals swaps. 2–3 seconds gives the best balance while riding.")
  return f
end

local SLOT = 40
local function TrinketSlot(parent, slot, label)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(SLOT, SLOT)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  local bg = b:CreateTexture(nil, "OVERLAY")
  bg:SetTexture("Interface\\Buttons\\UI-Quickslot2")
  local pad = math.floor(SLOT * 11 / 40 + 0.5)
  bg:SetPoint("TOPLEFT", -pad, pad)
  bg:SetPoint("BOTTOMRIGHT", pad, -pad)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetPoint("TOPLEFT", 3, -3)
  b.icon:SetPoint("BOTTOMRIGHT", -3, 3)
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b.label = Text(b, 12, C.INK)
  b.label:SetPoint("LEFT", b, "RIGHT", 10, 0)
  b.label:SetText(label)

  local function Drop()
    local kind, id = GetCursorInfo()
    if kind ~= "item" then return end
    if not ns.MountSwap.IsTrinket(id) then
      ns.Print("only trinkets go in the mount slots.")
      return
    end
    ClearCursor()
    ns.MountSwap:Set(slot, id)
    b:Refresh()
  end
  b:SetScript("OnReceiveDrag", Drop)
  b:SetScript("OnClick", function(_, btn)
    if btn == "RightButton" then
      ns.MountSwap:Set(slot, nil)
      b:Refresh()
    elseif GetCursorInfo() then
      Drop()
    end
  end)
  b:SetScript("OnEnter", function(self)
    local id = ns.MountSwap:Get(slot)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if id then
      GameTooltip:SetItemByID(id)
      GameTooltip:AddLine("Right-click to clear.", 0.6, 0.6, 0.6, true)
    else
      GameTooltip:SetText(label, 1, 1, 1)
      GameTooltip:AddLine("Drag a trinket here from your bags or character window. Empty: this slot is left alone.", 0.8, 0.8, 0.8, true)
    end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  function b:Refresh()
    local icon = ns.MountSwap.Icon(ns.MountSwap:Get(slot))
    self.icon:SetTexture(icon)
    self.icon:SetShown(icon ~= nil)
  end
  return b
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local function Build()
  frame = CreateFrame("Frame", "SpotForeverOptions", UIParent, "BackdropTemplate")
  frame:SetSize(720, 552)
  frame:SetPoint("CENTER", 0, 30)
  frame:SetFrameStrata("DIALOG")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  tinsert(UISpecialFrames, "SpotForeverOptions")
  Window(frame)
  local inset = frame.inset

  -- Header band with the Spot crystal emblem
  local header = Section(frame)
  header:SetPoint("TOPLEFT", inset.side, -inset.top)
  header:SetPoint("TOPRIGHT", -inset.side, -inset.top)
  header:SetHeight(58)

  local logo = header:CreateTexture(nil, "ARTWORK")
  logo:SetTexture("Interface\\AddOns\\SpotForever\\Media\\minimap")
  logo:SetSize(44, 44)
  logo:SetPoint("LEFT", 10, 0)

  local title = Text(header, 22, C.LIGHT_TITLE, true)
  title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
  title:SetText("SPOT FOREVER")

  local page = Page(frame)
  page:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
  page:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom)

  frame.controls = {}
  local function Track(c) frame.controls[#frame.controls + 1] = c; return c end

  local mini = Track(LightCheck(header, "Minimap button", "minimapButton",
    "The Spot Forever button on the minimap. Hidden, open settings with /spot."))
  mini:SetPoint("RIGHT", header, "RIGHT", -114, 0)

  local sub = Text(header, 11, C.LIGHT_TEXT)
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
  sub:SetPoint("RIGHT", mini, "LEFT", -12, 0)
  sub:SetWordWrap(false)
  sub:SetText("Herbs, ore, chests, quest objects, map, and mount swap.")
  frame.subtitle = sub

  -- Section 1: Floating World Crystal
  local h = Heading(page, "Objects near you", 18, -12, 668)
  local worldOn = Track(Check(page, "Crystal on herbs, ore, chests and quest objects near me", "world",
    "A floating crystal over the object: faint from a distance, bright once you're close enough to use it."))
  worldOn:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -6)
  local worldSound = Track(Check(page, "Play a sound when an object lights up", "worldSound",
    "A short ping each time the crystal lands on an object near you."))
  worldSound:SetPoint("TOPLEFT", worldOn, "BOTTOMLEFT", 0, -4)
  local pingAgain = Track(PingStepper(page))
  pingAgain:SetPoint("LEFT", worldSound, "LEFT", 328, 0)
  worldSound:HookScript("OnClick", function(self)
    if self:GetChecked() and not ns.arsenalActive then ns.World:Ping() end
    pingAgain:Refresh()
  end)
  local worldNote = Text(page, 11, C.INK_MUTED)
  worldNote:SetPoint("TOPLEFT", worldSound, "BOTTOMLEFT", 2, -5)
  worldNote:SetWidth(664)
  worldNote:SetSpacing(2)
  worldNote:SetText("Blue: usable. Red: skill too low or locked. Black: profession not learned. Hidden in combat.\nMarks the object your Interact key would use (~15 yd ahead); restores nameplate settings when turned off.")

  -- Section 2: Herb & Mineral Tracking
  h = Heading(page, "Herb & Mineral Tracking", 18, -134, 668)
  local trackOn = Track(Check(page, "Auto-swap Find Herbs & Find Minerals", "trackSwap",
    "Automatically alternates Find Herbs and Find Minerals out of combat when both are learned. Pauses during combat, casting, looting, or when another tracking ability (such as Track Humanoids) is active. Uses 0% CPU when disabled or when either profession is missing."))
  trackOn:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -6)
  local trackStep = Track(TrackIntervalStepper(page))
  trackStep:SetPoint("LEFT", trackOn, "LEFT", 340, 0)
  local trackStatus = Text(page, 11, C.INK_MUTED)
  trackStatus:SetPoint("TOPLEFT", trackOn, "BOTTOMLEFT", 2, -4)
  trackStatus:SetWidth(664)
  trackStatus:SetSpacing(2)
  function trackStatus:Refresh()
    self:SetText(ns.TrackSwap and ns.TrackSwap:StatusText() or "")
  end
  Track(trackStatus)
  trackStep.onChange = function() trackStatus:Refresh() end
  trackOn:HookScript("OnClick", function()
    trackStep:Refresh()
    trackStatus:Refresh()
  end)

  -- Section 3: Mount Trinket Swap
  h = Heading(page, "Mount Trinket Swap", 18, -218, 668)
  local mountSwap = Track(Check(page, "Swap trinkets when mounted", "mountSwap",
    "Puts on the trinkets below when you mount, and puts your own trinkets back when you dismount."))
  mountSwap:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -6)
  local mountTarget = Track(Check(page, "Swap back when I target an enemy", "mountSwapTarget",
    "While mounted, targeting an enemy puts your own trinkets back on before the fight. The game doesn't allow trinket swaps in combat."))
  mountTarget:SetPoint("LEFT", mountSwap, "LEFT", 340, 0)
  local mountNote = Text(page, 11, C.INK_MUTED)
  mountNote:SetPoint("TOPLEFT", mountSwap, "BOTTOMLEFT", 2, -4)
  mountNote:SetWidth(664)
  mountNote:SetSpacing(2)
  mountNote:SetText("Drag trinkets below; blocked swaps run right after combat, casting, or looting. Right-click to clear.")
  local upper = Track(TrinketSlot(page, 13, "Upper trinket slot"))
  upper:SetPoint("TOPLEFT", mountNote, "BOTTOMLEFT", 6, -10)
  local lower = Track(TrinketSlot(page, 14, "Lower trinket slot"))
  lower:SetPoint("LEFT", upper, "LEFT", 340, 0)

  -- Section 4: Standalone World Map
  h = Heading(page, "Standalone World Map", 18, -356, 668)
  local mapToggleBtn = Button(page, "Open Map", 96, function()
    if ns.WorldMap then ns.WorldMap:Toggle() end
  end)
  mapToggleBtn:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)
  function mapToggleBtn:Refresh()
    local open = ns.WorldMap and ns.WorldMap:IsOpen()
    self:SetText(open and "Close Map" or "Open Map")
  end
  AttachTooltip(mapToggleBtn, "Open or close Spot Forever's own floating World Map window (leaves Blizzard's M map untouched). Also available via /spot map.")
  Track(mapToggleBtn)

  local mapSize = CreateFrame("Frame", nil, page)
  mapSize:SetSize(156, 24)
  mapSize:SetPoint("LEFT", mapToggleBtn, "RIGHT", 20, 0)
  mapSize:EnableMouse(true)
  local mapSizeLbl = Text(mapSize, 12, C.INK)
  mapSizeLbl:SetPoint("LEFT")
  mapSizeLbl:SetText("Width")
  local mapSizePlus = Button(mapSize, "+", 24)
  mapSizePlus:SetPoint("RIGHT")
  local mapSizeVal = Text(mapSize, 12, C.INK, false, "CENTER")
  mapSizeVal:SetWidth(52)
  mapSizeVal:SetPoint("RIGHT", mapSizePlus, "LEFT", -4, 0)
  local mapSizeMinus = Button(mapSize, "-", 24)
  mapSizeMinus:SetPoint("RIGHT", mapSizeVal, "LEFT", -4, 0)
  function mapSize:Refresh()
    local w = (ns.db and tonumber(ns.db.worldMapWidth)) or 480
    mapSizeVal:SetText(math.floor(w + 0.5) .. "px")
  end
  local function BumpMapWidth(d)
    local cur = (ns.db and tonumber(ns.db.worldMapWidth)) or 480
    if ns.WorldMap then ns.WorldMap:SetWidth(cur + d) end
  end
  mapSizeMinus:SetScript("OnClick", function() BumpMapWidth(-40) end)
  mapSizePlus:SetScript("OnClick", function() BumpMapWidth(40) end)
  AttachTooltip(mapSize, "Standalone World Map width (260–960 px). You can also drag the gold bottom-right corner grip on the map window.")
  Track(mapSize)

  local mapAlpha = CreateFrame("Frame", nil, page)
  mapAlpha:SetSize(166, 24)
  mapAlpha:SetPoint("LEFT", mapSize, "RIGHT", 20, 0)
  mapAlpha:EnableMouse(true)
  local mapAlphaLbl = Text(mapAlpha, 12, C.INK)
  mapAlphaLbl:SetPoint("LEFT")
  mapAlphaLbl:SetText("Opacity")
  local mapAlphaPlus = Button(mapAlpha, "+", 24)
  mapAlphaPlus:SetPoint("RIGHT")
  local mapAlphaVal = Text(mapAlpha, 12, C.INK, false, "CENTER")
  mapAlphaVal:SetWidth(46)
  mapAlphaVal:SetPoint("RIGHT", mapAlphaPlus, "LEFT", -4, 0)
  local mapAlphaMinus = Button(mapAlpha, "-", 24)
  mapAlphaMinus:SetPoint("RIGHT", mapAlphaVal, "LEFT", -4, 0)
  function mapAlpha:Refresh()
    local pct = math.floor(((ns.db and tonumber(ns.db.worldMapAlpha)) or 1.0) * 100 + 0.5)
    mapAlphaVal:SetText(pct .. "%")
  end
  local function BumpMapAlpha(d)
    local cur = math.floor(((ns.db and tonumber(ns.db.worldMapAlpha)) or 1.0) * 100 + 0.5)
    if ns.WorldMap then ns.WorldMap:SetAlphaPct(cur + d) end
  end
  mapAlphaMinus:SetScript("OnClick", function() BumpMapAlpha(-5) end)
  mapAlphaPlus:SetScript("OnClick", function() BumpMapAlpha(5) end)
  AttachTooltip(mapAlpha, "Standalone World Map opacity (30%–100%, in 5% steps). Also adjustable with - / + in the map window's header.")
  Track(mapAlpha)

  local mapReset = Button(page, "Reset", 66, function()
    if ns.WorldMap then ns.WorldMap:Reset() end
  end)
  mapReset:SetPoint("LEFT", mapAlpha, "RIGHT", 20, 0)
  AttachTooltip(mapReset, "Reset standalone World Map size (480 px), opacity (100%), and position.")

  local mapNote = Text(page, 11, C.INK_MUTED)
  mapNote:SetPoint("TOPLEFT", mapToggleBtn, "BOTTOMLEFT", 2, -6)
  mapNote:SetWidth(664)
  mapNote:SetText("Leaves Blizzard's M map untouched (/spot map). Drag to move, corner grip to resize, Right-click to zoom out.")

  if ns.WorldMap then
    ns.WorldMap.OnStateChanged = function()
      if frame and frame:IsShown() then
        mapToggleBtn:Refresh()
        mapSize:Refresh()
        mapAlpha:Refresh()
      end
    end
  end

  frame:SetScript("OnShow", function(self)
    if self.subtitle then
      if ns.arsenalActive then
        self.subtitle:SetText("Paused while Arsenal Forever is enabled")
        self.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
      else
        self.subtitle:SetText("Herbs, ore, chests, quest objects, map, and mount swap.")
        self.subtitle:SetTextColor(C.LIGHT_TEXT[1], C.LIGHT_TEXT[2], C.LIGHT_TEXT[3])
      end
    end
    page:SetAlpha(ns.arsenalActive and 0.65 or 1)
    for _, c in ipairs(self.controls) do c:Refresh() end
  end)
  frame:Hide()
end

function O:Show()
  if not frame then Build() end
  frame:Show()
end

function O:Hide()
  if frame then frame:Hide() end
end

function O:Toggle()
  if frame and frame:IsShown() then self:Hide() else self:Show() end
end
