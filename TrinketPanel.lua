local _, ns = ...
if not ns.Client.IsForever then return end

local P = ns.Pleebug and ns.Pleebug:DropIn({})
local moverKey = "panel"
local Theme = ns.Theme
local width, height = Theme.width, Theme.height
local skin
local panel, body, biome, mob, menu, hint, dragPreview
local equippedTooltip
local equipped, choices, bags = {}, {}, {}
local pending, incompleteBags, requested = {}, {}, {}
local location
local targetKeys, revision = {}, 0
local lastKind, lastDetail
local profile, enabled, closeTimer, hovered, destination
local slotHints = {
  [13] = "Replace left trinket",
  [14] = "Replace right trinket",
}
local scale = 1
local afterCombat

local function PanelPoint()
  local pos = profile.trinketPanelPosition
  return "CENTER", UIParent, "CENTER", pos and pos.x or 0, pos and pos.y or -160
end

local function PlacePanel()
  panel:ClearAllPoints()
  panel:SetPoint(PanelPoint())
end
if P then PlacePanel = P:Def("PlacePanel", PlacePanel) end

local function Highlight(button, id)
  local changed = button.matchID ~= id
  if changed or button.matchLocation ~= location then
    button.matchID, button.matchLocation = id, location
    button.biomeMatch = id and location and ns.Equipment.Matches(id, location.keys, location.zone)
  end
  if changed or button.targetRevision ~= revision then
    button.targetRevision = revision
    button.targetMatch = id and targetKeys[1] and ns.Equipment.Matches(id, targetKeys)
  end
  Theme.SetMatch(button, button.biomeMatch or button.targetMatch or false)
end

local function RefreshHighlights()
  for slot = 13, 14 do Highlight(equipped[slot], equipped[slot].itemID) end
  if menu:IsShown() then
    for _, button in ipairs(choices) do
      if button.item then Highlight(button, button.item.id) end
    end
  end
end

local function UpdateTarget(kind, detail, keys)
  if not canaccessvalue(kind) then
    lastKind, lastDetail = nil, nil
    mob:SetText(kind)
  elseif not canaccessvalue(detail) then
    lastKind, lastDetail = nil, nil
    mob:SetFormattedText("%s  %s", kind, detail)
  else
    if not kind or kind == "" then kind = "|cff858994Mob type|r" end
    if kind ~= lastKind or detail ~= lastDetail then
      lastKind, lastDetail = kind, detail
      if detail and detail ~= "" and detail ~= kind then
        mob:SetFormattedText("%s · %s", kind, detail)
      else
        mob:SetText(kind)
      end
    end
  end

  local changed = #keys ~= #targetKeys
  if not changed then
    for i = 1, #keys do
      if keys[i] ~= targetKeys[i] then changed = true break end
    end
  end
  if not changed then return end
  wipe(targetKeys)
  for i = 1, #keys do targetKeys[i] = keys[i] end
  -- Hidden selector buttons can skip multiple target changes before reuse.
  revision = revision + 1
  RefreshHighlights()
end

local function UpdateCooldown(button)
  local start, duration, enabled
  if button.slot then
    start, duration, enabled = GetInventoryItemCooldown("player", button.slot)
  else
    local item = button.item
    start, duration, enabled = C_Container.GetContainerItemCooldown(item.bag, item.slot)
  end
  -- CooldownFrame_Set compares all three values before drawing the swipe.
  if canaccessallvalues(start, duration, enabled) and start and duration then
    CooldownFrame_Set(button.cooldown, start, duration, enabled)
  else
    button.cooldown:Clear()
  end
end

local function UpdateEquipped(changedSlot)
  for slot = changedSlot or 13, changedSlot or 14 do
    local texture = GetInventoryItemTexture("player", slot)
    local button = equipped[slot]
    local id = GetInventoryItemID("player", slot)
    button.itemID = canaccessvalue(id) and id or nil
    Highlight(button, button.itemID)
    button.icon:SetTexture(texture)
    button.empty:SetShown(canaccessvalue(texture) and not texture)
    UpdateCooldown(button)
  end
end

local function CancelClose()
  if closeTimer then
    closeTimer:Cancel()
    closeTimer = nil
  end
