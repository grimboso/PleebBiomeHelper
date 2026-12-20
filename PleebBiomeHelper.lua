local addonName, ns = ...
local interface = select(4, GetBuildInfo())
ns.Client = { IsForever = interface >= 16000 and interface < 20000 }
if not ns.Client.IsForever then return end

ns.Pleebug = _G.LibStub and _G.LibStub("LibPleebug-1", true)
if ns.Pleebug then
  ns.Pleebug:RegisterAddon(addonName, addonName, {
    PleebBiomeHelper = "Settings",
    PUI_BiomeData = "Biomes",
    Equipment = "Equipment reminders",
    ["Equipment.OnTargetEvent"] = "Targets",
    ["Equipment.OnVerificationEvent"] = "Biomes",
    ["Equipment.MapChanged"] = "Biomes",
    TrinketPanel = "Trinket panel",
    Theme = "Appearance",
  })
end

local api = _G.PleebUIAPI
if api and api.GetBiomeServices then
  ns.Biomes, ns.BossTypes, ns.ApplyFont = api:GetBiomeServices()
end

local P = ns.Pleebug and ns.Pleebug:DropIn({})
local settings = {
  { "trinketPanel", "Show trinket panel", true },
  { "trinketPanelSize", "Panel size (%)", 100 },
  { "skin", "Skin", 1 },
  { "biomeEquipmentReminders", "Biome equipment reminders", true },
  { "bossEquipmentReminders", "Boss equipment reminders", true },
  { "equipmentTrinketsOnly", "Trinkets only", false },
}
local help = "Right-click an equipped trinket to use it, even in combat. Outside combat, hold Alt over a slot and left-click a trinket to equip it there. Hold Shift to keep the menu open."
local GUI
local proxies, windows = {}, {}

local function RefreshControls(frame)
  local controls, db = frame.controls, ns.db
  for key, control in pairs(controls) do
    control:SetValue(db[key], false)
  end
  ns.Theme.ApplyPreview(frame.preview, db.skin)
  controls.trinketPanelSize:SetEnabled(db.trinketPanel)
  controls.equipmentTrinketsOnly:SetEnabled(db.biomeEquipmentReminders or db.bossEquipmentReminders)
end
if P then RefreshControls = P:Def("RefreshControls", RefreshControls) end

local function SetOption(key, value)
  local db = ns.db
  if db[key] == value then return end
  db[key] = value
  if key == "trinketPanel" or key == "trinketPanelSize" or key == "skin" then
    ns.ApplyTrinketPanel(db)
  else
    ns.Equipment.Configure(db)
  end
  for _, frame in pairs(windows) do
    if frame:IsVisible() then RefreshControls(frame) end
  end
end
if P then SetOption = P:Def("SetOption", SetOption) end

local function RegisterGameOptions()
  local category = Settings.RegisterVerticalLayoutCategory(addonName)
  for _, option in ipairs(settings) do
    local key, label, default = unpack(option)
    local slider = key == "trinketPanelSize"
    local kind = (slider or key == "skin") and Settings.VarType.Number or Settings.VarType.Boolean
    local setting = Settings.RegisterProxySetting(category, addonName .. "_" .. key, kind, label, default,
      function() return ns.db[key] end,
      function(value) SetOption(key, value) end)
    proxies[key] = setting
    if key == "skin" then
      Settings.CreateDropdown(category, setting, function()
        local options = Settings.CreateControlTextContainer()
        for _, entry in ipairs(ns.Theme.entries) do options:Add(entry.value, entry.label) end
        return options:GetData()
      end, "Choose the trinket panel style.")
    elseif slider then
      Settings.CreateSlider(category, setting, Settings.CreateSliderOptions(70, 160, 5), "Scale the entire panel.")
    else
      Settings.CreateCheckbox(category, setting, key == "trinketPanel" and help or nil)
    end
  end
  Settings.RegisterAddOnCategory(category)
end
if P then RegisterGameOptions = P:Def("RegisterGameOptions", RegisterGameOptions) end

