local _, ns = ...
if not ns.Client.IsForever then return end

local P = ns.Pleebug and ns.Pleebug:DropIn({})
local moverKey = "panel"
local width, height = 276, 54
local panel, body, biome, mob, menu, hint, dragPreview
local equipped, choices, bags = {}, {}, {}
local pending, incompleteBags, requested = {}, {}, {}
local location
local targetKeys = {}
local profile, enabled, closeTimer, hovered, destination
local slotHints = {
  [13] = "Replace left trinket    •    Alt: hide/show",
  [14] = "Replace right trinket    •    Alt: hide/show",
}
local scale = 1
local afterCombat

local function PanelPoint()
  local pos = profile.trinketPanelPosition
  return "CENTER", UIParent, "CENTER", pos and pos.x or 0, pos and pos.y or -160
end
if P then PanelPoint = P:Def("PanelPoint", PanelPoint) end

local function PlacePanel()
  panel:ClearAllPoints()
  panel:SetPoint(PanelPoint())
end
if P then PlacePanel = P:Def("PlacePanel", PlacePanel) end

local function Highlight(button, id)
  local matches = id and ((location and ns.Equipment.Matches(id, location.keys, location.zone))
    or ns.Equipment.Matches(id, targetKeys))
  button.match:SetShown(matches or false)
end
if P then Highlight = P:Def("Highlight", Highlight) end

local function RefreshHighlights()
  for slot = 13, 14 do Highlight(equipped[slot], equipped[slot].itemID) end
  if menu:IsShown() then
    for _, button in ipairs(choices) do
      if button.item then Highlight(button, button.item.id) end
    end
  end
end
if P then RefreshHighlights = P:Def("RefreshHighlights", RefreshHighlights) end

local function UpdateTarget()
  wipe(targetKeys)
  local exists = UnitExists("target")
  if canaccessvalue(exists) and not exists then
    mob:SetText("|cff858994Mob type|r")
  else
    ns.BossTypes.SetCreatureText(mob, "target", "|cff858994Mob type|r")
    if canaccessvalue(exists) and not InCombatLockdown() then
      local _, subtype, raidType = ns.BossTypes.Lookup(UnitGUID("target"))
      ns.Equipment.TargetKeys(subtype, raidType, targetKeys)
    end
  end
  RefreshHighlights()
end
if P then UpdateTarget = P:Def("UpdateTarget", UpdateTarget) end

local function UpdateEquipped()
  for slot = 13, 14 do
    local texture = GetInventoryItemTexture("player", slot)
    local button = equipped[slot]
    local id = GetInventoryItemID("player", slot)
    button.itemID = canaccessvalue(id) and id or nil
    Highlight(button, button.itemID)
    button.icon:SetTexture(texture)
    button.empty:SetShown(canaccessvalue(texture) and not texture)
  end
end
if P then UpdateEquipped = P:Def("UpdateEquipped", UpdateEquipped) end

local function CancelClose()
  if closeTimer then
    closeTimer:Cancel()
    closeTimer = nil
  end
end
if P then CancelClose = P:Def("CancelClose", CancelClose) end

local function HideTooltip()
  if hovered and GameTooltip:IsOwned(hovered) then GameTooltip:Hide() end
  hovered = nil
end
if P then HideTooltip = P:Def("HideTooltip", HideTooltip) end

local function CloseMenu()
  CancelClose()
  HideTooltip()
  menu:Hide()
  if destination then equipped[destination]:UnlockHighlight() end
  destination = nil
  panel:UnregisterEvent("MODIFIER_STATE_CHANGED")
  panel:UnregisterEvent("BAG_UPDATE_DELAYED")
  panel:UnregisterEvent("ITEM_DATA_LOAD_RESULT")
  wipe(pending)
  wipe(requested)
  for bag in pairs(incompleteBags) do bags[bag] = nil end
  wipe(incompleteBags)
