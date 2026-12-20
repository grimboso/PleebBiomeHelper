local _, ns = ...
if not ns.Client.IsForever then return end

local Theme = {}
ns.Theme = Theme
local P = ns.Pleebug and ns.Pleebug:DropIn({})
Theme.width, Theme.height = 276, 54
local skins = {
  {
    name = "PleebUI", inset = 0, background = { 0.035, 0.043, 0.06, 0.92 },
    recess = { 0.22, 0.24, 0.29 }, hover = { 1, 1, 1, 0.22 },
    text = { 1, 1, 1 }, accent = { 1, 1, 1 },
  },
  {
    name = "Classic", inset = 5,
    edge = { edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border", edgeSize = 14 },
    metal = { 0.94, 0.83, 0.68 },
    text = { 1, 0.92, 0.77 }, accent = { 1, 0.82, 0.35 },
  },
  {
    name = "Forever", inset = 6, background = { 0.225, 0.172, 0.115, 0.98 },
    edge = { edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border", edgeSize = 17 },
    metal = { 1, 0.94, 0.76 }, recess = { 0.105, 0.065, 0.025 },
    hover = { 1, 0.7, 0.2, 0.34 }, text = { 1, 0.9, 0.68 }, accent = { 1, 0.8, 0.25 },
  },
  {
    name = "Modern WoW", inset = 4,
    edge = { edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12 },
    metal = { 0.78, 0.83, 0.91 },
    hover = { 0.92, 0.96, 1, 0.22 }, text = { 0.94, 0.94, 0.96 }, accent = { 1, 0.82, 0.48 },
  },
}

Theme.entries = {}
for index, skin in ipairs(skins) do
  Theme.entries[index] = { value = index, label = skin.name }
end

local questCanvas = "QuestLog-main-background"
local canvasInfo = C_Texture.GetAtlasInfo(questCanvas)

-- Crop the quest list artwork at its native aspect ratio as selector rows change.
local function SizeCanvas(frame)
  if not canvasInfo or not frame.canvas:IsShown() then return end
  local w, h = frame.canvas:GetSize()
  if not canaccessallvalues(w, h) or not w or not h or w <= 0 or h <= 0 then return end
  local ratio = h * canvasInfo.width / (w * canvasInfo.height)
  local left = math.max(0, (1 - 1 / ratio) / 2)
  frame.canvas:SetTexCoord(left, 1 - left, 0, math.min(1, ratio))
end

function Theme.CreateSurface(parent)
  local frame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  frame.fill = frame:CreateTexture(nil, "BACKGROUND", nil, -1)
  frame.grain = frame:CreateTexture(nil, "BACKGROUND")
  frame.grain:SetAllPoints(frame.fill)
  frame.grain:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background")
  frame.grain:SetAlpha(0.24)
  frame.canvas = frame:CreateTexture(nil, "BACKGROUND")
  frame.canvas:SetAllPoints(frame.fill)
  frame.canvas:SetAtlas(questCanvas)
  frame.canvas:Hide()
  frame.slate = frame:CreateTexture(nil, "BACKGROUND")
  frame.slate:SetAllPoints(frame.fill)
  frame.slate:SetColorTexture(1, 1, 1)
  frame.slate:SetGradient("VERTICAL", CreateColor(0.09, 0.105, 0.13, 1), CreateColor(0.21, 0.24, 0.28, 1))
  frame:HookScript("OnSizeChanged", SizeCanvas)
  return frame
end

function Theme.ApplySurface(frame, index)
  local skin = skins[index]
  local inset = skin.inset
  frame.fill:ClearAllPoints()
  frame.fill:SetPoint("TOPLEFT", inset, -inset)
  frame.fill:SetPoint("BOTTOMRIGHT", -inset, inset)
  frame.fill:SetShown(skin.background ~= nil)
  if skin.background then frame.fill:SetColorTexture(unpack(skin.background)) end
  frame.canvas:SetShown(index == 2)
  if index == 2 then SizeCanvas(frame) end
  frame.slate:SetShown(index == 4)
  frame.grain:SetShown(index == 3)
  frame:SetBackdrop(skin.edge)
  if skin.edge then frame:SetBackdropBorderColor(unpack(skin.metal)) end
end

local function Label(frame, y)
  local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  text:SetPoint("LEFT", 10, y)
  text:SetJustifyH("LEFT")
  text:SetWordWrap(false)
  text:SetWidth(180)
  return text
end

function Theme.CreateBody(parent)
  local frame = Theme.CreateSurface(parent)
  frame:SetSize(Theme.width, Theme.height)
  frame.biome, frame.mob = Label(frame, 10), Label(frame, -10)
  return frame
end

function Theme.ApplyBody(frame, index)
  Theme.ApplySurface(frame, index)
  local skin = skins[index]
  for _, text in ipairs({ frame.biome, frame.mob }) do
    if index == 1 and ns.ApplyFont then
      ns.ApplyFont(text, "body", 13, "OUTLINE", "qualityOfLife")
    else
      text:SetFontObject(index == 1 and GameFontHighlight or GameFontNormal)
    end
    text:SetTextColor(unpack(skin.text))
  end
end

if P then Theme.ApplyBody = P:Def("Theme.ApplyBody", Theme.ApplyBody) end

function Theme.ApplyIcon(button, index)
  local skin = skins[index]
  button.recess:SetShown(skin.recess ~= nil)
  if skin.recess then button.recess:SetColorTexture(unpack(skin.recess)) end
  local classic = index == 2
  button.slotArt:SetShown(classic)
  button.slotHover:SetShown(classic)
  button.hover:SetShown(not classic)
  if skin.hover then button.hover:SetColorTexture(unpack(skin.hover)) end
  button.rim:SetShown(not classic and skin.edge ~= nil)
  if skin.edge then button.rim:SetVertexColor(unpack(skin.metal)) end
  if classic then
    button.icon:SetTexCoord(0, 1, 0, 1)
    button.selected:SetTexture("Interface\\Common\\WhiteIconFrame")
    button.selected:SetTexCoord(0, 1, 0, 1)
  else
    button.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    button.selected:SetAtlas("UI-HUD-ActionBar-IconFrame-Border")
  end
  button.selected:SetVertexColor(unpack(skin.accent))
  if button.empty then
    if index ~= 1 then
      button.empty:SetTextColor(unpack(skin.accent))
    else
      button.empty:SetTextColor(GameFontNormal:GetTextColor())
    end
  end
end

function Theme.CreateIcon(button, index)
  button:SetSize(34, 34)
  button.recess = button:CreateTexture(nil, "BACKGROUND")
  button.recess:SetAllPoints()
  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetPoint("TOPLEFT", 1, -1)
  icon:SetPoint("BOTTOMRIGHT", -1, 1)
  button.icon = icon
  -- The native 37-unit item button centers a 64-unit texture around its icon.
  button.slotArt = button:CreateTexture(nil, "OVERLAY")
  button.slotArt:SetTexture("Interface\\Buttons\\UI-Quickslot2")
  button.slotArt:SetSize(59, 59)
  button.slotArt:SetPoint("CENTER", 0, -1)
  button.slotHover = button:CreateTexture(nil, "HIGHLIGHT")
  button.slotHover:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
  button.slotHover:SetBlendMode("ADD")
  button.slotHover:SetAllPoints()
  button.rim = button:CreateTexture(nil, "OVERLAY")
  button.rim:SetAtlas("UI-HUD-ActionBar-IconFrame")
  button.rim:SetAllPoints()
  button.hover = button:CreateTexture(nil, "HIGHLIGHT")
  button.hover:SetAllPoints()
  button.selected = button:CreateTexture(nil, "OVERLAY", nil, 1)
  button.selected:SetAllPoints()
  button.selected:Hide()

  -- Keep the match above the icon and the selected slot, independent of hover.
  button.match = button:CreateTexture(nil, "OVERLAY", nil, 2)
  button.match:SetAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
  button.match:SetAllPoints()
  button.match:SetVertexColor(0.12, 1, 0.32)
  button.match:SetBlendMode("ADD")
  button.match:Hide()
  button.edges = {}
  for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
    local edge = button:CreateTexture(nil, "OVERLAY", nil, 3)
    if side == "TOP" or side == "BOTTOM" then
      edge:SetPoint(side, button, side, 0, side == "TOP" and -1 or 1)
      edge:SetSize(34, 2)
    else
      edge:SetPoint(side, button, side, side == "LEFT" and 1 or -1, 0)
      edge:SetSize(2, 34)
    end
    edge:SetColorTexture(0.2, 1, 0.42, 1)
    edge:Hide()
    button.edges[#button.edges + 1] = edge
  end
  Theme.ApplyIcon(button, index)
end

function Theme.SetMatch(button, active)
  if button.matched == active then return end
  button.matched = active
  button.match:SetShown(active)
  for _, edge in ipairs(button.edges) do edge:SetShown(active) end
end

function Theme.Select(button, index, active)
  if active then button:LockHighlight() else button:UnlockHighlight() end
  button.selected:SetShown(active and index ~= 1)
end

function Theme.ApplyMenu(menu, hint, index)
  Theme.ApplySurface(menu, index)
  hint:SetTextColor(unpack(skins[index].accent))
end

function Theme.CreatePreview(parent)
  local frame = Theme.CreateBody(parent)
  frame.biome:SetText("|cffBFAFA1Underground|r |cffaaaaaa·|r |cffFFB655City|r")
  frame.mob:SetText("Humanoid")
  frame.icons = {}
  for i, id in ipairs({ 19120, 260205 }) do
    local button = CreateFrame("Button", nil, frame)
    Theme.CreateIcon(button, ns.db.skin)
    button:SetPoint("RIGHT", -8 - (2 - i) * 38, 0)
    local _, _, _, _, texture = C_Item.GetItemInfoInstant(id)
    button.icon:SetTexture(texture)
    frame.icons[i] = button
  end
  return frame
end

function Theme.ApplyPreview(frame, index)
  Theme.ApplyBody(frame, index)
  for _, button in ipairs(frame.icons) do Theme.ApplyIcon(button, index) end
end
