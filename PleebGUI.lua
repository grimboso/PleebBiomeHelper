local _, ns = ...
if not ns.Client.IsForever then return end

local _G = _G
local CreateFrame = _G.CreateFrame
local InCombatLockdown = _G.InCombatLockdown
local STANDARD_TEXT_FONT = _G.STANDARD_TEXT_FONT
local UIParent = _G.UIParent
local UISpecialFrames = _G.UISpecialFrames
local hooksecurefunc = _G.hooksecurefunc
local math_floor = _G.math.floor
local math_max = _G.math.max
local math_min = _G.math.min
local type = _G.type

local API_VERSION = 1
local REVISION = 3

local GUI = _G.PleebGUI
if GUI and (GUI.revision or 0) >= REVISION then
  return
end

GUI = GUI or {}
_G.PleebGUI = GUI

GUI.apiVersion = API_VERSION
GUI.revision = REVISION

local DEFAULT_COLORS = {
  background = { 0.12, 0.12, 0.16, 0.92 },
  control = { 0.070, 0.070, 0.090, 0.96 },
  border = { 1, 1, 1, 0.08 },
  controlBorder = { 1, 1, 1, 0.26 },
  accent = { 0.20, 0.65, 1, 1 },
  text = { 0.96, 0.96, 0.96, 1 },
}

GUI.Colors = DEFAULT_COLORS

GUI.Metrics = {
  borderSize = 1,
  outerInset = 1,
  headerHeight = 70,
  headerIconSize = 46,
  headerIconInset = 14,
  titleSize = 20,
  descriptionSize = 11,
  closeButtonSize = 30,
  footerHeight = 28,
  contentInset = 16,
  rowSpacing = 6,
  checkboxSize = 18,
  checkboxFillInset = 3,
  sliderHeight = 20,
  sliderThumbWidth = 16,
  sliderThumbHeight = 16,
  dropdownHeight = 26,
  dropdownRowHeight = 24,
  dropdownVisibleRows = 8,
}

GUI._state = GUI._state or {}
local State = GUI._state
State.backdrops = State.backdrops or setmetatable({}, { __mode = "k" })
State.labels = State.labels or setmetatable({}, { __mode = "k" })
State.controls = State.controls or setmetatable({}, { __mode = "k" })
State.checkboxFills = State.checkboxFills or setmetatable({}, { __mode = "k" })
State.sliderThumbs = State.sliderThumbs or setmetatable({}, { __mode = "k" })
State.dropdownRows = State.dropdownRows or setmetatable({}, { __mode = "k" })
State.dropdownArrows = State.dropdownArrows or setmetatable({}, { __mode = "k" })

local BACKDROP = {
  bgFile = "Interface\\Buttons\\WHITE8x8",
  edgeFile = "Interface\\Buttons\\WHITE8x8",
  edgeSize = GUI.Metrics.borderSize,
}

local function GetColor(color)
  if type(color) == "string" then
    return GUI.Colors[color]
  end

  return color
end

local function PaintBackdrop(frame, background, border)
  local bg = GetColor(background) or GUI.Colors.background
  local edge = GetColor(border) or GUI.Colors.border
  frame:SetBackdrop(BACKDROP)
  frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4])
  frame:SetBackdropBorderColor(edge[1], edge[2], edge[3], edge[4])
end

local function SetBackdrop(frame, background, border)
  State.backdrops[frame] = { background = background, border = border }
  PaintBackdrop(frame, background, border)
end

local function SetBorderColor(frame, color)
  local edge = GetColor(color) or GUI.Colors.controlBorder
  frame:SetBackdropBorderColor(edge[1], edge[2], edge[3], edge[4])
end

local function SetTextColor(fontString, color)
  State.labels[fontString] = color
  local text = GetColor(color) or GUI.Colors.text
  fontString:SetTextColor(text[1], text[2], text[3], text[4])
end

local function ApplyFont(fontString, spec)
  local api = _G.PleebUIAPI
  if api and api.ApplyOptionsFont and not spec.font then
    api:ApplyOptionsFont(fontString, spec.role or "body", spec.size)
  else
    fontString:SetFont(spec.font or STANDARD_TEXT_FONT, spec.size or 12, spec.flags or "")
  end
end