end
if P then CloseMenu = P:Def("CloseMenu", CloseMenu) end

local function Leave()
  HideTooltip()
  CancelClose()
  if menu:IsShown() then
    closeTimer = C_Timer.NewTimer(0.18, function()
      closeTimer = nil
      CloseMenu()
    end)
  end
end
if P then Leave = P:Def("Leave", Leave) end

local function PlaceTooltip()
  if not hovered or not GameTooltip:IsOwned(hovered) or not GameTooltip:IsShown() then return end
  local x, top, bottom = panel:GetCenter(), panel:GetTop(), panel:GetBottom()
  local sw, sh = UIParent:GetSize()
  local uiScale, tipScale = UIParent:GetEffectiveScale(), GameTooltip:GetEffectiveScale()
  local w, h = GameTooltip:GetSize()
  if not canaccessallvalues(x, top, bottom, sw, sh, uiScale, tipScale, w, h)
    or not x or not top or not bottom or not w or not h then return end
  if menu:IsShown() then
    local mt, mb, ms = menu:GetTop(), menu:GetBottom(), menu:GetEffectiveScale()
    if not canaccessallvalues(mt, mb, ms) or not mt or not mb then return end
    top = math.max(top, mt * ms / uiScale)
    bottom = math.min(bottom, mb * ms / uiScale)
  end

  -- Comparison boxes share the main tooltip's top edge. Their headers sit above it.
  local ratio = tipScale / uiScale
  local left, right, tallest, header = w * ratio / 2, w * ratio / 2, h * ratio, 0
  for _, tip in ipairs(GameTooltip.shoppingTooltips) do
    if tip:IsShown() and tip:IsOwned(GameTooltip) then
      local tw, th = tip:GetSize()
      local ts, title = tip:GetEffectiveScale(), tip.CompareHeader:GetHeight()
      local tx, mainX = tip:GetCenter(), GameTooltip:GetCenter()
      if not canaccessallvalues(tw, th, ts, title, tx, mainX) then return end
      local factor = ts / uiScale
      tallest = math.max(tallest, th * factor)
      header = math.max(header, title * factor)
      if tx and mainX and tx * ts < mainX * tipScale then
        left = left + tw * factor
      else
        right = right + tw * factor
      end
    end
  end

  local gap = 10
  local needed = tallest + header + gap
  local y = top + gap + tallest
  local center = x + (left - right) / 2
  if sh - top < needed then
    if bottom >= needed then
      y = bottom - gap - header
    else
      -- A short screen can leave more room beside the panel than above or below.
      local half = width * scale / 2 + gap
      if x + half + left + right <= sw then
        center = x + half + left
      elseif x - half >= left + right then
        center = x - half - right
      elseif bottom > sh - top then
        y = bottom - gap - header
      end
      y = math.max(tallest, math.min(y, sh - header))
    end
  end
  x = math.max(left, math.min(center, sw - right))
  GameTooltip:ClearAllPoints()
  GameTooltip:SetPoint("TOP", UIParent, "BOTTOMLEFT", x / ratio, y / ratio)
end
if P then PlaceTooltip = P:Def("PlaceTooltip", PlaceTooltip) end

local function Tooltip(button)
  hovered = button
  GameTooltip:SetOwner(button, "ANCHOR_NONE")
  GameTooltip:ClearAllPoints()
  GameTooltip:SetPoint("BOTTOM", UIParent, "CENTER")
  if button.slot then
    GameTooltip:SetInventoryItem("player", button.slot)
    GameTooltip:AddLine("Right-click to use an active trinket", 1, 0.82, 0)
    if InCombatLockdown() then GameTooltip:AddLine("Cannot swap in combat", 0.75, 0.8, 0.9) end
  else
    local item = button.item
    GameTooltip:SetBagItem(item.bag, item.slot)
    GameTooltip:AddLine(slotHints[destination], 1, 0.82, 0)
    GameTooltip:AddLine(profile.hiddenTrinkets[item.id] and "Alt-click to restore" or "Alt-click to hide", 0.75, 0.8, 0.9)
  end
  GameTooltip:Show()
  PlaceTooltip()
