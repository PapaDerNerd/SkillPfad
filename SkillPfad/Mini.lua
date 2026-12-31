local ADDON, ns = ...
local CreateFrame = ns.CreateFrame  -- uebersetzt Texte je nach Sprache

-- Mini-Fenster: kleiner Begleiter beim Farmen und Herstellen.
-- Zeigt fuer einen oder mehrere Berufe den Inhalt der Jetzt-Karte (naechstes Rezept, Material, was fehlt)
-- und je einen Weg-Knopf. Zahnrad oder Rechtsklick: Berufe waehlen (je Charakter).
-- Ohne Auswahl ("automatisch") folgt es dem Beruf, der im grossen Fenster offen ist.
-- /sp mini oder Optionen -> "Mini-Fenster anzeigen". Ziehen zum Verschieben.

local W = 310
local ICON = {
  leder = "Trade_LeatherWorking", skin = "INV_Misc_Pelt_Wolf_01", kochen = "INV_Misc_Food_15",
  ersthilfe = "Spell_Holy_SealOfSacrifice", alchemie = "Trade_Alchemy", schmied = "Trade_BlackSmithing",
  ingenieur = "Trade_Engineering", schneider = "Trade_Tailoring", verzauber = "Trade_Engraving",
  bergbau = "Trade_Mining", kraeuter = "Trade_Herbalism", angeln = "Trade_Fishing",
}
ns.ICON = ICON

local m = CreateFrame("Frame", "SkillPfadMini", UIParent, "BackdropTemplate")
m:SetSize(W, 90)
m:SetFrameStrata("MEDIUM")
m:SetClampedToScreen(true)
m:SetMovable(true); m:EnableMouse(true)
m:RegisterForDrag("LeftButton")
m:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
m:SetBackdropColor(0.08, 0.06, 0.04, 0.88)
m:SetBackdropBorderColor(1, 0.82, 0, 0.9)
m:Hide()

local function tip(btn, text)
  btn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(ns.tr(text)); GameTooltip:Show()
  end)
  btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local close = CreateFrame("Button", nil, m, "UIPanelCloseButton")
close:SetSize(22, 22); close:SetPoint("TOPRIGHT", -2, -3)
close:SetScript("OnClick", function()
  SkillPfadDB.miniShow = false
  m:Hide()
  if ns.UpdateOptions then pcall(ns.UpdateOptions) end
end)

local gear = CreateFrame("Button", nil, m)
gear:SetSize(16, 16); gear:SetPoint("RIGHT", close, "LEFT", -2, 0)
gear:SetNormalTexture("Interface\\Icons\\INV_Misc_Gear_01")
gear:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
tip(gear, "Berufe im Mini-Fenster wählen")

