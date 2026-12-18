-- WIRED Morph: a window on top of dmorph (which must be injected).
-- It only "types" dmorph's own dot commands into the chat box, like you would.
-- Set item IDs come from the client's own ItemSet.dbc / Item.dbc (patch-enUS-3.MPQ).
local ADDON = "WiredMorph"
local ACCENT = {0.60, 0.49, 1.00}

-- name, race id (for .race), male display, female display
local RACES = {
  {"Human", 1, 49, 50}, {"Orc", 2, 51, 52}, {"Dwarf", 3, 53, 54}, {"Night Elf", 4, 55, 56},
  {"Undead", 5, 57, 58}, {"Tauren", 6, 59, 60}, {"Gnome", 7, 1563, 1564}, {"Troll", 8, 1478, 1479},
  {"Blood Elf", 10, 15476, 15475}, {"Draenei", 11, 16125, 16126},
}
local RACE_TOKEN = {Human = 1, Orc = 2, Dwarf = 3, NightElf = 4, Scourge = 5, Tauren = 6, Gnome = 7, Troll = 8, BloodElf = 10, Draenei = 11}
local SLOTS = {
  {1,"Head"},{3,"Shoulder"},{4,"Shirt"},{5,"Chest"},{6,"Waist"},{7,"Legs"},{8,"Feet"},
  {9,"Wrist"},{10,"Hands"},{15,"Back"},{16,"Main hand"},{17,"Off hand"},{18,"Ranged"},{19,"Tabard"},
}
local SETS = {
  {"PRIEST", {
    {"T1", {"Vestments of Prophecy",{{8,16811},{1,16813},{6,16817},{10,16812},{7,16814},{3,16816},{5,16815},{9,16819}}}, nil},
    {"T2", {"Vestments of Transcendence",{{6,16925},{9,16926},{8,16919},{1,16921},{10,16920},{7,16922},{3,16924},{5,16923}}}, nil},
    {"T3", {"Vestments of Faith",{{6,22518},{9,22519},{1,22514},{10,22517},{7,22513},{5,22512},{8,22516},{3,22515}}}, nil},
    {"T4", {"Incarnate Raiment",{{10,29055},{1,29049},{3,29054},{5,29050},{7,29053}}}, {"Incarnate Regalia",{{10,29057},{7,29059},{5,29056},{1,29058},{3,29060}}}},
    {"T5", {"Avatar Raiment",{{7,30153},{1,30152},{10,30151},{3,30154},{5,30150}}}, {"Avatar Regalia",{{10,30160},{1,30161},{7,30162},{5,30159},{3,30163}}}},
    {"T6", {"Vestments of Absolution",{{7,31068},{1,31063},{10,31060},{3,31069},{5,31066},{8,34562},{6,34527},{9,34435}}}, {"Absolution Regalia",{{10,31061},{1,31064},{7,31067},{3,31070},{5,31065},{9,34434},{6,34528},{8,34563}}}},
    {"S4", {"Brutal Gladiator's Mooncloth",{{1,35054},{3,35056},{5,35057},{10,35053},{7,35055}}}, {"Brutal Gladiator's Satin",{{1,35084},{3,35086},{5,35087},{10,35083},{7,35085}}}},
    {"S8", {"Wrathful Gladiator's Mooncloth",{{1,51484},{3,51486},{5,51482},{10,51483},{7,51485}}}, {"Wrathful Gladiator's Satin",{{1,51489},{3,51491},{5,51487},{10,51488},{7,51490}}}}
  }},
  {"MAGE", {
    {"T1", {"Arcanist Regalia",{{6,16802},{9,16799},{1,16795},{8,16800},{10,16801},{7,16796},{3,16797},{5,16798}}}, nil},
    {"T2", {"Netherwind Regalia",{{6,16818},{9,16918},{8,16912},{1,16914},{3,16917},{10,16913},{7,16915},{5,16916}}}, nil},
    {"T3", {"Frostfire Regalia",{{6,22502},{9,22503},{1,22498},{10,22501},{7,22497},{5,22496},{8,22500},{3,22499}}}, nil},
    {"T4", {"Aldor Regalia",{{1,29076},{10,29080},{7,29078},{3,29079},{5,29077}}}, nil},
    {"T5", {"Tirisfal Regalia",{{1,30206},{10,30205},{7,30207},{3,30210},{5,30196}}}, nil},
    {"T6", {"Tempest Regalia",{{1,31056},{10,31055},{7,31058},{3,31059},{5,31057},{8,34574},{9,34447},{6,34557}}}, nil},
    {"S4", {"Brutal Gladiator's Silk",{{1,35097},{3,35096},{5,35099},{10,35098},{7,35100}}}, nil}
  }},
}