end
if P then Tooltip = P:Def("Tooltip", Tooltip) end

local function ReadBag(bag)
  local items = {}
  incompleteBags[bag] = nil
  local count = C_Container.GetContainerNumSlots(bag)
  if not canaccessvalue(count) then return items end
  for slot = 1, count do
    local id = C_Container.GetContainerItemID(bag, slot)
    if canaccessvalue(id) and id then
      local _, _, _, loc, icon = C_Item.GetItemInfoInstant(id)
      if canaccessallvalues(loc, icon) and (not loc or loc == "INVTYPE_TRINKET") then
        local link = C_Container.GetContainerItemLink(bag, slot)
        if canaccessvalue(link) and link and link ~= "" and loc and icon then
          items[#items + 1] = { id = id, bag = bag, slot = slot, icon = icon, link = link }
        else
          incompleteBags[bag] = true
          if not requested[id] then
            requested[id] = true
            pending[id] = { [bag] = true }
            panel:RegisterEvent("ITEM_DATA_LOAD_RESULT")
            C_Item.RequestLoadItemDataByID(id)
          elseif pending[id] then
            pending[id][bag] = true
          end
        end
      end
    end
  end
  bags[bag] = items
  return items
end
if P then ReadBag = P:Def("ReadBag", ReadBag) end

local function Choose(button)
  if InCombatLockdown() or not destination or not menu:IsShown() then return end
  local item = button.item
  if not item then return end
  local info = C_Container.GetContainerItemInfo(item.bag, item.slot)
  if not canaccessvalue(info) or not info or not canaccessallvalues(info.hyperlink, info.isLocked)
    or info.hyperlink ~= item.link or info.isLocked then return end
  if IsAltKeyDown() then
    local hidden = profile.hiddenTrinkets
    hidden[item.id] = not hidden[item.id] or nil
    for _, choice in ipairs(choices) do
      if choice.item and choice.item.id == item.id then choice:SetAlpha(hidden[item.id] and 0.4 or 1) end
    end
    Tooltip(button)
    return
  end
  local usable = C_PlayerInfo.CanUseItem(item.id)
  if not canaccessvalue(usable) or not usable then return end
  C_Item.EquipItemByName(item.link, destination)
  if not IsShiftKeyDown() then CloseMenu() end
end
if P then Choose = P:Def("Choose", Choose) end

local function NewIcon(parent, slot)
  local button = CreateFrame("Button", nil, parent, slot and "SecureActionButtonTemplate" or nil)
  button:SetSize(34, 34)
  local back = button:CreateTexture(nil, "BACKGROUND")
  back:SetAllPoints()
  back:SetColorTexture(0.22, 0.24, 0.29, 1)
  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetPoint("TOPLEFT", 1, -1)
  icon:SetPoint("BOTTOMRIGHT", -1, 1)
  icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  button.icon = icon
  local match = button:CreateTexture(nil, "BORDER")
  match:SetPoint("TOPLEFT", -1, 1)
  match:SetPoint("BOTTOMRIGHT", 1, -1)
  match:SetColorTexture(0.25, 1, 0.48, 0.95)
  match:Hide()
  button.match = match
  local glow = button:CreateTexture(nil, "HIGHLIGHT")
  glow:SetAllPoints()
  glow:SetColorTexture(1, 1, 1, 0.22)
  button:SetScript("OnLeave", Leave)
  if slot then
    -- Resolve the equipped item at click time, including after a swap.
    button:RegisterForClicks("RightButtonUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type2", "item")
    button:SetAttribute("item2", tostring(slot))
    button.slot = slot
    button.empty = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    button.empty:SetPoint("CENTER")
    button.empty:SetText(slot - 12)
  else
    button:RegisterForClicks("LeftButtonUp")
    button:SetScript("OnClick", Choose)
    button:SetScript("OnEnter", function(self)
      CancelClose()
      Tooltip(self)
    end)
  end
  return button
end
if P then NewIcon = P:Def("NewIcon", NewIcon) end

local function Populate()
  if not destination or InCombatLockdown() then return end
  local count = 0
  -- Append hidden items so pressing Alt keeps the visible choices under the pointer.
  for pass = 1, IsAltKeyDown() and 2 or 1 do
    for bag = 0, NUM_BAG_SLOTS do
      for _, item in ipairs(bags[bag] or ReadBag(bag)) do
        local hidden = profile.hiddenTrinkets[item.id] == true
        if hidden == (pass == 2) then
          count = count + 1
          local button = choices[count]
          if not button then
            button = NewIcon(menu)
            choices[count] = button
            local index = count - 1
            button:SetPoint("TOPLEFT", 7 + (index % 7) * 38, -7 - math.floor(index / 7) * 38)
          end
          button.item = item
          button.icon:SetTexture(item.icon)
          Highlight(button, item.id)
          button:SetAlpha(hidden and 0.4 or 1)
          button:Show()
        end
      end
    end
  end
  for i = count + 1, #choices do
    choices[i].item = nil
    choices[i]:Hide()
  end
  hint:SetText(count > 0 and slotHints[destination] or "No trinkets shown   •   Hold Alt")
  menu:SetHeight(30 + math.ceil(count / 7) * 38)
  if hovered and hovered.slot then
    PlaceTooltip()
  elseif hovered then
    if hovered.item then Tooltip(hovered) else HideTooltip() end
  end
end
if P then Populate = P:Def("Populate", Populate) end

local function EnterEquipped(button)
  CancelClose()
  if InCombatLockdown() then
    Tooltip(button)
    return
  end
  if destination then equipped[destination]:UnlockHighlight() end
  destination = button.slot
  button:LockHighlight()
  if menu:IsShown() then
    if choices[1] and choices[1].item then hint:SetText(slotHints[destination]) end
  else
    panel:RegisterEvent("MODIFIER_STATE_CHANGED")
    panel:RegisterEvent("BAG_UPDATE_DELAYED")
    Populate()
    menu:ClearAllPoints()
    local bottom, menuHeight = panel:GetBottom(), menu:GetHeight()
    if canaccessallvalues(bottom, menuHeight) and bottom and menuHeight and bottom < menuHeight * scale then
      menu:SetPoint("BOTTOM", body, "TOP")
    else
      menu:SetPoint("TOP", body, "BOTTOM")
    end
    menu:Show()
  end
  Tooltip(button)
end
if P then EnterEquipped = P:Def("EnterEquipped", EnterEquipped) end

local function OnEvent(_, event, arg, success)
  if event == "BAG_UPDATE" then
    if canaccessvalue(arg) and arg then bags[arg] = nil end
  elseif event == "ITEM_DATA_LOAD_RESULT" then
    if not canaccessallvalues(arg, success) or not pending[arg] then return end
    for bag in pairs(pending[arg]) do bags[bag] = nil end
    pending[arg] = nil
    if not next(pending) then panel:UnregisterEvent("ITEM_DATA_LOAD_RESULT") end
    if success then Populate() end
  elseif event == "BAG_UPDATE_DELAYED" then
    Populate()
  elseif event == "MODIFIER_STATE_CHANGED" then
    if canaccessvalue(arg) and (arg == "LALT" or arg == "RALT") then Populate() end
  elseif event == "PLAYER_REGEN_DISABLED" then
    CloseMenu()
    wipe(targetKeys)
    RefreshHighlights()
  elseif event == "PLAYER_EQUIPMENT_CHANGED" then
    if canaccessvalue(arg) and equipped[arg] then UpdateEquipped() end
  elseif event == "PLAYER_ENTERING_WORLD" then
    CloseMenu()
    wipe(bags)
    UpdateEquipped()
    UpdateTarget()
  else
    UpdateTarget()
  end
end
if P then OnEvent = P:Def("OnEvent", OnEvent) end

local function Background(frame)
  local bg = frame:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.035, 0.043, 0.06, 0.92)