-- Keep the plugin page mounted when the standalone window is opened alongside it.
local function OptionsWindow(mode)
  if windows[mode] then return windows[mode] end
  local standalone = mode == "standalone"
  local frame = GUI.CreateOptionsWindow({
    name = standalone and "PleebBiomeHelperOptions" or nil,
    registerEscape = standalone,
    width = 446, height = 616,
    title = addonName,
    description = "Biome, target type and equipment reminders",
    icon = "Interface\\AddOns\\PleebBiomeHelper\\Media\\Logo.tga",
    footerLeft = "PleebUI  ·  /pbh",
    footerRight = "Changes apply immediately",
    onShow = function(self)
      RefreshControls(self)
      if standalone then self:RegisterEvent("PLAYER_REGEN_DISABLED") end
    end,
    onHide = function(self)
      if standalone then self:UnregisterEvent("PLAYER_REGEN_DISABLED") end
    end,
  })
  windows[mode] = frame
  if standalone then
    frame:SetScript("OnEvent", function(self) self:Hide() end)
  end

  local content = frame.content
  local panel = GUI.CreateLabel(content, { text = "Trinket panel", color = "accent", size = 14 })
  panel:SetPoint("TOPLEFT", 18, -16)
  local appearance = GUI.CreateLabel(content, { text = "Appearance", color = "accent", size = 14 })
  appearance:SetPoint("TOPLEFT", 18, -146)
  frame.preview = ns.Theme.CreatePreview(content)
  frame.preview:SetPoint("TOPLEFT", 18, -213)
  local reminders = GUI.CreateLabel(content, { text = "Equipment reminders", color = "accent", size = 14 })
  reminders:SetPoint("TOPLEFT", 18, -286)

  local controls = {}
  frame.controls = controls
  local reminderY = -313
  for _, option in ipairs(settings) do
    local key, label = option[1], option[2]
    local function ChangeSetting(value)
      proxies[key]:SetValue(value)
    end
    if key == "skin" then
      local dropdown = GUI.CreateDropdown(content, {
        label = label, width = 216, entries = ns.Theme.entries, onSelect = ChangeSetting,
        getDisplayText = function(index) return ns.Theme.entries[index].label end,
      })
      dropdown.label:SetPoint("LEFT", content, "TOPLEFT", 18, -186)
      dropdown:SetPoint("TOPLEFT", 78, -173)
      controls[key] = dropdown
    elseif key == "trinketPanelSize" then
      local slider = GUI.CreateSlider(content, {
        width = 360, min = 70, max = 160, step = 5,
        formatValue = function(value) return "Panel size   " .. value .. "%" end,
        onValueChanged = ChangeSetting,
      })
      slider:SetPoint("TOPLEFT", 26, -100)
      controls[key] = slider
    else
      local check = GUI.CreateCheckbox(content, { text = label, width = 340, onValueChanged = ChangeSetting })
      if key == "trinketPanel" then
        check:SetPoint("TOPLEFT", 18, -43)
      else
        check:SetPoint("TOPLEFT", 18, reminderY)
        reminderY = reminderY - 29
      end
      controls[key] = check
    end
  end
  local instructions = GUI.CreateLabel(content, { text = help, size = 11, wordWrap = true, color = "muted" })
  instructions:SetPoint("TOPLEFT", 18, -409)
  instructions:SetPoint("RIGHT", content, "RIGHT", -18, 0)
  return frame
end
if P then OptionsWindow = P:Def("OptionsWindow", OptionsWindow) end

local function OpenOptions()
  if InCombatLockdown() then return end
  GUI.ToggleStandalone(OptionsWindow("standalone"))
end
if P then OpenOptions = P:Def("OpenOptions", OpenOptions) end

local function Initialize(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  GUI = _G.PleebGUI
  local db = _G.PleebBiomeHelperDB
  if not db then
    db = api and api.GetLegacyBiomeSettings and api:GetLegacyBiomeSettings() or {}
    _G.PleebBiomeHelperDB = db
  end
  for _, option in ipairs(settings) do
    if db[option[1]] == nil then db[option[1]] = option[3] end
  end
  if not ns.Theme.entries[db.skin] then db.skin = 1 end
  db.trinketPanelSize = math.min(160, math.max(70, db.trinketPanelSize))
  ns.db = db

  if api then
    ns.plugin = api:RegisterPlugin(addonName, {
      name = addonName, order = 70, navGlyph = "BH",
      navDescription = "Biome and creature information, trinkets and equipment reminders.",
    })
    ns.plugin:RegisterOptionsPage("general", {
      name = "General", order = 10, customPageOwnsHeader = true,
      buildPage = function(host)
        return GUI.Mount(OptionsWindow("plugin"), host)
      end,
    })
  end
  local move = ns.plugin and "Move the panel with /pe. " or "Drag the panel text to move it. "
  help = move .. help
  RegisterGameOptions()
  SLASH_PLEEBBIOMEHELPER1 = "/pbh"
  SLASH_PLEEBBIOMEHELPER2 = "/pleebbiomehelper"
  SlashCmdList.PLEEBBIOMEHELPER = OpenOptions
  ns.Equipment.Configure(db)
  ns.ApplyTrinketPanel(db)
end
if P then Initialize = P:Def("Initialize", Initialize) end

local login = CreateFrame("Frame")
login:SetScript("OnEvent", Initialize)
login:RegisterEvent("PLAYER_LOGIN")