local db
local function say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff9a7cff[wired]|r " .. msg) end

-- send a dmorph command exactly as if typed
local function send(cmd)
  local eb = ChatFrame1EditBox or DEFAULT_CHAT_FRAME.editBox
  local oldType = eb:GetAttribute("chatType")
  eb:SetAttribute("chatType", "SAY")
  eb:SetText(cmd)
  ChatEdit_SendText(eb, 0)
  eb:SetAttribute("chatType", oldType)
  eb:SetText("")
  if not eb:IsShown() then eb:ClearFocus() end
end

-- tiny timer queue (3.3.5 has no C_Timer)
local timers = {}
local waiter = CreateFrame("Frame")
waiter:SetScript("OnUpdate", function(self, e)
  for i = #timers, 1, -1 do
    local t = timers[i]; t.t = t.t - e
    if t.t <= 0 then table.remove(timers, i); t.fn() end
  end
end)
local function after(sec, fn) timers[#timers + 1] = {t = sec, fn = fn} end

local function raceRow(id) for _, r in ipairs(RACES) do if r[2] == id then return r end end end
local function nativeDisplay()
  local r = raceRow(db.native.race); return r and (db.native.female and r[4] or r[3])
end

-- make the shown gender match `female` (dmorph's .gender is a toggle)
local function fixGender(female)
  after(0.3, function()
    local isF = (UnitSex("player") == 3)
    if isF ~= female then send(".gender") end
  end)
end

local function clearBareMorph()
  if db.look.morph then local d = nativeDisplay(); if d then send(".morph " .. d) end; db.look.morph = nil end
end

local function doMorph(id) -- bare model (creatures, NPCs): gear does not show on these
  id = tonumber(id); if not id then return end
  send(".morph " .. id); db.look.morph = id; db.look.race = nil
end
local function doRace(raceId, female) -- keeps your own model, so gear still shows
  clearBareMorph()
  send(".race " .. raceId); fixGender(female)
  db.look.race, db.look.female = raceId, female
end
local function doScale(s) s = tonumber(s); if not s then return end send(".scale " .. s); db.look.scale = s end
local function doItem(slot, item)
  slot, item = tonumber(slot), tonumber(item); if not (slot and item) then return end
  send(".item " .. slot .. " " .. item); db.look.items[slot] = item
end
local function doSet(set)
  clearBareMorph()
  for _, p in ipairs(set[2]) do doItem(p[1], p[2]) end
  say("wearing " .. set[1])
end
local function backToMe()
  local d = nativeDisplay(); if d then send(".morph " .. d) end
  send(".race " .. db.native.race); fixGender(db.native.female); send(".scale 1")
  db.look.morph, db.look.race, db.look.female, db.look.scale = nil, nil, nil, nil
end

local function applyLook()
  local l = db.look
  if l.morph then send(".morph " .. l.morph)
  elseif l.race then send(".race " .. l.race); fixGender(l.female) end
  if l.scale then send(".scale " .. l.scale) end
  for slot, item in pairs(l.items) do send(".item " .. slot .. " " .. item) end
end
local function copyLook(l)
  local c = {morph = l.morph, race = l.race, female = l.female, scale = l.scale, items = {}}
  for k, v in pairs(l.items) do c.items[k] = v end
  return c
end

---------------------------------------------------------------- UI helpers
local f = CreateFrame("Frame", "WiredMorphFrame", UIParent)
f:SetSize(330, 530); f:SetPoint("CENTER"); f:Hide()
f:SetFrameStrata("DIALOG"); f:EnableMouse(true); f:SetMovable(true); f:SetClampedToScreen(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
f:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
f:SetBackdropColor(0.04, 0.035, 0.05, 0.94); f:SetBackdropBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 0.8)
tinsert(UISpecialFrames, "WiredMorphFrame") -- Esc closes it

local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 12, -10); title:SetText("W I R E D   M O R P H"); title:SetTextColor(unpack(ACCENT))
local close = CreateFrame("Button", nil, f, "UIPanelCloseButton"); close:SetPoint("TOPRIGHT", 2, 2)

local function label(text, x, y)
  local s = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  s:SetPoint("TOPLEFT", x, y); s:SetText(text); s:SetTextColor(0.55, 0.52, 0.58); return s
end

local function button(text, w, h, onClick, tip)
  local b = CreateFrame("Button", nil, f)
  b:SetSize(w, h)
  b:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1})
  b:SetBackdropColor(0.09, 0.08, 0.11, 1); b:SetBackdropBorderColor(0.22, 0.2, 0.26, 1)
  local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); fs:SetPoint("CENTER"); fs:SetText(text); b.fs = fs
  b:SetScript("OnEnter", function(s)
    s:SetBackdropBorderColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
    local t = type(tip) == "function" and tip() or tip
    if t then GameTooltip:SetOwner(s, "ANCHOR_RIGHT"); GameTooltip:SetText(t, 1, 1, 1, 1, true); GameTooltip:Show() end
  end)
  b:SetScript("OnLeave", function(s) s:SetBackdropBorderColor(0.22, 0.2, 0.26, 1); GameTooltip:Hide() end)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:SetScript("OnClick", onClick)
  return b