end
if P then Background = P:Def("Background", Background) end

local function Label(y)
  local text = body:CreateFontString(nil, "OVERLAY")
  if ns.ApplyFont then
    ns.ApplyFont(text, "body", 13, "OUTLINE", "qualityOfLife")
  else
    text:SetFontObject(GameFontHighlight)
  end
  text:SetPoint("LEFT", 10, y)
  text:SetJustifyH("LEFT")
  text:SetWordWrap(false)
  text:SetWidth(180)
  return text
end
if P then Label = P:Def("Label", Label) end

local function DrawPanelBiome(current)
  location = current
  RefreshHighlights()
  biome:SetTextScale(1)
  biome:SetText(location and location.text or "|cff858994Biome|r")
  local size, limit = biome:GetUnboundedStringWidth(), biome:GetWidth()
  if canaccessallvalues(size, limit) and size and limit and limit > 0 and size > limit then
    biome:SetTextScale(limit / size)
  end
end
if P then DrawPanelBiome = P:Def("DrawPanelBiome", DrawPanelBiome) end

local function SavePosition(frame)
  if InCombatLockdown() then return end
  local x, y = frame:GetCenter()
  local cx, cy = UIParent:GetCenter()
  local sourceScale, parentScale = frame:GetEffectiveScale(), UIParent:GetEffectiveScale()
  if not canaccessallvalues(x, y, cx, cy, sourceScale, parentScale) or not x or not y or not cx or not cy then return end
  local factor = sourceScale / parentScale
  profile.trinketPanelPosition = { x = x * factor - cx, y = y * factor - cy }
  PlacePanel()