------------------------------------------------------------ Auswahl (je Charakter)
local function enabledKeys()
  local t = {}
  for _, k in ipairs(ns.order or {}) do if ns.defs[k] and ns.Enabled(k) then t[#t + 1] = k end end
  return t
end
local function chosen()   -- gewaehlte Berufe in fester Reihenfolge, leer = automatisch
  local sel = ns.C().miniKeys
  local t = {}
  if type(sel) == "table" then
    for _, k in ipairs(enabledKeys()) do if sel[k] then t[#t + 1] = k end end
  end
  return t
end

local focus   -- Beruf des grossen Fensters (Modus automatisch)
local function autoKey()
  local k = focus
  if k and ns.defs[k] and ns.Enabled(k) then return k end
  k = ns.CurrentTab and ns.CurrentTab()
  if k and k ~= "opt" and ns.defs[k] and ns.Enabled(k) then return k end
  return enabledKeys()[1]
end
local function shownKeys()
  local t = chosen()
  if #t == 0 then local k = autoKey(); if k then t = { k } end end
  return t
end

------------------------------------------------------------ Abschnitte (ein Beruf je Abschnitt)
local secs = {}
local function section(i)
  if secs[i] then return secs[i] end
  local s = CreateFrame("Frame", nil, m)
  s:SetWidth(W - 12)
  s.icon = s:CreateTexture(nil, "ARTWORK")
  s.icon:SetSize(18, 18); s.icon:SetPoint("TOPLEFT", 3, -2)
  s.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  s.title = s:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  s.title:SetPoint("LEFT", s.icon, "RIGHT", 6, 0)
  s.title:SetPoint("RIGHT", s, "TOPRIGHT", i == 1 and -46 or -24, -11)
  s.title:SetJustifyH("LEFT")
  s.book = CreateFrame("Button", nil, s)
  s.book:SetSize(16, 16); s.book:SetPoint("LEFT", s.icon, "LEFT", 0, 0)
  s.book:SetAllPoints(s.icon)
  s.book:SetScript("OnClick", function() if s.key then ns.OpenWindow(s.key) end end)
  s.book:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  tip(s.book, "Großes Fenster öffnen")
  s.body = s:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  s.body:SetPoint("TOPLEFT", 4, -24); s.body:SetWidth(W - 22)
  s.body:SetJustifyH("LEFT"); s.body:SetJustifyV("TOP")
  if s.body.SetSpacing then s.body:SetSpacing(2) end
  s.way = CreateFrame("Button", nil, s, "UIPanelButtonTemplate")
  s.way:SetHeight(22); s.way:SetPoint("BOTTOMLEFT", 2, 0); s.way:SetPoint("BOTTOMRIGHT", -2, 0)
  s.way:SetScript("OnClick", function() if s.wayFn then s.wayFn() end end)
  s.sep = s:CreateTexture(nil, "ARTWORK")
  s.sep:SetColorTexture(1, 0.82, 0, 0.35); s.sep:SetHeight(1)
  s.sep:SetPoint("TOPLEFT", 0, 5); s.sep:SetPoint("TOPRIGHT", 0, 5)
  secs[i] = s
  return s
end

local filling = {}
local function fill(s, key, maxl)
  s.key = key
  local d = ns.defs[key]
  s.icon:SetTexture("Interface\\Icons\\" .. (ICON[key] or "INV_Misc_QuestionMark"))
  local r = ns.RankOf and ns.RankOf(key)
  local mx = ns.C().maxRanks and ns.C().maxRanks[key]
  s.title:SetText(d.label .. (r and (" |cffffffff" .. r .. (mx and ("/" .. mx) or "") .. "|r") or ""))

  local L = ns.NowLines and ns.NowLines(key) or {}
  if #L == 0 and not filling[key] and ns.tabRefresh[key] then
    filling[key] = true; pcall(ns.tabRefresh[key]); filling[key] = nil   -- Inhalt einmal berechnen
    L = ns.NowLines(key)
  end
  local out, more = {}, false
  for _, l in ipairs(L) do   -- Hinweise zur Sortierung und zum Cache-Stand nur im grossen Fenster
    if not (l:find("^|cff999999Stand vom") or l:find("^|cff999999Sortierung")) then
      if #out < maxl then out[#out + 1] = l else more = true end
    end
  end
  if more then out[#out + 1] = "|cff999999…|r" end
  s.body:SetText(#out > 0 and table.concat(out, "\n") or "Öffne dein Berufsfenster für Empfehlungen.")

  -- Weg-Knopf: erst die Jetzt-Karte, sonst der erste Wegpunkt des Berufs
  local acts = ns.ActionsOf and ns.ActionsOf(key) or {}
  local a
  for _, x in ipairs(acts) do if x.sec == "now" then a = x; break end end
  if not a then
    for _, x in ipairs(acts) do if x.sec ~= "gunst" then a = x; break end end
  end
  if a then
    local t = a.text
    if #t > 46 then t = t:sub(1, 44) .. "…" end
    s.way:SetText(t); s.wayFn = a.fn; s.way:Show()
  else
    s.wayFn = nil; s.way:Hide()
  end
  local h = 24 + (s.body:GetStringHeight() or 14) + (a and 30 or 4)
  s:SetHeight(h)
  return h
end

local empty = m:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
empty:SetPoint("TOPLEFT", 10, -30); empty:SetWidth(W - 20); empty:SetJustifyH("LEFT")

local function update()
  if not m:IsShown() then return end
  local keys = shownKeys()
  local maxl = (#keys <= 1) and 6 or 4
  local y = 6
  for i, key in ipairs(keys) do
    local s = section(i)
    s:ClearAllPoints(); s:SetPoint("TOPLEFT", 6, -y)
    local h = fill(s, key, maxl)
    if i == 1 then s.sep:Hide() else s.sep:Show() end
    s:Show()
    y = y + h + 12
  end
  for i = #keys + 1, #secs do secs[i]:Hide(); secs[i].key = nil end
  if #keys == 0 then
    empty:SetText("Kein Beruf ausgewählt (Optionen)."); empty:Show()
    m:SetHeight(64)
  else
    empty:Hide()
    m:SetHeight(math.max(64, y - 4))
  end
end

------------------------------------------------------------ Auswahlfenster
local pick = CreateFrame("Frame", "SkillPfadMiniPick", m, "BackdropTemplate")
pick:SetFrameStrata("DIALOG")
pick:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
pick:SetBackdropColor(0.05, 0.04, 0.03, 0.96)
pick:SetBackdropBorderColor(1, 0.82, 0, 0.9)
pick:EnableMouse(true)
pick:Hide()
local ptitle = pick:CreateFontString(nil, "OVERLAY", "GameFontNormal")
ptitle:SetPoint("TOPLEFT", 10, -8); ptitle:SetText("Berufe im Mini-Fenster")
local pclose = CreateFrame("Button", nil, pick, "UIPanelCloseButton")
pclose:SetSize(20, 20); pclose:SetPoint("TOPRIGHT", -2, -2)
pclose:SetScript("OnClick", function() pick:Hide() end)

local boxes = {}
local function box(i)
  if boxes[i] then return boxes[i] end
  local b = CreateFrame("CheckButton", nil, pick, "UICheckButtonTemplate")
  b:SetSize(22, 22)
  b.label = pick:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.label:SetPoint("LEFT", b, "RIGHT", 2, 0)
  boxes[i] = b
  return b
end

local function refreshPick()
  local sel = ns.C().miniKeys
  local any = #chosen() > 0
  local list = { false }   -- erster Eintrag: automatisch
  for _, k in ipairs(enabledKeys()) do list[#list + 1] = k end
  for i, k in ipairs(list) do
    local b = box(i)
    b:ClearAllPoints(); b:SetPoint("TOPLEFT", 8, -24 - (i - 1) * 22)
    if k then
      b.label:SetText(ns.defs[k].label)
      b:SetChecked(type(sel) == "table" and sel[k] and true or false)
    else
      b.label:SetText("Automatisch (Beruf im großen Fenster)")
      b:SetChecked(not any)
    end
    b:SetScript("OnClick", function(self)
      local c = ns.C()
      if not k then
        c.miniKeys = nil
      else
        c.miniKeys = type(c.miniKeys) == "table" and c.miniKeys or {}
        c.miniKeys[k] = self:GetChecked() and true or nil
        if not next(c.miniKeys) then c.miniKeys = nil end
      end
      refreshPick(); update()
    end)
    b:Show(); b.label:Show()
  end
  for i = #list + 1, #boxes do boxes[i]:Hide(); boxes[i].label:Hide() end
  pick:SetSize(250, 32 + #list * 22)
end

local function togglePick()
  if pick:IsShown() then pick:Hide(); return end
  pick:ClearAllPoints()
  local x = m:GetLeft() or 0
  if x > 270 then pick:SetPoint("TOPRIGHT", m, "TOPLEFT", -4, 0)
  else pick:SetPoint("TOPLEFT", m, "TOPRIGHT", 4, 0) end
  refreshPick(); pick:Show()
end
gear:SetScript("OnClick", togglePick)
ns.MiniPick = function()
  if not SkillPfadDB.miniShow then ns.ToggleMini() end
  if not pick:IsShown() then togglePick() end
end

m:SetScript("OnMouseUp", function(_, btn) if btn == "RightButton" then togglePick() end end)
m:SetScript("OnDragStart", function(self) if not SkillPfadDB.locked then self:StartMoving() end end)
m:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local p, _, rp, x, y = self:GetPoint()
  SkillPfadDB.miniPos = { p, rp, x, y }
end)

local function place()
  m:ClearAllPoints()
  local p = SkillPfadDB.miniPos
  if type(p) == "table" and p[1] and tonumber(p[3]) and tonumber(p[4]) then
    m:SetPoint(p[1], UIParent, p[2] or p[1], p[3], p[4])
  else
    m:SetPoint("RIGHT", UIParent, "RIGHT", -260, 80)
  end
end

------------------------------------------------------------ Schnittstelle
function ns.MiniKeys() return shownKeys() end
function ns.MiniFocus(k)
  if not k or k == "opt" or not ns.defs[k] then return end
  if focus == k then return end
  focus = k
  if #chosen() == 0 then update() end   -- nur im Modus automatisch folgt es dem grossen Fenster
end
function ns.MiniChanged(tab)
  if not m:IsShown() then return end
  for _, k in ipairs(shownKeys()) do if k == tab then update(); return end end
end
function ns.UpdateMini()
  if SkillPfadDB.miniShow then
    if not m:IsShown() then place(); m:Show() end
    update()
  else
    m:Hide()
  end
end
function ns.ToggleMini()
  SkillPfadDB.miniShow = not SkillPfadDB.miniShow
  ns.UpdateMini()
  if ns.UpdateOptions then pcall(ns.UpdateOptions) end
  ns.print("|cffffd100SkillPfad:|r " .. (SkillPfadDB.miniShow and "Mini-Fenster an (ziehen zum Verschieben, Zahnrad oder Rechtsklick: Berufe wählen, /sp mini zum Ausblenden)" or "Mini-Fenster aus"))
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function()
  C_Timer.After(3, function() pcall(ns.UpdateMini) end)   -- nach dem Abgleich der Berufe (SyncSkills)
end)
