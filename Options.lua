-- SpotForever - Settings window (/spot, minimap Left-click, Options > AddOns > Spot Forever)
-- Dark metal window frame over a dark stone body, dark crimson header band with
-- the Spot crystal emblem and Minimap button toggle, sleek two-tab bar (Spot | Maps),
-- aged-parchment pages, Nodes visibility panel, and Maps Forever Pack popup.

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
  TAB_BAR = { 0.09, 0.07, 0.07 },
  TAB_ACTIVE = { 0.34, 0.08, 0.08 },
  TAB_HOVER = { 0.20, 0.12, 0.10 },
  TAB_TEXT = { 0.68, 0.61, 0.50 },
  TAB_TEXT_HOVER = { 0.90, 0.84, 0.72 },
  TAB_TEXT_ACTIVE = { 0.96, 0.84, 0.45 },
  RULE = { 0.75, 0.16, 0.13 },
  GOLD = { 0.91, 0.77, 0.36 },
  LIGHT_TITLE = { 0.91, 0.83, 0.63 },
  LIGHT_TEXT = { 0.85, 0.78, 0.63 },
}

local CHROME_LAYOUTS = { "ButtonFrameTemplateNoPortrait", "PortraitFrameTemplateMinimizable" }
local PARCHMENT_ATLASES = { "QuestBG-Parchment", "QuestDetailsBackgrounds", "Professions-Recipe-Background" }
local TAB_DEFS = {
  { key = "spot", label = "Spot", w = 120 },
  { key = "maps", label = "Maps", w = 120 },
}
local TAB_KEYS = { spot = 1, crystal = 1, general = 1, maps = 2, map = 2, dungeon = 2, dungeons = 2, gather = 2 }

local frame
local currentTab = 1
local selectTab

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
  local ok = false
  if CreateColor then
    local dark, clear = CreateColor(c[1], c[2], c[3], alpha), CreateColor(c[1], c[2], c[3], 0)
    ok = pcall(t.SetGradient, t, vertical and "VERTICAL" or "HORIZONTAL",
      flip and dark or clear, flip and clear or dark)
  end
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
  EdgeShade(page, "TOP", 26, true, false, 0.55)
  EdgeShade(page, "BOTTOM", 26, true, true, 0.55)
  EdgeShade(page, "LEFT", 30, false, true, 0.6)
  EdgeShade(page, "RIGHT", 30, false, false, 0.6)
  return f
end

local function Section(parent, bgColor)
  local f = CreateFrame("Frame", nil, parent)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
  bg:SetAllPoints()
  local c = bgColor or C.SECTION
  bg:SetColorTexture(c[1], c[2], c[3], 0.94)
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

local function SleekTab(parent, label, width, onClick, showSep)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width, 32)
  b.bg = b:CreateTexture(nil, "BACKGROUND")
  b.bg:SetAllPoints()
  b.bg:Hide()

  b.topLine = b:CreateTexture(nil, "OVERLAY")
  b.topLine:SetHeight(1)
  b.topLine:SetPoint("TOPLEFT")
  b.topLine:SetPoint("TOPRIGHT")
  b.topLine:SetColorTexture(C.GOLD[1], C.GOLD[2], C.GOLD[3], 0.4)
  b.topLine:Hide()

  b.bar = b:CreateTexture(nil, "OVERLAY")
  b.bar:SetHeight(2)
  b.bar:SetPoint("BOTTOMLEFT")
  b.bar:SetPoint("BOTTOMRIGHT")
  b.bar:SetColorTexture(C.GOLD[1], C.GOLD[2], C.GOLD[3], 1)
  b.bar:Hide()

  if showSep then
    local sep = b:CreateTexture(nil, "ARTWORK")
    sep:SetWidth(1)
    sep:SetPoint("TOPLEFT", 0, -6)
    sep:SetPoint("BOTTOMLEFT", 0, 6)
    sep:SetColorTexture(1, 1, 1, 0.08)
  end

  b.label = Text(b, 12, C.TAB_TEXT, false, "CENTER")
  b.label:SetPoint("CENTER", 0, 0)
  b.label:SetText(label)

  function b:SetActive(on)
    self.active = on and true or false
    self.bg:SetShown(self.active)
    self.topLine:SetShown(self.active)
    self.bar:SetShown(self.active)
    if self.active then
      self.bg:SetColorTexture(C.TAB_ACTIVE[1], C.TAB_ACTIVE[2], C.TAB_ACTIVE[3], 0.95)
      self.label:SetTextColor(C.TAB_TEXT_ACTIVE[1], C.TAB_TEXT_ACTIVE[2], C.TAB_TEXT_ACTIVE[3])
    else
      self.label:SetTextColor(C.TAB_TEXT[1], C.TAB_TEXT[2], C.TAB_TEXT[3])
    end
  end

  b:SetScript("OnEnter", function(self)
    if not self.active then
      self.bg:SetColorTexture(C.TAB_HOVER[1], C.TAB_HOVER[2], C.TAB_HOVER[3], 0.65)
      self.bg:Show()
      self.label:SetTextColor(C.TAB_TEXT_HOVER[1], C.TAB_TEXT_HOVER[2], C.TAB_TEXT_HOVER[3])
    end
  end)
  b:SetScript("OnLeave", function(self)
    if not self.active then
      self.bg:Hide()
      self.label:SetTextColor(C.TAB_TEXT[1], C.TAB_TEXT[2], C.TAB_TEXT[3])
    end
  end)
  b:SetScript("OnClick", onClick)
  return b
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
  if onClick then b:SetScript("OnClick", onClick) end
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
-- Nodes panel & Maps Forever Pack popup
---------------------------------------------------------------------------
local nodesFrame
local NODE_ROW_H = 22
local NODE_ROWS = 18