end
if P then SavePosition = P:Def("SavePosition", SavePosition) end

local function ResetPosition()
  if InCombatLockdown() then return end
  profile.trinketPanelPosition = nil
  PlacePanel()
  if ns.plugin then ns.plugin:RefreshMover(moverKey) end
end
if P then ResetPosition = P:Def("ResetPosition", ResetPosition) end

local function Build()
  panel = CreateFrame("Frame", nil, UIParent)
  panel:SetClampedToScreen(true)
  panel:SetScript("OnEvent", OnEvent)
  hooksecurefunc(TooltipComparisonManager, "AnchorShoppingTooltips", function()
    if hovered then PlaceTooltip() end
  end)
  body = CreateFrame("Frame", nil, panel)
  body:SetSize(width, height)
  body:SetPoint("CENTER")
  Background(body)
  biome, mob = Label(10), Label(-10)
  menu = CreateFrame("Frame", nil, body)
  menu:SetFrameStrata("DIALOG")
  menu:SetClampedToScreen(true)
  menu:SetWidth(width)
  menu:EnableMouse(true)
  menu:SetScript("OnEnter", CancelClose)
  menu:SetScript("OnLeave", Leave)
  menu:Hide()
  Background(menu)
  hint = menu:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  hint:SetPoint("BOTTOM", 0, 7)
  for slot = 13, 14 do
    local button = NewIcon(body, slot)
    button:SetPoint("RIGHT", -8 - (14 - slot) * 38, 0)
    button:SetScript("OnEnter", EnterEquipped)
    equipped[slot] = button
  end
  if ns.plugin then
    ns.plugin:RegisterGhostMover(moverKey, {
      label = "Trinket panel", optionsPage = "general",
      isAvailable = function() return enabled end,
      shouldShow = function() return enabled and ns.plugin:IsEditModeActive() end,
      getSize = function() return width * scale, height * scale end,
      getPoint = PanelPoint,
      savePosition = SavePosition,
      resetPosition = ResetPosition,
    })
  else
    -- Only the preview moves during a drag. A pull can lock the equipped buttons mid-drag.
    dragPreview = CreateFrame("Frame", nil, UIParent)
    dragPreview:SetFrameStrata("HIGH")
    dragPreview:SetMovable(true)
    dragPreview:SetClampedToScreen(true)
    dragPreview:SetPoint("CENTER", panel)
    local shade = dragPreview:CreateTexture(nil, "OVERLAY")
    shade:SetAllPoints()
    shade:SetColorTexture(0.25, 0.65, 1, 0.35)
    shade:Hide()
    local grip = CreateFrame("Frame", nil, dragPreview)
    grip:SetPoint("TOPLEFT")
    grip:SetPoint("BOTTOMRIGHT", dragPreview, "BOTTOMLEFT", 190, 0)
    grip:EnableMouse(true)
    grip:RegisterForDrag("LeftButton")
    grip:SetScript("OnDragStart", function()
      if InCombatLockdown() then return end
      shade:Show()
      dragPreview:StartMoving()
    end)
    grip:SetScript("OnDragStop", function()
      dragPreview:StopMovingOrSizing()
      shade:Hide()
      SavePosition(dragPreview)
      dragPreview:ClearAllPoints()
      dragPreview:SetPoint("CENTER", panel)
    end)
  end
