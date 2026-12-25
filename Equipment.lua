local _, ns = ...
if not ns.Client.IsForever then return end

local Equipment = {}
ns.Equipment = Equipment
local P = ns.Pleebug and ns.Pleebug:DropIn({})

local bonuses, sets = {}, {}
local function Bonus(key, ...)
  for i = 1, select("#", ...) do
    local id = select(i, ...)
    local matches = bonuses[id] or {}
    matches[key] = true
    bonuses[id] = matches
  end
end

Bonus("Forest", 18470, 19120, 21565, 21566, 21567, 21568, 270225, 270226, 270275, 270276, 271903,
  271904, 271905, 271906, 272059, 272060, 272061, 272062, 277910, 278211, 278480, 279891,
  279892, 287043)
Bonus("Marsh", 12930, 278250, 286982)
Bonus("Wasteland", 11302, 20512, 277950, 278253)
Bonus("Desert", 274648, 277844, 286556)
Bonus("Snow", 249469, 274760, 278223, 278224, 278316, 278611, 278656)
Bonus("Mountain", 11819, 278268, 278915, 278920)
Bonus("Haunted", 11302, 18472, 20512, 278433, 278450)
Bonus("Underground", 18469)
Bonus("City", 13966, 14557, 19287, 272440, 274386, 279863)
Bonus("Volcanic", 249470)

Bonus("Elwynn Forest", 2042)
Bonus("Westfall", 2042)
Bonus("Redridge Mountains", 2042)
Bonus("The Deadmines", 2042)
Bonus("Silverpine Forest", 251533, 251534, 6321)
Bonus("Hillsbrad Foothills", 251533, 251534)
Bonus("Tirisfal Glades", 6321)
Bonus("Shadowfang Keep", 6321)
Bonus("The Barrens", 6693)
Bonus("Thousand Needles", 6693)
Bonus("Razorfen Kraul", 6693)
Bonus("Razorfen Downs", 6693)
Bonus("Dustwallow Marsh", 285089)
Bonus("Swamp of Sorrows", 285089)
Bonus("Mount Hyjal", 281598)
Bonus("Hyjal Summit", 281598)
Bonus("Battle Ring", 18706, 19024)
Bonus("The Maul", 18706, 19024)

-- Numeric keys are the creature type IDs returned by UnitCreatureType.
Bonus(1, 1465, 3566, 4771, 6314, 7756, 8180, 10727, 11628, 11629, 11906, 11907,
  12709, 15782, 15783, 16658, 19991, 22314, 217314, 272998, 274292, 274609, 275008,
  275296, 276338, 278222, 278278, 278390, 278410, 278460, 278487, 278537, 278544, 278659,
  278668, 278960, 278963, 279910, 284199, 284573, 285100, 286534, 286568, 286613, 287037,
  287043, 287060, 287064, 287071, 291869) -- Beast
Bonus(2, 10796, 12061, 12082, 12463, 17064, 18348, 22268, 22336, 228165, 278394, 278461,
  278473, 278476, 282085, 282778, 289302) -- Dragonkin
Bonus(3, 10659, 10696, 10697, 10698, 13044, 18394, 18467, 18471, 18473, 18715, 23206,
  23207, 275742, 276337, 276786, 278209, 278264, 278266, 278395, 278511, 278524, 278670,
  278678, 278925, 278964, 278969, 278990, 280206, 280573, 284708,
  287035, 287077) -- Demon
Bonus(4, 2169, 5444, 9391, 11745, 18310, 18323, 278214, 278217, 278227, 278251, 278419,
  278421, 278454, 278918, 278919, 278937, 279835, 279836, 280071, 286552, 286658) -- Elemental
Bonus(5, 278614) -- Giant
Bonus(6, 867, 6695, 7731, 10573, 10758, 10805, 11920, 13017, 13209, 13243, 13246,
  13249, 13382, 13954, 13957, 14537, 18346, 18420, 18481, 18737, 18758, 19812,
  23078, 23081, 23082, 23084, 23206, 23207, 249397, 273049, 273817, 275347, 276398,
  276403, 276419, 278217, 278221, 278229, 278254, 278260, 278435, 278440, 278449, 278504,
  279864, 279880, 279885, 279888, 280206, 284072, 284091, 287000) -- Undead