end

local function HideTooltip()
  if hovered then
    local tooltip = hovered.slot and equippedTooltip or GameTooltip
    if tooltip:IsOwned(hovered) then tooltip:Hide() end
  end
  hovered = nil
end

local function CloseMenu()
  CancelClose()
  HideTooltip()
  menu:Hide()
  if destination then Theme.Select(equipped[destination], skin, false) end
  destination = nil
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
  if not hovered then return end
  local tooltip = hovered.slot and equippedTooltip or GameTooltip
  if not tooltip:IsOwned(hovered) or not tooltip:IsShown() then return end
  local x, top, bottom = panel:GetCenter(), panel:GetTop(), panel:GetBottom()
  local sw, sh = UIParent:GetSize()
  local uiScale, tipScale = UIParent:GetEffectiveScale(), tooltip:GetEffectiveScale()
  local w, h = tooltip:GetSize()
  if not canaccessallvalues(x, top, bottom, sw, sh, uiScale, tipScale, w, h)
    or not x or not top or not bottom or not w or not h then return end
  if menu:IsShown() then
    local mt, mb, ms = menu:GetTop(), menu:GetBottom(), menu:GetEffectiveScale()
    if not canaccessallvalues(mt, mb, ms) or not mt or not mb then return end
    top = math.max(top, mt * ms / uiScale)
    bottom = math.min(bottom, mb * ms / uiScale)
  end

  local ratio = tipScale / uiScale
  local left, right, tallest, header = w * ratio / 2, w * ratio / 2, h * ratio, 0
  if not hovered.slot then
    -- Comparison headers extend above the main tooltip.
    for _, tip in ipairs(GameTooltip.shoppingTooltips) do
      if tip:IsShown() and tip:IsOwned(GameTooltip) then
        local tw, th = tip:GetSize()
        local ts, title = tip:GetEffectiveScale(), tip.CompareHeader:GetHeight()
        local tx, mainX = tip:GetCenter(), tooltip:GetCenter()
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
  tooltip:ClearAllPoints()
  tooltip:SetPoint("TOP", UIParent, "BOTTOMLEFT", x / ratio, y / ratio)
end
if P then PlaceTooltip = P:Def("PlaceTooltip", PlaceTooltip) end

local function Tooltip(button)
  HideTooltip()
  hovered = button
  local tooltip = button.slot and equippedTooltip or GameTooltip
  tooltip:SetOwner(button, "ANCHOR_NONE")
  tooltip:ClearAllPoints()
  tooltip:SetPoint("BOTTOM", UIParent, "CENTER")
  if button.slot then
    tooltip:SetInventoryItem("player", button.slot)
    tooltip:AddLine("Right-click to use an active trinket", 1, 0.82, 0)
    if InCombatLockdown() then
      tooltip:AddLine("Cannot swap in combat", 0.75, 0.8, 0.9)
    else
      tooltip:AddLine("Hold Alt to swap trinkets", 0.75, 0.8, 0.9)
    end
  else
    local item = button.item
    tooltip:SetBagItem(item.bag, item.slot)
    tooltip:AddLine(slotHints[destination], 1, 0.82, 0)
  end
  tooltip:Show()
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
  local usable = C_PlayerInfo.CanUseItem(item.id)
  if not canaccessvalue(usable) or not usable then return end
  C_Item.EquipItemByName(item.link, destination)
  if not IsShiftKeyDown() then CloseMenu() end
end
if P then Choose = P:Def("Choose", Choose) end

local function NewIcon(parent, slot)
  local button = CreateFrame("Button", nil, parent, slot and "SecureActionButtonTemplate" or nil)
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
  Theme.CreateIcon(button, skin)
  local cooldown = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
  cooldown:SetAllPoints(button.icon)
  cooldown:EnableMouse(false)
  cooldown:SetHideCountdownNumbers(false)
  button.cooldown = cooldown
  return button
end