end

local function box(w, x, y)
  local e = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
  e:SetSize(w, 20); e:SetPoint("TOPLEFT", x, y); e:SetAutoFocus(false)
  e:SetScript("OnEscapePressed", e.ClearFocus)
  return e
end

---------------------------------------------------------------- race (keeps gear)
label("RACE  (keeps your gear)", 12, -38)
button("me", 40, 18, function() backToMe() end, "Back to your own character (keeps worn items)"):SetPoint("TOPRIGHT", -12, -36)
for i, r in ipairs(RACES) do
  local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
  local x, y = 12 + col * 156, -58 - row * 24
  local n = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  n:SetPoint("TOPLEFT", x, y - 5); n:SetWidth(64); n:SetJustifyH("LEFT"); n:SetText(r[1])
  button("M", 36, 20, function() doRace(r[2], false) end):SetPoint("TOPLEFT", x + 66, y)
  button("F", 36, 20, function() doRace(r[2], true) end):SetPoint("TOPLEFT", x + 106, y)
end

---------------------------------------------------------------- sets
label("SETS  (left click; right click = shadow version for priest T4+)", 12, -184)
for ri, cls in ipairs(SETS) do
  local y = -200 - (ri - 1) * 24
  local n = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  n:SetPoint("TOPLEFT", 12, y - 5); n:SetText(cls[1])
  for i, s in ipairs(cls[2]) do
    local tier, a, b = s[1], s[2], s[3]
    button(tier, 31, 20,
      function(_, mb) doSet((mb == "RightButton" and b) or a) end,
      function() return a[1] .. (b and ("\n|cff8a8490right click: " .. b[1] .. "|r") or "") end
    ):SetPoint("TOPLEFT", 58 + (i - 1) * 33, y)
  end
end