Bonus(7, 7683, 10570, 10787, 12000, 13019, 18204, 18205, 18465, 18484, 18502, 18520,
  18694, 22322, 273033, 273456, 273809, 274385, 275007, 275040, 276738, 278478, 278541,
  278553, 278555, 278655, 278944, 278976, 278980, 279833, 279893, 279899, 284231, 284702, 285095, 285328, 286568, 286590,
  286641, 287006, 287072) -- Humanoid
Bonus(9, 7506, 9446, 18537, 275700) -- Mechanical

Bonus("Aquatic", 9467, 18324, 19289, 274963)
Bonus("Canine", 10627)
Bonus("Dark Iron Dwarf", 11625)
Bonus("Dinosaur", 280032)
Bonus("Dwarf", 11815)
Bonus("Earth Elemental", 6953, 8708, 9418, 17733, 17943, 18388)
Bonus("Fire Elemental", 6953, 8708)
Bonus("Night Elf", 278304)
Bonus("NightElf", 278304)
Bonus("Furbolg", 269741)
Bonus("Gnome", 10645)
Bonus("Golem", 9418, 17733, 17943, 18388)
Bonus("Hyaenidae", 10627)
Bonus("Hyena", 10627)
Bonus("Mountain Giant", 8708)
Bonus("Murloc", 273840)
Bonus("Naga", 1404, 3078, 260205)
Bonus("Ogre", 13198, 13965, 275009)
Bonus("Orc", 11684, 11816, 13198, 13965, 22321)
Bonus("Plant", 744, 11750, 13171, 18498, 18538, 274265, 274270, 274271, 274759, 278217)
Bonus("Qiraji", 274641)
Bonus("Satyr", 260205)
Bonus("Serpentine", 274609)
Bonus("Silithid", 274641)
Bonus("Swine", 10758, 10760, 274152)
Bonus("Titan-forged", 9418, 17733, 17943, 18388)
Bonus("Troll", 9372, 9477, 10455, 11816)
Bonus("Winged", 278461)
Bonus("Wolf", 10627, 267369)
Bonus("Worgen", 267369, 273643)

-- Each pair represents two item IDs for the same set slot.
local function SetBonus(key, required, ...)
  local set = { required = required, ... }
  for index, piece in ipairs(set) do
    if type(piece) == "number" then
      piece = { piece }
      set[index] = piece
    end
    for _, id in ipairs(piece) do
      -- A piece with its own matching effect is useful without the set.
      if not bonuses[id] then sets[id] = set end
      Bonus(key, id)
    end
  end
  return set
end

SetBonus("Haunted", 4, 271207, 271214, 286978, 286979, 286980)
Bonus("Wasteland", 271207, 271214, 286978, 286979, 286980)
SetBonus("City", 4, 273044, 273051, 286987, 286988, 286989)
SetBonus("City", 4, 275005, 275006, 287012, 287013, 287014)
SetBonus("Marsh", 5, 276741, 276746, 287019, 287020, 287021)
SetBonus(7, 2, 18202, 18203, 18204, 18205)
SetBonus(7, 3, 10399, 10400, 10401, 10402, 10403)
SetBonus(6, 3, 10328, 10329, 10330, 10331, 10332, 10333).nextRequired = 4
SetBonus(4, 4, 280450, 280455, {280453, 273904}, {280451, 273905}, {280454, 273906}, {280452, 273907})
SetBonus(7, 4, 280877, 280879, {280872, 273928}, {280875, 273929}, {280876, 273930}, {280878, 273931})
SetBonus(3, 4, 280883, 280887, {280886, 273940}, {280888, 273941}, {280882, 273942}, {280889, 273943})
SetBonus(1, 4, 280896, 280898, {280895, 273900}, {280893, 273901}, {280897, 273902}, {280894, 273903})
SetBonus(7, 4, 280902, 280904, {280901, 273944}, {280899, 273945}, {280903, 273946}, {280900, 273947})
SetBonus(6, 4, 280919, 280924, {280922, 273920}, {280920, 273921}, {280923, 273922}, {280921, 273923})
SetBonus(6, 4, 280928, 280930, {280927, 273908}, {280925, 273909}, {280929, 273910}, {280926, 273911})
SetBonus(4, 4, 280955, 280957, {280954, 273932}, {280952, 273933}, {280956, 273934}, {280953, 273935})
SetBonus(4, 4, 280961, 280963, {280960, 276538}, {280958, 276539}, {280962, 276540}, {280959, 276541})
SetBonus(3, 4, 280998, 281000, {281001, 273884}, {281003, 273885}, {280999, 273886}, {281002, 273887})
SetBonus(3, 4, 280992, 280994, {280995, 273888}, {280997, 273889}, {280993, 273890}, {280996, 273891})