end
if P then Build = P:Def("Build", Build) end

local function ApplyAfterCombat()
  afterCombat:Unregister()
  afterCombat = nil
  ns.ApplyTrinketPanel(ns.db)
end
if P then ApplyAfterCombat = P:Def("ApplyAfterCombat", ApplyAfterCombat) end

function ns.ApplyTrinketPanel(q)
  if profile == q and enabled == q.trinketPanel and scale == q.trinketPanelSize / 100 then
    if afterCombat then
      afterCombat:Unregister()
      afterCombat = nil
    end
    return
  end
  -- The equipped buttons protect their parents' visibility, scale and anchors.
  if InCombatLockdown() then
    if not afterCombat then
      afterCombat = EventRegistry:RegisterFrameEventAndCallbackWithHandle("PLAYER_REGEN_ENABLED", ApplyAfterCombat)
    end
    return
  end
  profile = q
  scale = q.trinketPanelSize / 100
  local starting = not enabled
  enabled = q.trinketPanel
  if not enabled then
    if panel then
      CloseMenu()
      panel:UnregisterAllEvents()
      panel:Hide()
      if dragPreview then dragPreview:Hide() end
      wipe(bags)
      ns.Equipment.SetPanelListener(nil)
      location = nil
      wipe(targetKeys)
      if ns.plugin then ns.plugin:RefreshMover(moverKey) end
    end
    return
  end
  if not panel then Build() end
  CloseMenu()
  body:SetScale(scale)
  panel:SetSize(width * scale, height * scale)
  PlacePanel()
  if ns.plugin then
    ns.plugin:RefreshMover(moverKey)
  else
    dragPreview:SetScale(scale)
    dragPreview:SetSize(width, height)
    dragPreview:Show()
  end
  if starting then
    panel:RegisterEvent("PLAYER_ENTERING_WORLD")
    panel:RegisterEvent("PLAYER_TARGET_CHANGED")
    panel:RegisterUnitEvent("UNIT_NAME_UPDATE", "target")
    panel:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
    panel:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    panel:RegisterEvent("PLAYER_REGEN_DISABLED")
    panel:RegisterEvent("PLAYER_REGEN_ENABLED")
    panel:RegisterEvent("BAG_UPDATE")
    ns.Equipment.SetPanelListener(DrawPanelBiome)
    UpdateEquipped()
    UpdateTarget()
    panel:Show()
  end
end
if P then ns.ApplyTrinketPanel = P:Def("ns.ApplyTrinketPanel", ns.ApplyTrinketPanel) end