local function NodeTypeShown(name)
  local h = ns.db and ns.db.gatherHiddenNodes
  return not (type(h) == "table" and h[name])
end

local function BuildNodeColumn(parent, title, nodeType, x)
  local head = Heading(parent, title, x, -16, 252)
  local scroll = CreateFrame("ScrollFrame", nil, parent, "FauxScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -10)
  scroll:SetSize(227, NODE_ROWS * NODE_ROW_H)
  local col = { nodeType = nodeType, scroll = scroll, rows = {}, items = {} }
  for i = 1, NODE_ROWS do
    local row = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    row:SetSize(24, 24)
    row:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, -((i - 1) * NODE_ROW_H))
    row.label = Text(row, 12, C.INK)
    row.label:SetPoint("LEFT", row, "RIGHT", 2, 0)
    row.label:SetWidth(194)
    row.label:SetWordWrap(false)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta)
      local handler = scroll:GetScript("OnMouseWheel")
      if handler then handler(scroll, delta) end
    end)
    row:SetScript("OnClick", function(self)
      if not self.nodeName or not ns.db then return end
      if type(ns.db.gatherHiddenNodes) ~= "table" then ns.db.gatherHiddenNodes = {} end
      if self:GetChecked() then
        ns.db.gatherHiddenNodes[self.nodeName] = nil
      else
        ns.db.gatherHiddenNodes[self.nodeName] = true
      end
      ns:ApplySettings()
    end)
    col.rows[i] = row
  end
  local function PopulateItems()
    local nodes = ns.GatherData and ns.GatherData.NODES
    if not nodes then return end
    if col.itemsCount == #nodes and #col.items > 0 then return end
    wipe(col.items)
    for _, n in ipairs(nodes) do
      if n.type == col.nodeType then col.items[#col.items + 1] = n end
    end
    col.itemsCount = #nodes
  end
  function col:Refresh()
    PopulateItems()
    FauxScrollFrame_Update(self.scroll, #self.items, NODE_ROWS, NODE_ROW_H)
    local offset = FauxScrollFrame_GetOffset(self.scroll)
    for i, row in ipairs(self.rows) do
      local item = self.items[offset + i]
      if item then
        row.nodeName = item.name
        row.label:SetText(item.name)
        row:SetChecked(NodeTypeShown(item.name))
        row:Show()
      else
        row.nodeName = nil
        row:Hide()
      end
    end
  end
  scroll:SetScript("OnVerticalScroll", function(self, offset)
    FauxScrollFrame_OnVerticalScroll(self, offset, NODE_ROW_H, function() col:Refresh() end)
  end)
  return col
end

local function BuildNodesPanel()
  local f = CreateFrame("Frame", "SpotForeverNodes", UIParent, "BackdropTemplate")
  f:SetSize(600, 560)
  f:SetPoint("CENTER", 0, 30)
  f:SetFrameStrata("DIALOG")
  f:SetToplevel(true)
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  tinsert(UISpecialFrames, "SpotForeverNodes")
  Window(f)
  local inset = f.inset

  local header = Section(f)
  header:SetPoint("TOPLEFT", inset.side, -inset.top)
  header:SetPoint("TOPRIGHT", -inset.side, -inset.top)
  header:SetHeight(58)

  local logo = header:CreateTexture(nil, "ARTWORK")
  logo:SetTexture("Interface\\AddOns\\SpotForever\\Media\\minimap", "CLAMP", "CLAMP", "TRILINEAR")
  logo:SetSize(44, 44)
  logo:SetPoint("LEFT", 10, 0)

  local title = Text(header, 22, C.LIGHT_TITLE, true)
  title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
  title:SetText("NODES")

  local sub = Text(header, 11, C.LIGHT_TEXT)
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 1, -3)
  sub:SetText("Uncheck a node type to hide it on the map. Everything is shown by default.")

  local page = Page(f)
  page:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
  page:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom)

  local miningCol = BuildNodeColumn(page, "Mining", "mining", 20)
  local herbCol = BuildNodeColumn(page, "Herbalism", "herb", 316)
  f:SetScript("OnShow", function()
    miningCol:Refresh()
    herbCol:Refresh()
  end)
  f:Hide()
  return f