local events = CreateFrame("Frame")
local bags, dirty, carried = {}, {}, {}
local biomeNotice, bossNotice = {}, {}
local biomeEnabled, bossEnabled, trinketsOnly, lastBoss
local waiting, unavailable = {}, {}
local notices = { biomeNotice, bossNotice }

local function RefreshBags()
  if not next(dirty) or InCombatLockdown() then return end
  for bag in pairs(dirty) do
    local contents = bags[bag]
    wipe(contents)
    local slots = C_Container.GetContainerNumSlots(bag)
    if canaccessvalue(slots) then
      for slot = 1, slots do
        local id = C_Container.GetContainerItemID(bag, slot)
        if canaccessvalue(id) and id and bonuses[id] then contents[id] = true end
      end
    end
  end
  wipe(dirty)
  wipe(carried)
  for _, contents in pairs(bags) do
    for id in pairs(contents) do carried[id] = true end
  end
end
if P then RefreshBags = P:Def("RefreshBags", RefreshBags) end

local function PositionNotices()
  local anchor = ns.Biomes.BannerAnchor()
  local offset = -34
  for _, notice in ipairs(notices) do
    if notice.timer then
      notice.frame:ClearAllPoints()
      notice.frame:SetPoint("TOP", anchor, "BOTTOM", 0, offset)
      anchor, offset = notice.text, -8
    end
  end
end

local function ClearNotice(notice)
  if notice.retry then
    notice.retry = nil
    if not biomeNotice.retry and not bossNotice.retry and next(waiting) then
      events:UnregisterEvent("ITEM_DATA_LOAD_RESULT")
      wipe(waiting)
    end
  end
  if notice.timer then
    notice.timer:Cancel()
    notice.timer = nil
    notice.frame:Hide()
    PositionNotices()
  end
end

local function ShowNotice(notice, heading, lines)
  if not notice.frame then
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetFrameStrata("MEDIUM")
    frame:SetSize(540, 1)
    local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    text:SetWidth(540)
    text:SetPoint("TOP")
    text:SetJustifyH("CENTER")
    text:SetShadowOffset(1, -1)
    notice.frame, notice.text = frame, text
  end
  notice.text:SetText(heading .. "\n|cffffffff" .. table.concat(lines, "\n") .. "|r")
  notice.timer = C_Timer.NewTimer(6, function()
    notice.timer = nil
    notice.frame:Hide()
    PositionNotices()
  end)
  PositionNotices()
  notice.frame:Show()
end
if P then ShowNotice = P:Def("ShowNotice", ShowNotice) end

local function MeetsRequirements(id)
  local equippable = C_Item.IsEquippableItem(id)
  if not canaccessvalue(equippable) or not equippable then return false end
  local usable = C_PlayerInfo.CanUseItem(id)
  return canaccessvalue(usable) and usable
end