local function RegisterSpecialFrame(frameName)
  if not frameName then
    return
  end

  for index = 1, #UISpecialFrames do
    if UISpecialFrames[index] == frameName then
      return
    end
  end

  UISpecialFrames[#UISpecialFrames + 1] = frameName
end

local function FindOptionsWindow(frame)
  local current = frame

  while current do
    if current._pleebGUIOptionsWindow == true then
      return current
    end

    current = current:GetParent()
  end

  return nil
end

local function IsEnabled(control)
  if control._pleebGUIEnabled ~= nil then
    return control._pleebGUIEnabled == true
  end

  if control.IsEnabled then
    return control:IsEnabled() == true
  end

  return true
end

local function ApplyControlTextColor(fontString, color)
  if fontString and fontString.SetTextColor then
    fontString:SetTextColor(color[1], color[2], color[3], color[4])
  end
end

local function PaintControl(control)
  local target = State.controls[control]
  if not target then
    return
  end

  local colors = GUI.Colors
  local background, border, textColor
  if not IsEnabled(control) then
    background, border, textColor = colors.disabledControl, colors.disabledControlBorder, colors.disabledText
  elseif control._pleebGUIPressed then
    background, border, textColor = colors.pressedControl, colors.accent, colors.text
  elseif control._pleebGUIHovered then
    background, border, textColor = colors.hoverControl, colors.hoverBorder, colors.text
  else
    background, border, textColor = colors.control, colors.controlBorder, colors.text
  end

  target:SetBackdropColor(background[1], background[2], background[3], background[4])
  target:SetBackdropBorderColor(border[1], border[2], border[3], border[4])

  ApplyControlTextColor(control.label, textColor)
  ApplyControlTextColor(control.text, textColor)
  ApplyControlTextColor(control.valueText, textColor)
end

local function RegisterControl(control, target)
  State.controls[control] = target
  control:HookScript("OnEnter", function(self)
    self._pleebGUIHovered = true
    PaintControl(self)
  end)
  control:HookScript("OnLeave", function(self)
    self._pleebGUIHovered = nil
    self._pleebGUIPressed = nil
    PaintControl(self)
  end)
  control:HookScript("OnMouseDown", function(self, button)
    if button == "LeftButton" then
      self._pleebGUIPressed = true
      PaintControl(self)
    end
  end)
  control:HookScript("OnMouseUp", function(self)
    self._pleebGUIPressed = nil
    PaintControl(self)
  end)
  PaintControl(control)
end

local function ApplyEnabledVisual(control)
  PaintControl(control)
end

function GUI.RefreshTheme()
  local api = _G.PleebUIAPI
  GUI.Colors = api and api.GetOptionsSkinColors and api:GetOptionsSkinColors() or DEFAULT_COLORS
  local colors = GUI.Colors
  colors.panel = colors.control
  colors.popup = colors.background
  colors.muted = colors.mutedText or { colors.text[1], colors.text[2], colors.text[3], colors.text[4] * 0.72 }
  colors.selected = { colors.accent[1], colors.accent[2], colors.accent[3], 0.20 }
  colors.hoverControl = colors.hoverControl or colors.control
  colors.hoverBorder = colors.hoverBorder or colors.accent
  colors.pressedControl = colors.pressedControl or colors.control
  colors.disabledControl = colors.disabledControl or colors.control
  colors.disabledControlBorder = colors.disabledControlBorder or colors.controlBorder
  colors.disabledText = colors.disabledText or colors.muted

  for frame, style in pairs(State.backdrops) do
    PaintBackdrop(frame, style.background, style.border)
  end
  for fontString, color in pairs(State.labels) do
    SetTextColor(fontString, color)
  end
  for control in pairs(State.controls) do
    PaintControl(control)
  end
  for texture in pairs(State.checkboxFills) do
    texture:SetColorTexture(colors.accent[1], colors.accent[2], colors.accent[3], colors.accent[4])
  end
  for texture in pairs(State.sliderThumbs) do
    texture:SetVertexColor(colors.accent[1], colors.accent[2], colors.accent[3], colors.accent[4])
  end
  for row in pairs(State.dropdownRows) do
    row.selected:SetVertexColor(colors.selected[1], colors.selected[2], colors.selected[3], colors.selected[4])
    row.highlight:SetVertexColor(colors.accent[1], colors.accent[2], colors.accent[3], 0.18)
  end
  for arrow in pairs(State.dropdownArrows) do
    arrow:SetVertexColor(colors.accent[1], colors.accent[2], colors.accent[3], colors.accent[4])
  end

  if GUI.OnThemeRefresh then
    GUI.OnThemeRefresh()
  end
end

function GUI.CloseTransient(ownerWindow)
  local menu = State.openDropdownMenu
  if menu
    and (
      ownerWindow == nil
      or menu._pleebGUIOwnerWindow == ownerWindow
    )
  then
    menu:Hide()
  end

  local keybind = State.activeKeybindControl
  if keybind
    and keybind.CancelCapture
    and (
      ownerWindow == nil
      or keybind._pleebGUIOwnerWindow == ownerWindow
    )
  then
    keybind:CancelCapture()
  end
end

function GUI.CreateLabel(parent, spec)
  spec = spec or {}

  local label = parent:CreateFontString(nil, "OVERLAY")
  if spec.previewFont then
    label:SetFont(STANDARD_TEXT_FONT, spec.size or 12, spec.flags or "")
  else
    ApplyFont(label, spec)
  end
  label:SetText(spec.text or "")
  SetTextColor(label, spec.color or "text")
  label:SetJustifyH(spec.justifyH or "LEFT")

  if spec.justifyV then
    label:SetJustifyV(spec.justifyV)
  end

  if spec.wordWrap ~= nil then
    label:SetWordWrap(spec.wordWrap == true)
  end

  return label
end

function GUI.CreateButton(parent, spec)
  spec = spec or {}

  local button = CreateFrame("Button", spec.name, parent, "BackdropTemplate")
  button:SetSize(spec.width or 120, spec.height or 24)
  SetBackdrop(button, spec.background or "panel", spec.border or "border")

  button.label = GUI.CreateLabel(button, {
    text = spec.text or "",
    role = "button",
    size = spec.textSize or 12,
    color = spec.textColor or "text",
    flags = spec.textFlags or "",
    justifyH = "CENTER",
  })
  button.label:SetPoint("CENTER")

  function button:SetText(value)
    self.label:SetText(value or "")
  end

  local nativeSetEnabled = button.SetEnabled
  function button:SetEnabled(enabled)
    self._pleebGUIEnabled = enabled == true

    if nativeSetEnabled then
      nativeSetEnabled(self, self._pleebGUIEnabled)
    else
      self:EnableMouse(self._pleebGUIEnabled)
    end

    ApplyEnabledVisual(self)
  end

  button:SetScript("OnEnter", function(self)
    if IsEnabled(self) then
      SetBorderColor(self, "accent")
    end
  end)

  button:SetScript("OnLeave", function(self)
    SetBorderColor(self, "border")
  end)

  if spec.onClick then
    button:SetScript("OnClick", spec.onClick)
  end

  RegisterControl(button, button)
  button:SetEnabled(spec.enabled ~= false)

  return button
end

function GUI.CreateCheckbox(parent, spec)
  spec = spec or {}

  local button = CreateFrame("CheckButton", spec.name, parent)
  button:SetSize(spec.width or 180, spec.height or 22)

  button.box = CreateFrame("Frame", nil, button, "BackdropTemplate")
  button.box:SetSize(
    spec.boxSize or GUI.Metrics.checkboxSize,
    spec.boxSize or GUI.Metrics.checkboxSize
  )
  button.box:SetPoint("LEFT", button, "LEFT", 0, 0)
  button.box:EnableMouse(false)
  SetBackdrop(button.box, "control", "border")

  local fillInset = spec.fillInset or GUI.Metrics.checkboxFillInset
  button.fill = button.box:CreateTexture(nil, "ARTWORK")
  button.fill:SetPoint("TOPLEFT", button.box, "TOPLEFT", fillInset, -fillInset)
  button.fill:SetPoint("BOTTOMRIGHT", button.box, "BOTTOMRIGHT", -fillInset, fillInset)
  button.fill:SetColorTexture(
    GUI.Colors.accent[1],
    GUI.Colors.accent[2],
    GUI.Colors.accent[3],
    1
  )
  button.fill:Hide()
  State.checkboxFills[button.fill] = true

  button.label = GUI.CreateLabel(button, {
    text = spec.text or "",
    role = "checkbox",
    size = spec.textSize or 11,
  })
  button.label:SetPoint("LEFT", button.box, "RIGHT", spec.labelSpacing or 6, 0)
  button.label:SetPoint("RIGHT", button, "RIGHT", 0, 0)

  local function RefreshChecked(self)
    self.fill:SetShown(self:GetChecked() == true)
  end

  button:SetScript("OnClick", function(self)
    RefreshChecked(self)

    if spec.onValueChanged then
      spec.onValueChanged(self:GetChecked() == true)
    end
  end)

  button:SetScript("OnEnter", function(self)
    if IsEnabled(self) then
      SetBorderColor(self.box, "accent")
    end
  end)

  button:SetScript("OnLeave", function(self)
    SetBorderColor(self.box, "border")
  end)

  hooksecurefunc(button, "SetChecked", RefreshChecked)

  local nativeSetEnabled = button.SetEnabled
  function button:SetEnabled(enabled)
    self._pleebGUIEnabled = enabled == true

    if nativeSetEnabled then
      nativeSetEnabled(self, self._pleebGUIEnabled)
    else
      self:EnableMouse(self._pleebGUIEnabled)
    end

    ApplyEnabledVisual(self)
  end

  function button:SetValue(value)
    self:SetChecked(value == true)
  end

  function button:GetValue()
    return self:GetChecked() == true
  end

  RegisterControl(button, button.box)
  button:SetEnabled(spec.enabled ~= false)

  return button
end

local function DefaultSliderValue(value, step)
  if step and step >= 1 then
    return math_floor(value + 0.5)
  end

  return value
end

function GUI.CreateSlider(parent, spec)
  spec = spec or {}

  local slider = CreateFrame("Slider", spec.name, parent, "BackdropTemplate")
  slider:SetSize(spec.width or 330, spec.height or GUI.Metrics.sliderHeight)
  slider:SetMinMaxValues(spec.min or 0, spec.max or 100)
  slider:SetValueStep(spec.step or 1)
  slider:SetObeyStepOnDrag(spec.obeyStep ~= false)
  slider:SetOrientation("HORIZONTAL")
  slider:SetThumbTexture("Interface\\Buttons\\WHITE8x8")

  local thumb = slider:GetThumbTexture()
  thumb:SetSize(
    spec.thumbWidth or GUI.Metrics.sliderThumbWidth,
    spec.thumbHeight or GUI.Metrics.sliderThumbHeight
  )
  thumb:SetVertexColor(
    GUI.Colors.accent[1],
    GUI.Colors.accent[2],
    GUI.Colors.accent[3],
    1
  )
  State.sliderThumbs[thumb] = true

  SetBackdrop(slider, "control", "controlBorder")

  slider.label = spec.label or ""
  slider.valueText = GUI.CreateLabel(slider, {
    text = "",
    size = spec.textSize or 11,
  })
  slider.valueText:SetPoint("BOTTOMLEFT", slider, "TOPLEFT", 0, 5)

  local function NormalizeValue(value)
    if spec.valueTransform then
      return spec.valueTransform(value)
    end

    return DefaultSliderValue(value, spec.step or 1)
  end

  local function RefreshLabel(self, value)
    value = NormalizeValue(value)

    if spec.formatValue then
      self.valueText:SetText(spec.formatValue(value, self.label))
    else
      self.valueText:SetText(self.label .. ": " .. tostring(value))
    end

    return value
  end

  slider:SetScript("OnValueChanged", function(self, value)
    local normalized = RefreshLabel(self, value)

    if not self._pleebGUISuppressCallback and spec.onValueChanged then
      spec.onValueChanged(normalized)
    end
  end)

  local nativeSetValue = slider.SetValue
  function slider:SetValue(value, notify)
    local oldSuppress = self._pleebGUISuppressCallback
    self._pleebGUISuppressCallback = notify == false
    nativeSetValue(self, value)
    self._pleebGUISuppressCallback = oldSuppress
  end

  function slider:SetEnabled(enabled)
    self._pleebGUIEnabled = enabled == true
    self:EnableMouse(self._pleebGUIEnabled)
    ApplyEnabledVisual(self)
  end

  function slider:IsEnabled()
    return self._pleebGUIEnabled ~= false
  end

  RegisterControl(slider, slider)
  slider:SetEnabled(spec.enabled ~= false)

  return slider
end

function GUI.CreateEditBox(parent, spec)
  spec = spec or {}

  local label = GUI.CreateLabel(parent, {
    text = spec.label or "",
    size = spec.labelSize or 11,
  })

  local editBox = CreateFrame("EditBox", spec.name, parent, "BackdropTemplate")
  editBox:SetSize(spec.width or 350, spec.height or 24)
  editBox:SetAutoFocus(spec.autoFocus == true)
  editBox:SetMaxLetters(spec.maxLetters or 80)
  ApplyFont(editBox, { role = "body", size = spec.textSize, font = spec.font, flags = spec.textFlags })
  editBox:SetTextInsets(6, 6, 3, 3)
  SetBackdrop(editBox, "control", "controlBorder")

  editBox.label = label

  local function GetCurrentValue()
    if spec.getValue then
      local value = spec.getValue()
      if value ~= nil then
        return tostring(value)
      end
    end

    return ""
  end

  local function NormalizeValue(value)
    if spec.normalizeValue then
      return spec.normalizeValue(value)
    end

    return value
  end

  local function Commit(self)
    if self._pleebGUISuppressCommit then
      return
    end

    local value = NormalizeValue(self:GetText())
    self:SetText(value or "")

    if spec.onCommit then
      spec.onCommit(value)
    end
  end

  editBox:SetScript("OnEnterPressed", function(self)
    self:ClearFocus()
  end)

  editBox:SetScript("OnEditFocusLost", Commit)

  editBox:SetScript("OnEscapePressed", function(self)
    self._pleebGUISuppressCommit = true
    self:SetText(GetCurrentValue())
    self:ClearFocus()
    self._pleebGUISuppressCommit = nil
  end)

  local nativeSetEnabled = editBox.SetEnabled
  function editBox:SetEnabled(enabled)
    self._pleebGUIEnabled = enabled == true

    if nativeSetEnabled then
      nativeSetEnabled(self, self._pleebGUIEnabled)
    else
      self:EnableMouse(self._pleebGUIEnabled)
      self:EnableKeyboard(self._pleebGUIEnabled)
    end

    ApplyEnabledVisual(self)
  end

  function editBox:SetValue(value)
    self._pleebGUISuppressCommit = true
    self:SetText(value or "")
    self._pleebGUISuppressCommit = nil
  end

  RegisterControl(editBox, editBox)
  editBox:SetEnabled(spec.enabled ~= false)

  return editBox
end

function GUI.CreateColorSwatch(parent, spec)
  spec = spec or {}

  local label = GUI.CreateLabel(parent, {
    text = spec.label or "",
    size = spec.labelSize or 11,
  })

  local button = CreateFrame("Button", spec.name, parent, "BackdropTemplate")
  button:SetSize(spec.width or 30, spec.height or 20)
  SetBackdrop(button, "control", "border")

  button.label = label
  button.swatch = button:CreateTexture(nil, "ARTWORK")
  button.swatch:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
  button.swatch:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)
  button.swatch:SetTexture("Interface\\Buttons\\WHITE8x8")

  button:SetScript("OnEnter", function(self)
    if IsEnabled(self) then
      SetBorderColor(self, "accent")
    end
  end)

  button:SetScript("OnLeave", function(self)
    SetBorderColor(self, "border")
  end)

  if spec.onClick then
    button:SetScript("OnClick", spec.onClick)
  end

  local nativeSetEnabled = button.SetEnabled
  function button:SetEnabled(enabled)
    self._pleebGUIEnabled = enabled == true

    if nativeSetEnabled then
      nativeSetEnabled(self, self._pleebGUIEnabled)
    else
      self:EnableMouse(self._pleebGUIEnabled)
    end

    ApplyEnabledVisual(self)
  end

  function button:SetColor(r, g, b, a)
    self.swatch:SetVertexColor(r, g, b, a or 1)
  end

  RegisterControl(button, button)
  button:SetEnabled(spec.enabled ~= false)

  return button