end

function O:ToggleNodesPanel()
  if not nodesFrame then nodesFrame = BuildNodesPanel() end
  if nodesFrame:IsShown() then nodesFrame:Hide() else nodesFrame:Show() end
end

local MAP_PACK_URL = "https://www.curseforge.com/wow/addons/maps-forever-pack"
local packFrame

local function BuildMapPackPopup()
  local f = CreateFrame("Frame", "SpotForeverMapPack", UIParent, "BackdropTemplate")
  f:SetSize(520, 216)
  f:SetPoint("CENTER", 0, 60)
  f:SetFrameStrata("DIALOG")
  f:SetToplevel(true)
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  tinsert(UISpecialFrames, "SpotForeverMapPack")
  Window(f)
  local inset = f.inset

  local page = Page(f)
  page:SetPoint("TOPLEFT", inset.side, -inset.top)
  page:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom)

  local head = Heading(page, "Maps Forever Pack", 20, -16, 300)
  local info = Text(page, 12, C.INK)
  info:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, -12)
  info:SetWidth(460)
  info:SetHeight(48)
  info:SetText("9 additional custom-map dungeons (8 Forever dungeons and Zul'Farrak) live in the separate Maps Forever Pack add-on — they only appear when the pack is installed. Get it on CurseForge and install it alongside Spot Forever (or Maps Forever).")

  local box = CreateFrame("EditBox", nil, page, "InputBoxTemplate")
  box:SetSize(460, 24)
  box:SetPoint("TOPLEFT", info, "BOTTOMLEFT", 0, -12)
  box:SetAutoFocus(false)
  box:SetText(MAP_PACK_URL)
  box:SetScript("OnEscapePressed", function(self) self:ClearFocus(); f:Hide() end)
  box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)

  local hint = Text(page, 11, C.INK_MUTED)
  hint:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -8)
  hint:SetText("Click the link and press Ctrl+C to copy it, then paste it into your browser.")

  f:SetScript("OnShow", function()
    box:SetText(MAP_PACK_URL)
    box:SetFocus()
    box:HighlightText()
  end)
  f:Hide()
  return f
end

function O:ToggleMapPackPopup()
  if not packFrame then packFrame = BuildMapPackPopup() end
  if packFrame:IsShown() then packFrame:Hide() else packFrame:Show() end
end

local function GatherPinSizeStepper(parent)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(164, 22)
  f:EnableMouse(true)
  local lbl = Text(f, 12, C.INK)
  lbl:SetPoint("LEFT")
  lbl:SetText("Icon size")
  local plus = Button(f, "+", 24)
  plus:SetPoint("RIGHT")
  local val = Text(f, 12, C.INK, false, "CENTER")
  val:SetWidth(38)
  val:SetPoint("RIGHT", plus, "LEFT", -4, 0)
  local minus = Button(f, "-", 24)
  minus:SetPoint("RIGHT", val, "LEFT", -4, 0)
  local tip = "Gathering node icon size on the floating map (6-20 px, in 1 px steps)."
  function f:Refresh()
    local s = math.max(6, math.min(20, math.floor(((ns.db and tonumber(ns.db.gatherPinSize)) or 12) + 0.5)))
    val:SetText(s .. "px")
    minus:SetEnabled(s > 6)
    plus:SetEnabled(s < 20)
  end
  local function Bump(d)
    local cur = (ns.db and tonumber(ns.db.gatherPinSize)) or 12
    if ns.WorldMap and ns.WorldMap.SetGatherPinSize then
      ns.WorldMap:SetGatherPinSize(cur + d)
    else
      if ns.db then ns.db.gatherPinSize = math.max(6, math.min(20, math.floor(cur + d + 0.5))) end
    end
    f:Refresh()
  end
  minus:SetScript("OnClick", function() Bump(-1) end)
  plus:SetScript("OnClick", function() Bump(1) end)
  AttachTooltip(f, tip)
  AttachTooltip(minus, tip)
  AttachTooltip(plus, tip)
  return f