local function AppendSet(lines, set, eligible)
  local equipped, available = 0, {}
  for _, piece in ipairs(set) do
    local candidate
    for _, id in ipairs(piece) do
      local worn = C_Item.IsEquippedItem(id)
      if not canaccessvalue(worn) then return end
      if worn then
        equipped = equipped + 1
        candidate = nil
        break
      end
      if eligible[id] and not candidate then candidate = id end
    end
    if candidate then available[#available + 1] = candidate end
  end
  local required = set.required
  if equipped >= required then required = set.nextRequired end
  if not required or equipped >= required or equipped + #available < required then return end
  for _, id in ipairs(available) do
    if sets[id] then lines[#lines + 1] = eligible[id] .. " (" .. required .. "-piece bonus)" end
  end
end

local function Matches(id, keys, zone)
  local rules = bonuses[id]
  if not rules then return false end
  if zone and rules[zone] then return true end
  for _, key in ipairs(keys) do
    if rules[key] then return true end
  end
  return false
end

Equipment.Matches = Matches

local function CollectMatches(keys, zone)
  RefreshBags()
  local eligible, loading
  for id in pairs(carried) do
    if not unavailable[id] and Matches(id, keys, zone) then
      local worn = C_Item.IsEquippedItem(id)
      if canaccessvalue(worn) and not worn then
        local name, _, _, _, level, _, _, _, slot, icon = C_Item.GetItemInfo(id)
        if canaccessallvalues(name, level, slot, icon) then
          if not name then
            loading = true
            if not waiting[id] then
              waiting[id] = true
              events:RegisterEvent("ITEM_DATA_LOAD_RESULT")
              C_Item.RequestLoadItemDataByID(id)
            end
          elseif (not trinketsOnly or slot == "INVTYPE_TRINKET") and MeetsRequirements(id) then
            local playerLevel = UnitLevel("player")
            if canaccessvalue(playerLevel) and playerLevel >= level then
              eligible = eligible or {}
              eligible[id] = "|T" .. icon .. ":18:18|t " .. name
            end
          end
        end
      end
    end
  end
  if loading or not eligible then return nil, loading end
  local lines, checked = {}, {}
  for id, line in pairs(eligible) do
    local set = sets[id]
    if not set then
      lines[#lines + 1] = line
    elseif not checked[set] then
      checked[set] = true
      AppendSet(lines, set, eligible)
    end
  end
  if #lines > 0 then
    table.sort(lines)
    return lines
  end
end
if P then CollectMatches = P:Def("CollectMatches", CollectMatches) end

local function LocationChanged(location)
  if not biomeEnabled then return end
  ClearNotice(biomeNotice)
  if not location or InCombatLockdown() then return end
  local lines, loading = CollectMatches(location.keys, location.zone)
  if loading then
    biomeNotice.retry = location
  elseif lines then
    local heading = "Biome gear in your bags"
    if not ns.Biomes.bannerEnabled then
      heading = location.text .. "\n" .. heading
    end
    ShowNotice(biomeNotice, heading, lines)
  end
end
if P then LocationChanged = P:Def("Equipment.LocationChanged", LocationChanged) end

local targets = CreateFrame("Frame")
local targetListener
local keys = {}

local function EligibleBoss(guid, known)
  if not canaccessvalue(guid) or not guid or guid == lastBoss then return false end
  if not known then
    local boss = UnitIsBossMob("target")
    if not canaccessvalue(boss) then return false end
    if not boss then
      local classification = UnitClassification("target")
      if not canaccessvalue(classification) or classification ~= "worldboss" then return false end
    end
  end
  local dead = UnitIsDead("target")
  return canaccessvalue(dead) and not dead
end

local function UpdateTarget(checkBoss)
  if checkBoss then bossNotice.retry = nil end
  local notify = checkBoss and bossEnabled and not InCombatLockdown()
  if not targetListener and not notify then return end

  wipe(keys)
  local exists = UnitExists("target")
  local readable = canaccessvalue(exists)
  if readable and not exists then
    if targetListener then targetListener(nil, nil, keys) end
    return
  end
  local guid = UnitGUID("target")
  local known, subtype, raidType = ns.BossTypes.Lookup(guid)
  notify = notify and readable and EligibleBoss(guid, known)
  if not targetListener and not notify then return end

  local kind, id = ns.BossTypes.CreatureType("target", raidType)
  if not canaccessallvalues(kind, id) then
    if targetListener then targetListener(kind, nil, keys) end
    return
  end
  local detail = subtype
  if kind and kind ~= "" then
    local family = UnitCreatureFamily("target")
    if not detail then detail = family end
    local raceName, race
    if id == 7 then
      raceName, race = UnitRace("target")
      if canaccessvalue(detail) and (not detail or detail == "") then detail = raceName end
    end
    -- A boss identified by a readable GUID already has a verified type.
    local matchType = raidType or (readable and id)
    if matchType then
      keys[1], keys[2] = matchType, subtype
      if canaccessvalue(family) and family and family ~= "" then keys[#keys + 1] = family end
      if subtype == "Dark Iron Dwarf" then keys[#keys + 1] = "Dwarf" end
      if canaccessvalue(race) and race and race ~= "" then keys[#keys + 1] = race end
    end
  end
  if targetListener then targetListener(kind, detail, keys) end
  if not notify or not keys[1] then return end
  local lines, loading = CollectMatches(keys)
  if loading then
    bossNotice.retry = true
  elseif lines then
    lastBoss = guid
    local title = subtype and (kind .. " · " .. subtype) or kind
    ShowNotice(bossNotice, "|cffc99aff" .. title .. "|r gear in your bags", lines)
  end
end

local function ClearNotices()
  ClearNotice(biomeNotice)
  ClearNotice(bossNotice)
  wipe(unavailable)
end

local function MarkAllBags()
  for bag = 0, NUM_BAG_SLOTS do
    bags[bag] = bags[bag] or {}
    dirty[bag] = true
  end
end

local function OnTargetEvent(_, event)
  if event == "PLAYER_TARGET_CHANGED" then
    if bossNotice.retry or bossNotice.timer then ClearNotice(bossNotice) end
    UpdateTarget(true)
  elseif event == "PLAYER_ENTERING_WORLD" then
    if biomeEnabled or bossEnabled then
      ClearNotices()
      lastBoss = nil
      MarkAllBags()
    end
    UpdateTarget(true)
  else
    UpdateTarget(false)
  end
end
if P then OnTargetEvent = P:Def("OnTargetEvent", OnTargetEvent) end
targets:SetScript("OnEvent", OnTargetEvent)

local function ConfigureTargetEvents()
  targets:UnregisterAllEvents()
  if targetListener or bossEnabled or biomeEnabled then targets:RegisterEvent("PLAYER_ENTERING_WORLD") end
  if targetListener or bossEnabled then targets:RegisterEvent("PLAYER_TARGET_CHANGED") end
  if targetListener then
    targets:RegisterUnitEvent("UNIT_NAME_UPDATE", "target")
    targets:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
    targets:RegisterEvent("PLAYER_REGEN_DISABLED")
    targets:RegisterEvent("PLAYER_REGEN_ENABLED")
  end
end

local function OnEquipmentEvent(_, event, id, success)
  if event == "PLAYER_REGEN_DISABLED" then
    ClearNotices()
  elseif event == "PLAYER_REGEN_ENABLED" then
    lastBoss = nil
    RefreshBags()
  elseif event == "BAG_UPDATE" then
    if canaccessvalue(id) and bags[id] then dirty[id] = true end
  elseif event == "BAG_UPDATE_DELAYED" then
    RefreshBags()
  elseif event == "PLAYER_EQUIPMENT_CHANGED" then
    ClearNotices()
  elseif event == "ITEM_DATA_LOAD_RESULT" and canaccessallvalues(id, success) and waiting[id] then
    waiting[id] = nil
    if not success then unavailable[id] = true end
    if next(waiting) then return end
    events:UnregisterEvent("ITEM_DATA_LOAD_RESULT")
    if biomeNotice.retry then LocationChanged(biomeNotice.retry) end
    if bossNotice.retry then UpdateTarget(true) end
  end
end
if P then OnEquipmentEvent = P:Def("OnEquipmentEvent", OnEquipmentEvent) end
events:SetScript("OnEvent", OnEquipmentEvent)

local bonusAuras = {
  [19120] = { "Forest", 1317999, 1287704 },
  [270275] = { "Forest", 1317999, 1287704 },
  [270225] = { "Forest", 1318002, 1318003 },
  [270276] = { "Forest", 1318002, 1318003 },
  [18470] = { "Forest", 1318478 },
  [21566] = { "Forest", 1315971 },
  [21565] = { "Forest", 1317444 },
  [21568] = { "Forest", 1315990 },
  [21567] = { "Forest", 1317442 },
  [271905] = { "Forest", 1316054 },
  [271903] = { "Forest", 1318132 },
  [272059] = { "Forest", 1316056 },
  [272061] = { "Forest", 1318125 },
  [271904] = { "Forest", 1316058 },
  [271906] = { "Forest", 1318103 },
  [272062] = { "Forest", 1316052 },
  [272060] = { "Forest", 1318130 },
  [279892] = { "Forest", 1308531 },
  [278211] = { "Forest", 1306076 },
  [278480] = { "Forest", 1308022 },
  [12930] = { "Marsh", 1318327 },
  [278250] = { "Marsh", 1306672 },
  [278253] = { "Wasteland", 1306632 },
  [274648] = { "Desert", 1294646 },
  [278656] = { "Snow", 1308352 },
  [278611] = { "Snow", 1308511 },
  [278316] = { "Snow", 1306908 },
  [278223] = { "Snow", 1306905 },
  [278268] = { "Mountain", 1306699 },
  [278915] = { "Mountain", 1308764 },
  [278920] = { "Mountain", 1308770 },
  [18472] = { "Haunted", 1318477 },
  [278433] = { "Haunted", 1307199 },
  [278450] = { "Haunted", 1307334 },
  [18469] = { "Underground", 1318480 },
  [279863] = { "City", 1320332 },
}

local verifier = CreateFrame("Frame")
local spells, confirmed, observed, announced = {}, {}, {}, {}
local mapped, effective, panelListener
local verifying = false

local function MergeLocation(zoneChange)
  local previous = effective
  effective = mapped
  local added
  for key in pairs(confirmed) do
    local listed = false
    if mapped then
      for _, name in ipairs(mapped.keys) do
        if key == name then listed = true break end
      end
    end
    if not listed then
      if effective == mapped then
        effective = { keys = {}, zone = mapped and mapped.zone, text = mapped and mapped.text }
        if mapped then
          for i, name in ipairs(mapped.keys) do effective.keys[i] = name end
        end
      end
      effective.keys[#effective.keys + 1] = key
      effective.text = (effective.text and effective.text .. " |cffaaaaaa·|r " or "") .. "|cff76ef9a" .. key .. "|r"
      if not announced[key] then added = true end
      announced[key] = true
    end
  end
  if not zoneChange and previous == effective then return end
  if ns.Biomes.SetVerifiedLocation then
    ns.Biomes.SetVerifiedLocation(effective ~= mapped and effective or nil)
  end
  if panelListener then panelListener(effective) end
  if zoneChange or added then
    LocationChanged(effective)
  elseif biomeNotice.retry or biomeNotice.timer then
    ClearNotice(biomeNotice)
  end
end

-- Only a positive aura match can supplement the map. Some bonuses are conditional.
local function VerifyBonuses(zoneChange)
  wipe(observed)
  if next(spells) and not InCombatLockdown() then
    local restricted = C_Secrets.ShouldAurasBeSecret()
    if canaccessvalue(restricted) and not restricted then
      for spell, key in pairs(spells) do
        local secret = C_Secrets.ShouldSpellAuraBeSecret(spell)
        if canaccessvalue(secret) and not secret and not observed[key] then
          local aura = C_UnitAuras.GetPlayerAuraBySpellID(spell)
          if canaccessvalue(aura) and aura then observed[key] = true end
        end
      end
    end
  end
  local changed = zoneChange
  for key in pairs(observed) do if not confirmed[key] then changed = true end end
  for key in pairs(confirmed) do if not observed[key] then changed = true end end
  if changed then
    confirmed, observed = observed, confirmed
    MergeLocation(zoneChange)
  end
end

local function MapChanged(location)
  mapped = location
  wipe(announced)
  VerifyBonuses(true)
end
if P then MapChanged = P:Def("MapChanged", MapChanged) end

local function WatchEquipped()
  wipe(spells)
  if not InCombatLockdown() then
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
      local item = GetInventoryItemID("player", slot)
      local rule = canaccessvalue(item) and bonusAuras[item]
      if rule then
        for i = 2, #rule do spells[rule[i]] = rule[1] end
      end
    end
  end
  if next(spells) then
    verifier:RegisterUnitEvent("UNIT_AURA", "player")
  else
    verifier:UnregisterEvent("UNIT_AURA")
  end
end

local function OnVerificationEvent(_, event)
  if event == "PLAYER_REGEN_DISABLED" then
    verifier:UnregisterEvent("UNIT_AURA")
    wipe(spells)
  elseif event ~= "UNIT_AURA" and event ~= "ADDON_RESTRICTION_STATE_CHANGED" then
    WatchEquipped()
  end
  VerifyBonuses(false)
end
if P then OnVerificationEvent = P:Def("OnVerificationEvent", OnVerificationEvent) end
verifier:SetScript("OnEvent", OnVerificationEvent)

local function ConfigureVerification()
  local active = biomeEnabled or panelListener ~= nil
  if active == verifying then return end
  verifying = active
  if active then
    mapped = ns.Biomes.Subscribe(MapChanged)
    effective = mapped
    verifier:RegisterEvent("PLAYER_ENTERING_WORLD")
    verifier:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    verifier:RegisterEvent("PLAYER_REGEN_DISABLED")
    verifier:RegisterEvent("PLAYER_REGEN_ENABLED")
    verifier:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
    WatchEquipped()
    VerifyBonuses(false)
  else
    if ns.Biomes.SetVerifiedLocation then ns.Biomes.SetVerifiedLocation(nil) end
    ns.Biomes.Unsubscribe(MapChanged)
    verifier:UnregisterAllEvents()
    mapped, effective = nil, nil
    wipe(spells)
    wipe(confirmed)
    wipe(observed)
    wipe(announced)
  end
end

function Equipment.SetPanelListeners(listener, onTarget)
  panelListener, targetListener = listener, onTarget
  ConfigureTargetEvents()
  ConfigureVerification()
  if listener then
    listener(effective)
    UpdateTarget(false)
  end
end

function Equipment.Configure(db)
  local biome = db.biomeEquipmentReminders
  local boss = db.bossEquipmentReminders
  local trinkets = db.equipmentTrinketsOnly
  if biome == biomeEnabled and boss == bossEnabled and trinkets == trinketsOnly then return end
  local running = biomeEnabled or bossEnabled
  ClearNotices()
  biomeEnabled, bossEnabled, trinketsOnly, lastBoss = biome, boss, trinkets, nil
  ConfigureTargetEvents()
  if not biome and not boss then
    ConfigureVerification()
    events:UnregisterAllEvents()
    wipe(bags)
    wipe(carried)
    wipe(dirty)
    return
  end
  if not running then
    events:RegisterEvent("PLAYER_REGEN_DISABLED")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:RegisterEvent("BAG_UPDATE")
    events:RegisterEvent("BAG_UPDATE_DELAYED")
    events:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    MarkAllBags()
  end
  ConfigureVerification()
  if boss then UpdateTarget(true) end
end
if P then Equipment.Configure = P:Def("Equipment.Configure", Equipment.Configure) end