end

function GUI.OpenColorPicker(spec)
  spec = spec or {}

  local picker = _G.ColorPickerFrame
  local oldR = spec.r or 1
  local oldG = spec.g or 1
  local oldB = spec.b or 1

  local function ApplySelectedColor()
    local r, g, b = picker:GetColorRGB()

    if spec.onColorChanged then
      spec.onColorChanged(r, g, b)
    end
  end

  picker:SetupColorPickerAndShow({
    r = oldR,
    g = oldG,
    b = oldB,
    hasOpacity = false,
    swatchFunc = ApplySelectedColor,
    cancelFunc = function()
      if spec.onCancel then
        spec.onCancel(oldR, oldG, oldB)
      end
    end,
  })
end

function GUI.CreateDropdown(parent, spec)
  spec = spec or {}

  local label = GUI.CreateLabel(parent, {
    text = spec.label or "",
    size = spec.labelSize or 11,
  })

  local button = CreateFrame("Button", spec.name, parent, "BackdropTemplate")
  button:SetSize(
    spec.width or 240,
    spec.height or GUI.Metrics.dropdownHeight
  )
  SetBackdrop(button, "control", "border")

  button.label = label
  button.text = GUI.CreateLabel(button, {
    text = "",
    size = spec.textSize or 13,
    previewFont = spec.getPreviewFontPath ~= nil,
  })
  button.text:SetPoint("LEFT", button, "LEFT", 8, 0)
  button.text:SetPoint("RIGHT", button, "RIGHT", -28, 0)
  button.text:SetJustifyH("LEFT")

  local arrow = button:CreateTexture(nil, "ARTWORK")
  arrow:SetSize(16, 16)
  arrow:SetPoint("RIGHT", button, "RIGHT", -6, 0)
  arrow:SetAtlas("CovenantSanctum-Renown-Arrow")
  arrow:SetRotation(math.pi / 2)
  State.dropdownArrows[arrow] = true
  button.arrow = arrow

  local menu = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  button.menu = menu

  menu._pleebGUIOwnerWindow = FindOptionsWindow(parent)
  menu:SetWidth(spec.width or 240)
  menu:SetFrameStrata("TOOLTIP")
  menu:SetFrameLevel(1000)
  menu:EnableMouse(true)
  menu:Hide()
  SetBackdrop(menu, "popup", "border")

  local scroll = CreateFrame(
    "ScrollFrame",
    nil,
    menu,
    "UIPanelScrollFrameTemplate"
  )
  scroll:SetPoint("TOPLEFT", menu, "TOPLEFT", 4, -4)
  scroll:SetPoint("BOTTOMRIGHT", menu, "BOTTOMRIGHT", -24, 4)

  local content = CreateFrame("Frame", nil, scroll)
  content:SetWidth((spec.width or 240) - 30)
  content:SetHeight(1)
  scroll:SetScrollChild(content)

  button.entries = spec.entries or {}
  button.rows = {}
  button.scroll = scroll
  button.scrollContent = content

  local function HideMenu()
    menu:Hide()
  end

  menu:SetScript("OnHide", function()
    if State.openDropdownMenu == menu then
      State.openDropdownMenu = nil
    end
  end)

  function button:SetValue(value)
    self.value = value

    local displayText = value
    if spec.getDisplayText then
      displayText = spec.getDisplayText(value)
    end

    self.text:SetText(displayText or "")

    if spec.getPreviewFontPath then
      self.text:SetFont(
        spec.getPreviewFontPath(value) or STANDARD_TEXT_FONT,
        spec.textSize or 13,
        ""
      )
    else
      ApplyFont(self.text, { role = "body", size = spec.textSize })
    end

    if menu:IsShown() then
      self:RefreshEntries()
    end
  end

  function button:RefreshEntries()
    local entries = self.entries or {}
    local count = #entries
    local rowHeight = spec.rowHeight or GUI.Metrics.dropdownRowHeight
    local maxVisibleRows = spec.maxVisibleRows or GUI.Metrics.dropdownVisibleRows
    local visibleRows = math_min(count, maxVisibleRows)

    menu:SetHeight((math_max(visibleRows, 1) * rowHeight) + 8)
    content:SetHeight(math_max(count * rowHeight, 1))

    for index = 1, count do
      local entry = entries[index]
      local row = self.rows[index]

      if not row then
        row = CreateFrame("Button", nil, content)
        self.rows[index] = row

        row:SetHeight(rowHeight)

        row.text = GUI.CreateLabel(row, {
          text = "",
          size = spec.textSize or 13,
          previewFont = spec.getPreviewFontPath ~= nil,
        })
        row.text:SetPoint("LEFT", row, "LEFT", 6, 0)
        row.text:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.text:SetJustifyH("LEFT")

        row.selected = row:CreateTexture(nil, "BACKGROUND")
        row.selected:SetAllPoints(row)
        row.selected:SetTexture("Interface\\Buttons\\WHITE8x8")
        row.selected:SetVertexColor(
          GUI.Colors.selected[1],
          GUI.Colors.selected[2],
          GUI.Colors.selected[3],
          GUI.Colors.selected[4]
        )
        row.selected:Hide()

        row.highlight = row:CreateTexture(nil, "BACKGROUND", nil, 1)
        row.highlight:SetAllPoints(row)
        row.highlight:SetTexture("Interface\\Buttons\\WHITE8x8")
        row.highlight:SetVertexColor(
          GUI.Colors.accent[1],
          GUI.Colors.accent[2],
          GUI.Colors.accent[3],
          0.18
        )
        row.highlight:Hide()
        State.dropdownRows[row] = true

        row:SetScript("OnEnter", function(self)
          self.highlight:Show()
        end)

        row:SetScript("OnLeave", function(self)
          self.highlight:Hide()
        end)

        row:SetScript("OnClick", function(self)
          HideMenu()

          if spec.onSelect then
            spec.onSelect(self.value)
          end
        end)
      end

      row:ClearAllPoints()
      row:SetPoint(
        "TOPLEFT",
        content,
        "TOPLEFT",
        0,
        -((index - 1) * rowHeight)
      )
      row:SetPoint("RIGHT", content, "RIGHT", 0, 0)

      row.value = entry.value
      row.text:SetText(entry.label or tostring(entry.value or ""))
      row.selected:SetShown(entry.value == self.value)

      local rowFontPath = entry.fontPath
      if not rowFontPath and spec.getEntryFontPath then
        rowFontPath = spec.getEntryFontPath(entry)
      end

      if rowFontPath then
        row.text:SetFont(rowFontPath, spec.textSize or 13, "")
      else
        ApplyFont(row.text, { role = "body", size = spec.textSize })
      end
      row:Show()
    end

    for index = count + 1, #self.rows do
      self.rows[index]:Hide()
    end
  end

  function button:IsMenuShown()
    return menu:IsShown()
  end

  function button:CloseMenu()
    HideMenu()
  end

  local nativeSetEnabled = button.SetEnabled
  function button:SetEnabled(enabled)
    self._pleebGUIEnabled = enabled == true

    if nativeSetEnabled then
      nativeSetEnabled(self, self._pleebGUIEnabled)
    else
      self:EnableMouse(self._pleebGUIEnabled)
    end

    if not self._pleebGUIEnabled then
      HideMenu()
    end

    ApplyEnabledVisual(self)
  end

  button:SetScript("OnEnter", function(self)
    if IsEnabled(self) then
      SetBorderColor(self, "accent")
    end
  end)

  button:SetScript("OnLeave", function(self)
    SetBorderColor(self, "border")
  end)

  button:SetScript("OnClick", function(self)
    if not IsEnabled(self) then
      return
    end

    if menu:IsShown() then
      HideMenu()
      return
    end

    if State.openDropdownMenu and State.openDropdownMenu ~= menu then
      State.openDropdownMenu:Hide()
    end

    self:RefreshEntries()

    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -2)

    State.openDropdownMenu = menu
    menu:Show()
  end)

  RegisterControl(button, button)
  button:SetEnabled(spec.enabled ~= false)

  return button
