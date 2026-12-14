local ADDON, ns = ...
local CreateFrame = ns.CreateFrame  -- uebersetzt Texte je nach Sprache

-- Mini-Fenster: kleiner Begleiter beim Farmen und Herstellen.
-- Zeigt den Inhalt der Jetzt-Karte (naechstes Rezept, Material, was fehlt) und einen Weg-Knopf.
-- /sp mini oder Optionen -> "Mini-Fenster anzeigen". Ziehen zum Verschieben.

local W = 310
local ICON = {
  leder = "Trade_LeatherWorking", skin = "INV_Misc_Pelt_Wolf_01", kochen = "INV_Misc_Food_15",
  ersthilfe = "Spell_Holy_SealOfSacrifice", alchemie = "Trade_Alchemy", schmied = "Trade_BlackSmithing",
  ingenieur = "Trade_Engineering", schneider = "Trade_Tailoring", verzauber = "Trade_Engraving",
  bergbau = "Trade_Mining", kraeuter = "Trade_Herbalism", angeln = "Trade_Fishing",
}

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

local icon = m:CreateTexture(nil, "ARTWORK")
icon:SetSize(18, 18); icon:SetPoint("TOPLEFT", 9, -8)
icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

local title = m:CreateFontString(nil, "OVERLAY", "GameFontNormal")
title:SetPoint("LEFT", icon, "RIGHT", 6, 0)
title:SetPoint("RIGHT", m, "TOPRIGHT", -52, -17)
title:SetJustifyH("LEFT")

local close = CreateFrame("Button", nil, m, "UIPanelCloseButton")
close:SetSize(22, 22); close:SetPoint("TOPRIGHT", -2, -3)
close:SetScript("OnClick", function()
  SkillPfadDB.miniShow = false
  m:Hide()
  if ns.UpdateOptions then pcall(ns.UpdateOptions) end
end)

local key   -- Beruf, den das Mini-Fenster zeigt

local big = CreateFrame("Button", nil, m)
big:SetSize(16, 16); big:SetPoint("RIGHT", close, "LEFT", -2, 0)
big:SetNormalTexture("Interface\\Icons\\INV_Misc_Book_09")
big:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
big:SetScript("OnClick", function() if key then ns.OpenWindow(key) end end)
big:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(ns.tr("Großes Fenster öffnen")); GameTooltip:Show()
end)
big:SetScript("OnLeave", function() GameTooltip:Hide() end)

local body = m:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
body:SetPoint("TOPLEFT", 10, -30); body:SetWidth(W - 20)
body:SetJustifyH("LEFT"); body:SetJustifyV("TOP")
if body.SetSpacing then body:SetSpacing(2) end

local way = CreateFrame("Button", nil, m, "UIPanelButtonTemplate")
way:SetHeight(22); way:SetPoint("BOTTOMLEFT", 8, 8); way:SetPoint("BOTTOMRIGHT", -8, 8)
local wayFn
way:SetScript("OnClick", function() if wayFn then wayFn() end end)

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

local function firstKey()
  local k = ns.CurrentTab and ns.CurrentTab()
  if k and k ~= "opt" and ns.defs[k] and ns.Enabled(k) then return k end
  for _, o in ipairs(ns.order or {}) do if ns.Enabled(o) then return o end end
end

local MAXL = 6
local filling = false
local function update()
  if not m:IsShown() then return end
  key = (key and ns.defs[key] and ns.Enabled(key)) and key or firstKey()
  if not key then
    title:SetText("SkillPfad"); body:SetText("Kein Beruf ausgewählt (Optionen)."); way:Hide()
    m:SetHeight(64); return
  end
  local d = ns.defs[key]
  icon:SetTexture("Interface\\Icons\\" .. (ICON[key] or "INV_Misc_QuestionMark"))
  local r = ns.RankOf and ns.RankOf(key)
  local mx = ns.C().maxRanks and ns.C().maxRanks[key]
  title:SetText(d.label .. (r and (" |cffffffff" .. r .. (mx and ("/" .. mx) or "") .. "|r") or ""))

  local L = ns.NowLines and ns.NowLines(key) or {}
  if #L == 0 and not filling and ns.tabRefresh[key] then
    filling = true; pcall(ns.tabRefresh[key]); filling = false   -- Inhalt einmal berechnen
    L = ns.NowLines(key)
  end
  local out, more = {}, false
  for _, l in ipairs(L) do   -- Hinweise zur Sortierung und zum Cache-Stand nur im grossen Fenster
    if not (l:find("^|cff999999Stand vom") or l:find("^|cff999999Sortierung")) then
      if #out < MAXL then out[#out + 1] = l else more = true end
    end
  end
  if more then out[#out + 1] = "|cff999999…|r" end
  body:SetText(#out > 0 and table.concat(out, "\n") or "Öffne dein Berufsfenster für Empfehlungen.")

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
    way:SetText(t); wayFn = a.fn; way:Show()
  else
    wayFn = nil; way:Hide()
  end
  local h = 30 + (body:GetStringHeight() or 14) + (a and 36 or 12)
  m:SetHeight(math.max(64, h))
end

function ns.MiniFocus(k)
  if not k or k == "opt" or not ns.defs[k] then return end
  if key == k then return end
  key = k
  update()
end
function ns.MiniChanged(tab)
  if m:IsShown() and tab == key then update() end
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
  ns.print("|cffffd100SkillPfad:|r " .. (SkillPfadDB.miniShow and "Mini-Fenster an (ziehen zum Verschieben, /sp mini zum Ausblenden)" or "Mini-Fenster aus"))
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function()
  C_Timer.After(3, function() pcall(ns.UpdateMini) end)   -- nach dem Abgleich der Berufe (SyncSkills)
end)