end

---------------------------------------------------------------------------
-- The main window (two tabs: Spot | Maps)
---------------------------------------------------------------------------
local function ResolveTab(which)
  if type(which) == "number" then
    return math.max(1, math.min(#TAB_DEFS, which))
  elseif type(which) == "string" then
    return TAB_KEYS[which:lower()] or currentTab
  end
  return currentTab
end

local function Build()
  frame = CreateFrame("Frame", "SpotForeverOptions", UIParent, "BackdropTemplate")
  frame:SetSize(720, 560)
  frame:SetPoint("CENTER", 0, 30)
  -- Same strata as the map window (MEDIUM) with SetToplevel(true) so whichever window
  -- is opened or clicked last rises cleanly to the front.
  frame:SetFrameStrata("MEDIUM")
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

  local header = Section(frame, C.SECTION)
  header:SetPoint("TOPLEFT", inset.side, -inset.top)
  header:SetPoint("TOPRIGHT", -inset.side, -inset.top)
  header:SetHeight(58)

  local logo = header:CreateTexture(nil, "ARTWORK")
  logo:SetTexture("Interface\\AddOns\\SpotForever\\Media\\minimap", "CLAMP", "CLAMP", "TRILINEAR")
  logo:SetSize(44, 44)
  logo:SetPoint("LEFT", 10, 0)

  local title = Text(header, 22, C.LIGHT_TITLE, true)
  title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
  title:SetText("SPOT FOREVER")

  local tabBar = Section(frame, C.TAB_BAR)
  tabBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -4)
  tabBar:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -4)
  tabBar:SetHeight(34)

  local pages = {}
  local function NewPage()
    local p = Page(frame)
    p:SetPoint("TOPLEFT", tabBar, "BOTTOMLEFT", 0, -6)
    p:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom)
    p:Hide()
    pages[#pages + 1] = p
    return p
  end

  frame.controls = {}
  local function Track(c) frame.controls[#frame.controls + 1] = c; return c end

  local mini = Track(LightCheck(header, "Minimap button", "minimapButton",
    "The Spot Forever button on the minimap. Hidden, open settings with /spot."))
  mini:SetPoint("RIGHT", header, "RIGHT", -114, 0)

  local sub = Text(header, 11, C.LIGHT_TEXT)
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
  sub:SetPoint("RIGHT", mini, "LEFT", -12, 0)
  sub:SetWordWrap(false)
  sub:SetText("Herbs, ore, chests, quest objects, maps, and mount swap.")
  frame.subtitle = sub

  -------------------------------------------------------------------------
  -- Tab 1: Spot (Crystal + Tracking + Mount Swap)
  -------------------------------------------------------------------------
  local spotPage = NewPage()

  local h = Heading(spotPage, "Objects near you", 20, -16, 664)
  local worldOn = Track(Check(spotPage, "Crystal on herbs, ore, chests and quest objects near me", "world",
    "A floating crystal over the object: faint from a distance, bright once you're close enough to use it."))
  worldOn:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)
  local worldSound = Track(Check(spotPage, "Play a sound when an object lights up", "worldSound",
    "A short ping each time the crystal lands on an object near you."))
  worldSound:SetPoint("TOPLEFT", worldOn, "BOTTOMLEFT", 0, -4)
  local pingAgain = Track(PingStepper(spotPage))
  pingAgain:SetPoint("LEFT", worldSound, "LEFT", 324, 0)
  worldSound:HookScript("OnClick", function(self)
    if self:GetChecked() and not ns.arsenalActive then ns.World:Ping() end
    pingAgain:Refresh()
  end)
  local worldNote = Text(spotPage, 11, C.INK_MUTED)
  worldNote:SetPoint("TOPLEFT", worldSound, "BOTTOMLEFT", 2, -6)
  worldNote:SetWidth(660)
  worldNote:SetSpacing(2)
  worldNote:SetText("Blue: usable. Red: skill too low or locked. Black: profession not learned. Hidden in combat.\nMarks the object your Interact key would use (~15 yd ahead); restores nameplate settings when turned off.")

  h = Heading(spotPage, "Herb & Mineral Tracking", 20, -148, 664)
  local trackOn = Track(Check(spotPage, "Auto-swap Find Herbs & Find Minerals", "trackSwap",
    "Automatically alternates Find Herbs and Find Minerals out of combat when both are learned. Pauses during combat, casting, looting, or when another tracking ability (such as Track Humanoids) is active. Uses 0% CPU when disabled or when either profession is missing."))
  trackOn:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)
  local trackStep = Track(TrackIntervalStepper(spotPage))
  trackStep:SetPoint("LEFT", trackOn, "LEFT", 336, 0)
  local trackStatus = Text(spotPage, 11, C.INK_MUTED)
  trackStatus:SetPoint("TOPLEFT", trackOn, "BOTTOMLEFT", 2, -6)
  trackStatus:SetWidth(660)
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

  h = Heading(spotPage, "Mount Trinket Swap", 20, -242, 664)
  local mountSwap = Track(Check(spotPage, "Swap trinkets when mounted", "mountSwap",
    "Puts on the trinkets below when you mount, and puts your own trinkets back when you dismount."))
  mountSwap:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)
  local mountTarget = Track(Check(spotPage, "Swap back when I target an enemy", "mountSwapTarget",
    "While mounted, targeting an enemy puts your own trinkets back on before the fight. The game doesn't allow trinket swaps in combat."))
  mountTarget:SetPoint("LEFT", mountSwap, "LEFT", 336, 0)
  local mountNote = Text(spotPage, 11, C.INK_MUTED)
  mountNote:SetPoint("TOPLEFT", mountSwap, "BOTTOMLEFT", 2, -6)
  mountNote:SetWidth(660)
  mountNote:SetSpacing(2)
  mountNote:SetText("Drag trinkets below; blocked swaps run right after combat, casting, or looting. Right-click to clear.")
  local upper = Track(TrinketSlot(spotPage, 13, "Upper trinket slot"))
  upper:SetPoint("TOPLEFT", mountNote, "BOTTOMLEFT", 6, -12)
  local lower = Track(TrinketSlot(spotPage, 14, "Lower trinket slot"))
  lower:SetPoint("LEFT", upper, "LEFT", 336, 0)

  -------------------------------------------------------------------------
  -- Tab 2: Maps (World & Cave Map + Gathering Nodes + Dungeon Maps)
  -------------------------------------------------------------------------
  local mapsPage = NewPage()

  h = Heading(mapsPage, "World & Cave Map", 20, -16, 664)

  local mapToggleBtn = Button(mapsPage, "Open Map", 144, function()
    if ns.WorldMap then ns.WorldMap:Toggle() end
  end)
  mapToggleBtn:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -12)
  function mapToggleBtn:Refresh()
    local open = ns.WorldMap and ns.WorldMap:IsOpen()
    self:SetText(open and "Close Map" or "Open Map")
  end
  AttachTooltip(mapToggleBtn, "Open or close Spot Forever's floating map window (leaves Blizzard's M map untouched). Also /spot map.")
  Track(mapToggleBtn)

  local mapSize = CreateFrame("Frame", nil, mapsPage)
  mapSize:SetSize(142, 22)
  mapSize:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 221, -12)
  mapSize:EnableMouse(true)
  local mapSizeLbl = Text(mapSize, 12, C.INK)
  mapSizeLbl:SetPoint("LEFT")
  mapSizeLbl:SetText("Width")
  local mapSizePlus = Button(mapSize, "+", 24)
  mapSizePlus:SetPoint("RIGHT")
  local mapSizeVal = Text(mapSize, 12, C.INK, false, "CENTER")
  mapSizeVal:SetWidth(46)
  mapSizeVal:SetPoint("RIGHT", mapSizePlus, "LEFT", -4, 0)
  local mapSizeMinus = Button(mapSize, "-", 24)
  mapSizeMinus:SetPoint("RIGHT", mapSizeVal, "LEFT", -4, 0)
  function mapSize:Refresh()
    local w = (ns.db and tonumber(ns.db.worldMapWidth)) or 440
    mapSizeVal:SetText(math.floor(w + 0.5) .. "px")
  end
  local function BumpMapWidth(d)
    local cur = (ns.db and tonumber(ns.db.worldMapWidth)) or 440
    if ns.WorldMap then ns.WorldMap:SetWidth(cur + d) end
  end
  mapSizeMinus:SetScript("OnClick", function() BumpMapWidth(-40) end)
  mapSizePlus:SetScript("OnClick", function() BumpMapWidth(40) end)
  AttachTooltip(mapSize, "Floating map width (260-440 px). You can also drag the gold bottom-right corner grip.")
  Track(mapSize)

  local mapAlpha = CreateFrame("Frame", nil, mapsPage)
  mapAlpha:SetSize(148, 22)
  mapAlpha:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 442, -12)
  mapAlpha:EnableMouse(true)
  local mapAlphaLbl = Text(mapAlpha, 12, C.INK)
  mapAlphaLbl:SetPoint("LEFT")
  mapAlphaLbl:SetText("Opacity")
  local mapAlphaPlus = Button(mapAlpha, "+", 24)
  mapAlphaPlus:SetPoint("RIGHT")
  local mapAlphaVal = Text(mapAlpha, 12, C.INK, false, "CENTER")
  mapAlphaVal:SetWidth(42)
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
  AttachTooltip(mapAlpha, "Floating map opacity (10%-100%, in 5% steps). Also adjustable with - / + in the hover header.")
  Track(mapAlpha)

  local autoCaves = Track(Check(mapsPage, "Auto-switch to open-world cave & mine maps", "autoSwitchCaves",
    "When you walk inside a Classic cave, mine, or pre-instance approach (Deadmines exterior, Fargodeep Mine, Wailing Caverns exterior, Blackrock Mountain, etc.), show its native floor map with a live rotating player arrow."))
  autoCaves:SetPoint("TOPLEFT", mapToggleBtn, "BOTTOMLEFT", -2, -10)

  -- Gathering Nodes
  h = Heading(mapsPage, "Gathering Nodes", 20, -124, 664)

  local showMining = Track(Check(mapsPage, "Show Mining", "gatherShowMining",
    "Show saved Mining nodes on the World Map and Cave & Mine maps."))
  showMining:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -12)

  local showHerbs = Track(Check(mapsPage, "Show Herbalism", "gatherShowHerbs",
    "Show saved Herbalism nodes on the World Map and Cave & Mine maps."))
  showHerbs:SetPoint("LEFT", showMining, "LEFT", 166, 0)

  local recordNodes = Track(Check(mapsPage, "Auto-record when gathering", "gatherRecordNodes",
    "Automatically saves Mining and Herb nodes (including brand-new WoW Forever nodes) when you gather them. Uses event-only tracking (0% idle CPU)."))
  recordNodes:SetPoint("LEFT", showMining, "LEFT", 336, 0)

  local FILTER_MODES = { "all", "gatherable", "skillup" }
  local FILTER_LABELS = {
    all = "Skill: All",
    gatherable = "Skill: Can Gather",
    skillup = "Skill: Skill-Ups",
  }
  local skillFilterBtn = Button(mapsPage, "Skill: All", 144, function()
    local cur = (ns.db and ns.db.gatherSkillFilter) or "all"
    local nextMode = FILTER_MODES[1]
    for i, m in ipairs(FILTER_MODES) do
      if m == cur then
        nextMode = FILTER_MODES[(i % #FILTER_MODES) + 1]
        break
      end
    end
    Set("gatherSkillFilter", nextMode)
    if frame and frame:IsShown() then
      for _, c in ipairs(frame.controls) do c:Refresh() end
    end
  end)
  skillFilterBtn:SetPoint("TOPLEFT", showMining, "BOTTOMLEFT", 166, -8)
  function skillFilterBtn:Refresh()
    local cur = (ns.db and ns.db.gatherSkillFilter) or "all"
    self:SetText(FILTER_LABELS[cur] or "Skill: All")
  end
  AttachTooltip(skillFilterBtn, "Cycle difficulty filter: All shows every node, Can Gather hides Red (too high), Skill-Ups hides Red and Grey.")
  Track(skillFilterBtn)

  local rangeBox = CreateFrame("Frame", nil, mapsPage)
  rangeBox:SetSize(300, 22)
  rangeBox:SetPoint("TOPLEFT", showMining, "BOTTOMLEFT", 340, -8)

  local minLbl = Text(rangeBox, 12, C.INK)
  minLbl:SetPoint("LEFT", 0, 0)
  minLbl:SetText("Min")

  local minInput = CreateFrame("EditBox", nil, rangeBox, "InputBoxTemplate")
  minInput:SetSize(44, 20)
  minInput:SetPoint("LEFT", minLbl, "RIGHT", 10, 0)
  minInput:SetAutoFocus(false)
  minInput:SetNumeric(true)
  minInput:SetMaxLetters(3)
  minInput:SetJustifyH("CENTER")
  AttachTooltip(minInput, "Minimum required skill level (0-350). Press Enter or click outside to apply.")

  local rangeDash = Text(rangeBox, 12, C.INK_MUTED, false, "CENTER")
  rangeDash:SetWidth(14)
  rangeDash:SetPoint("LEFT", minInput, "RIGHT", 4, 0)
  rangeDash:SetText("-")

  local maxLbl = Text(rangeBox, 12, C.INK)
  maxLbl:SetPoint("LEFT", rangeDash, "RIGHT", 4, 0)
  maxLbl:SetText("Max")

  local maxInput = CreateFrame("EditBox", nil, rangeBox, "InputBoxTemplate")
  maxInput:SetSize(44, 20)
  maxInput:SetPoint("LEFT", maxLbl, "RIGHT", 10, 0)
  maxInput:SetAutoFocus(false)
  maxInput:SetNumeric(true)
  maxInput:SetMaxLetters(3)
  maxInput:SetJustifyH("CENTER")
  AttachTooltip(maxInput, "Maximum required skill level (0-350). Press Enter or click outside to apply.")

  local function RefreshSkillInputs()
    local lo = math.floor(((ns.db and tonumber(ns.db.gatherMinSkill)) or 0) + 0.5)
    local hi = math.floor(((ns.db and tonumber(ns.db.gatherMaxSkill)) or 350) + 0.5)
    minInput:SetText(tostring(lo))
    maxInput:SetText(tostring(hi))
  end

  local function CommitSkillRange()
    local lo = tonumber(minInput:GetText() or "") or 0
    local hi = tonumber(maxInput:GetText() or "") or 350
    lo = math.max(0, math.min(350, math.floor(lo + 0.5)))
    hi = math.max(0, math.min(350, math.floor(hi + 0.5)))
    if lo > hi then lo, hi = hi, lo end
    local changed = false
    if ns.db then
      if ns.db.gatherMinSkill ~= lo or ns.db.gatherMaxSkill ~= hi then
        ns.db.gatherMinSkill = lo
        ns.db.gatherMaxSkill = hi
        changed = true
      end
    end
    RefreshSkillInputs()
    if changed then ns:ApplySettings() end
  end

  minInput:SetScript("OnEnterPressed", function(self) CommitSkillRange(); self:ClearFocus() end)
  minInput:SetScript("OnEscapePressed", function(self) RefreshSkillInputs(); self:ClearFocus() end)
  minInput:SetScript("OnEditFocusLost", CommitSkillRange)
  maxInput:SetScript("OnEnterPressed", function(self) CommitSkillRange(); self:ClearFocus() end)
  maxInput:SetScript("OnEscapePressed", function(self) RefreshSkillInputs(); self:ClearFocus() end)
  maxInput:SetScript("OnEditFocusLost", CommitSkillRange)

  function rangeBox:Refresh()
    local isAll = ((ns.db and ns.db.gatherSkillFilter) or "all") == "all"
    rangeBox:SetShown(isAll)
    if isAll then
      RefreshSkillInputs()
    else
      minInput:ClearFocus()
      maxInput:ClearFocus()
    end
  end
  Track(rangeBox)

  local nodesBtn = Button(mapsPage, "Nodes", 144, function() O:ToggleNodesPanel() end)
  nodesBtn:SetPoint("TOPLEFT", showMining, "BOTTOMLEFT", 0, -8)
  AttachTooltip(nodesBtn, "Choose which Mining and Herbalism node types appear on the map.")
  function nodesBtn:Refresh() end
  Track(nodesBtn)

  local gatherSize = Track(GatherPinSizeStepper(mapsPage))
  gatherSize:SetPoint("TOPLEFT", nodesBtn, "BOTTOMLEFT", 2, -10)

  local gatherStats = Text(mapsPage, 11, C.INK_MUTED)
  gatherStats:SetPoint("LEFT", gatherSize, "RIGHT", 16, 0)
  gatherStats:SetWidth(480)
  gatherStats:SetWordWrap(false)
  function gatherStats:Refresh()
    if ns.GatherData then
      local st = ns.GatherData:GetStats()
      local sk = ns.GatherData:GetPlayerSkills()
      self:SetText(string.format(
        "Saved: %d nodes (%d mining, %d herbs)  |  Skills: Mining %s, Herbs %s",
        st.total, st.mining, st.herb,
        sk.mining and tostring(sk.mining) or "none",
        sk.herb and tostring(sk.herb) or "none"
      ))
    else
      self:SetText("Gathering database unavailable.")
    end
  end
  Track(gatherStats)

  -- Dungeon Maps
  h = Heading(mapsPage, "Dungeon Maps", 20, -262, 664)

  local autoSwitch = Track(Check(mapsPage, "Auto-switch to dungeon map inside instances", "autoSwitchDungeon",
    "When you enter a Classic dungeon, WoW Forever dungeon, or live raid, automatically show its matching floor layout while the map window is open."))
  autoSwitch:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -12)

  local autoOpen = Track(Check(mapsPage, "Auto-open map on entering a dungeon/raid", "autoOpenDungeon",
    "Opt-in watcher that opens the floating map automatically when you zone into a dungeon or raid. Off by default (0% CPU watcher when unchecked)."))
  autoOpen:SetPoint("LEFT", autoSwitch, "LEFT", 336, 0)

  local showBosses = Track(Check(mapsPage, "Show boss, rare & entrance markers", "dungeonShowBosses",
    "Display numbered boss pins (red/gold), rare boss pins (silver), and entrance/gate pins (click to jump floors). Alt+Left-click any boss pin to toggle defeated."))
  showBosses:SetPoint("TOPLEFT", autoSwitch, "BOTTOMLEFT", 0, -6)

  local trackKills = Track(Check(mapsPage, "Auto-check defeated bosses", "dungeonTrackBossKills",
    "Automatically mark bosses defeated via BOSS_KILL, ENCOUNTER_END, and saved instance lockouts."))
  trackKills:SetPoint("LEFT", showBosses, "LEFT", 336, 0)

  local packBtn = Button(mapsPage, "Download Maps Forever Pack", 300, function() O:ToggleMapPackPopup() end)
  packBtn:SetPoint("TOPLEFT", showBosses, "BOTTOMLEFT", 0, -8)
  AttachTooltip(packBtn, "Show the CurseForge link for the Maps Forever Pack.")
  function packBtn:Refresh() end
  Track(packBtn)

  -- Tabs
  local tabs = {}
  selectTab = function(which)
    which = ResolveTab(which)
    currentTab = which
    for i, p in ipairs(pages) do p:SetShown(i == which) end
    for i, b in ipairs(tabs) do b:SetActive(i == which) end
  end

  local prevTab
  for i, def in ipairs(TAB_DEFS) do
    local b = SleekTab(tabBar, def.label, def.w, function() selectTab(i) end, prevTab ~= nil)
    if not prevTab then
      b:SetPoint("LEFT", 6, 0)
    else
      b:SetPoint("LEFT", prevTab, "RIGHT", 0, 0)
    end
    prevTab = b
    tabs[i] = b
  end
  selectTab(currentTab)

  if ns.WorldMap then
    ns.WorldMap.OnStateChanged = function()
      if frame and frame:IsShown() then
        mapToggleBtn:Refresh()
        mapSize:Refresh()
        mapAlpha:Refresh()
        gatherSize:Refresh()
        gatherStats:Refresh()
      end
    end
  end

  frame:SetScript("OnShow", function(self)
    if self.subtitle then
      if ns.arsenalActive then
        self.subtitle:SetText("Paused while Arsenal Forever is enabled")
        self.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
      elseif ns.mapsActive and ns.nicheActive then
        self.subtitle:SetText("Maps & Mount Swap paused (Maps/Niche Forever active)")
        self.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
      elseif ns.mapsActive then
        self.subtitle:SetText("Map features paused while Maps Forever is enabled")
        self.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
      elseif ns.nicheActive then
        self.subtitle:SetText("Mount swap paused while Niche Forever is enabled")
        self.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
      else
        self.subtitle:SetText("Herbs, ore, chests, quest objects, maps, and mount swap.")
        self.subtitle:SetTextColor(C.LIGHT_TEXT[1], C.LIGHT_TEXT[2], C.LIGHT_TEXT[3])
      end
    end
    selectTab(currentTab)
    for _, c in ipairs(self.controls) do c:Refresh() end
  end)
  frame:Hide()
end

function O:Show(tab)
  if not ns.db then return end
  if tab then currentTab = ResolveTab(tab) end
  if not frame then Build() end
  if selectTab then selectTab(currentTab) end
  frame:Show()
  if frame.Raise then frame:Raise() end
end

function O:Hide()
  if frame then frame:Hide() end
end

function O:Toggle(tab)
  if frame and frame:IsShown() and not tab then
    self:Hide()
  else
    self:Show(tab)
  end
end