---------------------------------------------------------------- any display id (bare)
label("ANY DISPLAY ID  (NPCs, creatures; gear won't show on these)", 12, -256)
local idBox = box(110, 18, -272)
idBox:SetScript("OnEnterPressed", function(s) doMorph(s:GetText()); s:ClearFocus() end)
button("morph", 60, 20, function() doMorph(idBox:GetText()) end):SetPoint("TOPLEFT", 136, -272)
button("gender", 60, 20, function() send(".gender"); if db.look.race then db.look.female = not db.look.female end end):SetPoint("TOPLEFT", 200, -272)
button("random", 54, 20, function()
  local r = RACES[math.random(#RACES)]; doRace(r[2], math.random(2) == 2)
end, "random race, keeps gear"):SetPoint("TOPLEFT", 264, -272)

---------------------------------------------------------------- scale
label("SCALE", 12, -302)
local scaleText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); scaleText:SetPoint("TOPLEFT", 280, -320)
local slider = CreateFrame("Slider", "WiredMorphScale", f, "OptionsSliderTemplate")
slider:SetPoint("TOPLEFT", 16, -320); slider:SetWidth(250); slider:SetMinMaxValues(0.3, 3); slider:SetValueStep(0.05)
_G[slider:GetName() .. "Low"]:SetText(""); _G[slider:GetName() .. "High"]:SetText(""); _G[slider:GetName() .. "Text"]:SetText("")
slider:SetValue(1); scaleText:SetText("1.00")
slider:SetScript("OnValueChanged", function(s, v) scaleText:SetText(string.format("%.2f", v)) end)
slider:SetScript("OnMouseUp", function(s) doScale(string.format("%.2f", s:GetValue())) end)

---------------------------------------------------------------- single item
label("ITEM  (left/right click the slot, then item id from wowhead)", 12, -348)
local slotIdx = 1
local slotBtn = button(SLOTS[1][2], 90, 20, function(self, mb)
  slotIdx = (mb == "RightButton") and ((slotIdx - 2) % #SLOTS + 1) or (slotIdx % #SLOTS + 1)
  self.fs:SetText(SLOTS[slotIdx][2])
end)
slotBtn:SetPoint("TOPLEFT", 12, -364)
local itemBox = box(100, 110, -364)
itemBox:SetScript("OnEnterPressed", function(s) doItem(SLOTS[slotIdx][1], s:GetText()); s:ClearFocus() end)
button("wear", 60, 20, function() doItem(SLOTS[slotIdx][1], itemBox:GetText()) end):SetPoint("TOPLEFT", 216, -364)

---------------------------------------------------------------- saved looks
label("SAVED LOOKS", 12, -394)
local presetBox = box(110, 18, -410)
local presetList = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
presetList:SetPoint("TOPLEFT", 12, -436); presetList:SetWidth(306); presetList:SetJustifyH("LEFT")
local function refreshPresets()
  local names = {}
  for n in pairs(db.presets) do names[#names + 1] = n end
  table.sort(names)
  presetList:SetText(#names > 0 and ("|cff8a8490" .. table.concat(names, "  ·  ") .. "|r") or "|cff55525anone yet: name one and press save|r")
end
button("save", 50, 20, function()
  local n = presetBox:GetText(); if n == "" then return end
  db.presets[n] = copyLook(db.look); refreshPresets(); say("saved look '" .. n .. "'")
end):SetPoint("TOPLEFT", 136, -410)
button("load", 50, 20, function()
  local p = db.presets[presetBox:GetText()]; if not p then say("no look with that name") return end
  db.look = copyLook(p); applyLook(); say("loaded '" .. presetBox:GetText() .. "'")
end):SetPoint("TOPLEFT", 190, -410)
button("del", 40, 20, function() db.presets[presetBox:GetText()] = nil; refreshPresets() end):SetPoint("TOPLEFT", 244, -410)

---------------------------------------------------------------- bottom row
local auto = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
auto:SetSize(22, 22); auto:SetPoint("BOTTOMLEFT", 8, 8)
local autoText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); autoText:SetPoint("LEFT", auto, "RIGHT", 2, 0)
autoText:SetText("keep my look after loading screens")
auto:SetScript("OnClick", function(s) db.auto = s:GetChecked() and true or false end)
button("reset all", 70, 20, function()
  backToMe(); db.look = {items = {}}; slider:SetValue(1)
  say("look cleared. press F10 to take the morphed gear off too")
end):SetPoint("BOTTOMRIGHT", -10, 10)

---------------------------------------------------------------- events
local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED"); ev:RegisterEvent("PLAYER_LOGIN"); ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(self, event, arg)
  if event == "ADDON_LOADED" and arg == ADDON then
    WiredMorphDB = WiredMorphDB or {}
    db = WiredMorphDB
    db.look = db.look or {items = {}}; db.look.items = db.look.items or {}
    db.presets = db.presets or {}
    if db.auto == nil then db.auto = true end
    auto:SetChecked(db.auto)
    if db.look.scale then slider:SetValue(db.look.scale) end
    refreshPresets()
  elseif event == "PLAYER_LOGIN" then
    if not db.native then -- remember who you really are, once
      local _, token = UnitRace("player")
      db.native = {race = RACE_TOKEN[token] or 1, female = (UnitSex("player") == 3)}
    end
  elseif event == "PLAYER_ENTERING_WORLD" and db and db.auto
     and (db.look.morph or db.look.race or db.look.scale or next(db.look.items)) then
    after(2, applyLook)
  end
end)

---------------------------------------------------------------- slash
SLASH_WIREDMORPH1 = "/wm"; SLASH_WIREDMORPH2 = "/wiredmorph"
SlashCmdList.WIREDMORPH = function(msg)
  msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if msg == "" then if f:IsShown() then f:Hide() else f:Show() end
  elseif tonumber(msg) then doMorph(msg)
  elseif msg == "again" then applyLook()
  elseif msg == "me" then backToMe()
  else
    for _, r in ipairs(RACES) do
      local name = r[1]:lower():gsub(" ", "")
      if msg == name .. " m" or msg == name .. " male" or msg == name then doRace(r[2], false) return end
      if msg == name .. " f" or msg == name .. " female" then doRace(r[2], true) return end
    end
    say("/wm  window  ·  /wm undead f  race  ·  /wm 1234  display id  ·  /wm me  ·  /wm again")
  end
end