end

local function CaptureStandalonePlacement(frame)
  if frame.embedded == true then
    return
  end

  local point, relativeTo, relativePoint, x, y = frame:GetPoint(1)
  frame._pleebGUIStandalonePoint = {
    point = point,
    relativeTo = relativeTo,
    relativePoint = relativePoint,
    x = x,
    y = y,
  }
end

function GUI.CreateOptionsWindow(spec)
  spec = spec or {}

  local frame = CreateFrame(
    "Frame",
    spec.name,
    spec.parent or UIParent,
    "BackdropTemplate"
  )

  frame._pleebGUISpec = spec
  frame._pleebGUIOptionsWindow = true
  frame:SetSize(spec.width or 500, spec.height or 650)
  frame:SetPoint(spec.point or "CENTER")
  frame:SetFrameStrata(spec.frameStrata or "DIALOG")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:Hide()
  SetBackdrop(frame, "background", "border")

  local inset = GUI.Metrics.outerInset
  local header = CreateFrame("Frame", nil, frame, "BackdropTemplate")
  header:SetPoint("TOPLEFT", frame, "TOPLEFT", inset, -inset)
  header:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -inset, -inset)
  header:SetHeight(spec.headerHeight or GUI.Metrics.headerHeight)
  header:EnableMouse(true)
  header:RegisterForDrag("LeftButton")
  SetBackdrop(header, "panel", "border")

  header:SetScript("OnDragStart", function()
    if frame.embedded == true then
      return
    end

    if InCombatLockdown() then
      return
    end

    frame:StartMoving()
  end)

  header:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    CaptureStandalonePlacement(frame)
  end)

  local icon
  if spec.icon then
    icon = header:CreateTexture(nil, "ARTWORK")
    icon:SetSize(
      spec.iconSize or GUI.Metrics.headerIconSize,
      spec.iconSize or GUI.Metrics.headerIconSize
    )
    icon:SetPoint(
      "LEFT",
      header,
      "LEFT",
      spec.iconInset or GUI.Metrics.headerIconInset,
      0
    )
    icon:SetTexture(spec.icon)

    local texCoord = spec.iconTexCoord or { 0.08, 0.92, 0.08, 0.92 }
    icon:SetTexCoord(texCoord[1], texCoord[2], texCoord[3], texCoord[4])
  end

  local title = GUI.CreateLabel(header, {
    text = spec.title or "",
    role = "title",
    size = spec.titleSize or GUI.Metrics.titleSize,
    color = "accent",
  })

  if icon then
    title:SetPoint("TOPLEFT", icon, "TOPRIGHT", 12, -2)
  else
    title:SetPoint("TOPLEFT", header, "TOPLEFT", 14, -14)
  end

  local description = GUI.CreateLabel(header, {
    text = spec.description or "",
    size = spec.descriptionSize or GUI.Metrics.descriptionSize,
    color = "muted",
  })
  description:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -7)

  local close = GUI.CreateButton(header, {
    text = "×",
    width = GUI.Metrics.closeButtonSize,
    height = GUI.Metrics.closeButtonSize,
    onClick = function()
      frame:Hide()
    end,
  })
  close:SetPoint("TOPRIGHT", header, "TOPRIGHT", -10, -10)

  local footer
  if spec.footerLeft or spec.footerRight then
    footer = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    footer:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", inset, inset)
    footer:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
    footer:SetHeight(spec.footerHeight or GUI.Metrics.footerHeight)
    SetBackdrop(footer, "panel", "border")

    if spec.footerLeft then
      footer.leftText = GUI.CreateLabel(footer, {
        text = spec.footerLeft,
        size = 11,
        color = "muted",
      })
      footer.leftText:SetPoint("LEFT", footer, "LEFT", 12, 0)
    end

    if spec.footerRight then
      footer.rightText = GUI.CreateLabel(footer, {
        text = spec.footerRight,
        size = 11,
        color = "muted",
      })
      footer.rightText:SetPoint("RIGHT", footer, "RIGHT", -12, 0)
    end
  end

  local content = CreateFrame("Frame", nil, frame)
  content:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, 0)

  if footer then
    content:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", 0, 0)
  else
    content:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -inset, inset)
  end

  frame.header = header
  frame.icon = icon
  frame.title = title
  frame.description = description
  frame.closeButton = close
  frame.footer = footer
  frame.content = content

  frame.puiHeader = header
  frame.puiCloseButton = close

  frame:SetScript("OnShow", function(self)
    if spec.onShow then
      spec.onShow(self)
    end
  end)

  frame:SetScript("OnHide", function(self)
    GUI.CloseTransient(self)

    if spec.onHide then
      spec.onHide(self)
    end
  end)

  if spec.registerEscape ~= false then
    RegisterSpecialFrame(frame:GetName())
  end

  CaptureStandalonePlacement(frame)

  return frame