local function Populate()
  if not destination or InCombatLockdown() then return end
  local count = 0
  for bag = 0, NUM_BAG_SLOTS do
    for _, item in ipairs(bags[bag] or ReadBag(bag)) do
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
      UpdateCooldown(button)
      button:Show()
    end
  end
  for i = count + 1, #choices do
    choices[i].item = nil
    choices[i].cooldown:Clear()
    choices[i]:Hide()
  end
  hint:SetText(count > 0 and slotHints[destination] or "No trinkets in bags")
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
  if InCombatLockdown() or not IsAltKeyDown() then
    if menu:IsShown() then CloseMenu() end
    Tooltip(button)
    return
  end
  if destination then Theme.Select(equipped[destination], skin, false) end
  destination = button.slot
  Theme.Select(button, skin, true)
  if menu:IsShown() then
    if choices[1] and choices[1].item then hint:SetText(slotHints[destination]) end
  else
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
  if event == "BAG_UPDATE_COOLDOWN" then
    UpdateCooldown(equipped[13])
    UpdateCooldown(equipped[14])
    if menu:IsShown() then
      for _, button in ipairs(choices) do
        if not button.item then break end
        UpdateCooldown(button)
      end
    end
  elseif event == "BAG_UPDATE" then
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
    if not canaccessvalue(arg) or (arg ~= "LALT" and arg ~= "RALT") then return end
    if InCombatLockdown() then return end
    if hovered and hovered.slot then EnterEquipped(hovered) end
  elseif event == "PLAYER_REGEN_DISABLED" then
    CloseMenu()
  elseif event == "PLAYER_EQUIPMENT_CHANGED" then
    if canaccessvalue(arg) and equipped[arg] then UpdateEquipped(arg) end
  elseif event == "PLAYER_ENTERING_WORLD" then
    CloseMenu()
    wipe(bags)
    UpdateEquipped()
  end
end
if P then OnEvent = P:Def("OnEvent", OnEvent) end

local function DrawPanelBiome(current)
  if location ~= current then
    location = current
    RefreshHighlights()
  end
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
  equippedTooltip = CreateFrame("GameTooltip", "PleebBiomeHelperEquippedTooltip", UIParent, "GameTooltipTemplate")
  hooksecurefunc(TooltipComparisonManager, "AnchorShoppingTooltips", function()
    if hovered and not hovered.slot then PlaceTooltip() end
  end)
  body = Theme.CreateBody(panel)
  body:SetPoint("CENTER")
  biome, mob = body.biome, body.mob
  menu = Theme.CreateSurface(body)
  menu:SetFrameStrata("DIALOG")
  menu:SetClampedToScreen(true)
  menu:SetWidth(width)
  menu:EnableMouse(true)
  menu:SetScript("OnEnter", CancelClose)
  menu:SetScript("OnLeave", Leave)
  menu:Hide()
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
  local sameLayout = profile == q and enabled == q.trinketPanel and scale == q.trinketPanelSize / 100
  if sameLayout and skin == q.skin then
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
      ns.Equipment.SetPanelListeners(nil, nil)
      location, lastKind, lastDetail = nil, nil, nil
      wipe(targetKeys)
      revision = revision + 1
      if ns.plugin then ns.plugin:RefreshMover(moverKey) end
    end
    return
  end
  if skin ~= q.skin then
    skin = q.skin
    if panel then
      for _, button in pairs(equipped) do Theme.ApplyIcon(button, skin) end
      for _, button in ipairs(choices) do Theme.ApplyIcon(button, skin) end
      if destination then Theme.Select(equipped[destination], skin, true) end
    else
      Build()
    end
    Theme.ApplyBody(body, skin)
    Theme.ApplyMenu(menu, hint, skin)
    if not starting then DrawPanelBiome(location) end
    if sameLayout then return end
  end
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
    panel:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    panel:RegisterEvent("PLAYER_REGEN_DISABLED")
    panel:RegisterEvent("MODIFIER_STATE_CHANGED")
    panel:RegisterEvent("BAG_UPDATE")
    panel:RegisterEvent("BAG_UPDATE_COOLDOWN")
    ns.Equipment.SetPanelListeners(DrawPanelBiome, UpdateTarget)
    UpdateEquipped()
    panel:Show()
  end
end
if P then ns.ApplyTrinketPanel = P:Def("ns.ApplyTrinketPanel", ns.ApplyTrinketPanel) end