end

function GUI.RestoreStandalone(frame)
  if frame.embedded ~= true then
    return false
  end

  local spec = frame._pleebGUISpec or {}
  frame.embedded = nil
  frame:SetParent(UIParent)
  frame:SetFrameStrata(spec.frameStrata or "DIALOG")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:ClearAllPoints()
  frame:SetSize(spec.width or 500, spec.height or 650)

  local saved = frame._pleebGUIStandalonePoint
  if saved and saved.point then
    frame:SetPoint(
      saved.point,
      saved.relativeTo,
      saved.relativePoint,
      saved.x,
      saved.y
    )
  else
    frame:SetPoint(spec.point or "CENTER")
  end

  frame.header:EnableMouse(true)
  frame.closeButton:Show()
  GUI.RefreshTheme()

  return true
end

function GUI.OpenStandalone(frame)
  GUI.RestoreStandalone(frame)
  frame:Show()
  frame:Raise()
end

function GUI.ToggleStandalone(frame)
  local restored = GUI.RestoreStandalone(frame)

  if frame:IsShown() and not restored then
    frame:Hide()
    return false
  end

  frame:Show()
  frame:Raise()
  return true
end

function GUI.Mount(frame, host)
  if frame.embedded ~= true then
    CaptureStandalonePlacement(frame)
  end

  frame.embedded = true
  frame:SetParent(host)
  frame:SetFrameStrata(host:GetFrameStrata())
  frame:SetFrameLevel(host:GetFrameLevel() + 1)
  frame:SetToplevel(false)
  frame:SetClampedToScreen(false)
  frame:SetMovable(false)
  frame:ClearAllPoints()
  frame:SetAllPoints(host)
  frame.header:EnableMouse(false)
  frame.closeButton:Hide()
  GUI.RefreshTheme()
  frame:Show()

  return frame
end

function GUI.Close(frame)
  if frame then
    frame:Hide()
  end
end

GUI.RefreshTheme()

local skinAPI = _G.PleebUIAPI
if skinAPI and skinAPI.RegisterOptionsThemeListener then
  skinAPI:RegisterOptionsThemeListener(GUI, GUI.RefreshTheme)
end
