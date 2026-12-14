local ADDON, ns = ...

-- "Fehler melden": stellt die wichtigsten Angaben als Text zusammen, den man markiert
-- kopieren (Strg+C) und auf GitHub als Issue einfuegen kann. Addons koennen nicht selbst
-- in die Zwischenablage schreiben, deshalb ein Textfeld mit bereits markiertem Inhalt.

local ISSUES = "https://github.com/PapaDerNerd/SkillPfad/issues"

local function plain(s)
  s = tostring(s or "")
  s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("|A.-|a", "")
  return s
end

local function meta(addon, field)
  local f = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  if not f then return nil end
  local ok, v = pcall(f, addon, field)
  return ok and v or nil
end
local function loaded(addon)
  local f = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
  if not f then return false end
  local ok, v = pcall(f, addon)
  return ok and v and true or false
end

function ns.ReportText()
  local R = {}
  local function add(s) R[#R + 1] = s end
  local gv, gb, _, toc = GetBuildInfo()
  add("SkillPfad " .. tostring(meta(ADDON, "Version") or "?") .. " | WoW " .. tostring(gv) .. " (" .. tostring(gb) ..
    ", Interface " .. tostring(toc) .. ") | Client " .. tostring(GetLocale and GetLocale() or "?") ..
    " | Sprache " .. tostring(ns.lang or "?"))
  local _, cls = UnitClass("player")
  add("Charakter: Stufe " .. tostring(UnitLevel("player")) .. ", " .. tostring(UnitFactionGroup("player")) ..
    ", " .. tostring(cls))
  local k = ns.CurrentTab and ns.CurrentTab()
  if not k or k == "opt" then k = nil end
  if k and ns.defs[k] then
    local r = ns.RankOf and ns.RankOf(k)
    local mx = ns.C().maxRanks and ns.C().maxRanks[k]
    local line = "Beruf: " .. ns.defs[k].label .. " " .. tostring(r or "?") .. "/" .. tostring(mx or "?")
    if r and ns.phaseFor then
      local ok, ph = pcall(ns.phaseFor, k, r)
      if ok and ph then line = line .. " | Phase: " .. tostring(ph[3]) end
    end
    local rk = ({ skin = "leder", bergbau = "schmied", kraeuter = "alchemie", angeln = "kochen" })[k] or k
    local route = ns.RouteOf and ns.RouteOf(rk)
    if route then line = line .. " | Route: " .. tostring(route.name) end
    add(line)
    local now = ns.NowLines and ns.NowLines(k) or {}
    for i = 1, math.min(#now, 4) do add("Jetzt: " .. plain(now[i])) end
  else
    add("Beruf: (Optionen offen)")
  end
  local sk = {}
  for _, o in ipairs(ns.order or {}) do
    local r = ns.RankOf and ns.RankOf(o)
    if r then sk[#sk + 1] = ns.defs[o].label .. " " .. r end
  end
  add("Skills: " .. (#sk > 0 and table.concat(sk, ", ") or "-"))
  local addons = {}
  for _, a in ipairs({ "TomTom", "Auctionator", "Questie", "WaypointUI" }) do
    if loaded(a) then addons[#addons + 1] = a .. " " .. tostring(meta(a, "Version") or "") end
  end
  add("Addons: " .. (#addons > 0 and table.concat(addons, ", ") or "-"))
  add("Optionen: Preise " .. tostring(SkillPfadDB.price and "AH" or "Farm") .. ", Rezepte " .. tostring(SkillPfadDB.topN) ..
    ", /way " .. tostring(SkillPfadDB.wayMode and "an" or "aus"))
  local le = SkillPfadDB.errors or {}
  local re = ns.runErrors or {}
  add("Ladefehler: " .. #le .. ", Laufzeitfehler: " .. #re)
  for i = 1, math.min(#le, 3) do add("  L" .. i .. ": " .. plain(le[i]):sub(1, 200)) end
  for i = 1, #re do add("  F" .. i .. ": " .. plain(re[i])) end
  add("Was ist passiert? (bitte hier beschreiben)")
  return table.concat(R, "\n")
end

------------------------------------------------------------ Fenster mit markiertem Text
local p
local function build()
  p = ns.CreateFrame("Frame", "SkillPfadReport", UIParent, "BackdropTemplate")
  p:SetSize(560, 340); p:SetPoint("CENTER")
  p:SetFrameStrata("DIALOG"); p:SetClampedToScreen(true)
  p:SetMovable(true); p:EnableMouse(true); p:RegisterForDrag("LeftButton")
  p:SetScript("OnDragStart", p.StartMoving); p:SetScript("OnDragStop", p.StopMovingOrSizing)
  p:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
    insets = { left = 6, right = 6, top = 6, bottom = 6 } })
  local t = p:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  t:SetPoint("TOP", 0, -14); t:SetText("SkillPfad – Fehler melden")
  local hint = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  hint:SetPoint("TOPLEFT", 18, -40); hint:SetWidth(524); hint:SetJustifyH("LEFT")
  hint:SetText("Der Text ist markiert: Strg+C drücken und auf GitHub als neues Issue einfügen:")
  local link = CreateFrame("EditBox", nil, p, "InputBoxTemplate")   -- Link zum Kopieren
  link:SetSize(510, 20); link:SetPoint("TOPLEFT", 24, -58); link:SetAutoFocus(false)
  link:SetText(ISSUES)
  link:SetScript("OnTextChanged", function(self) if self:GetText() ~= ISSUES then self:SetText(ISSUES) end end)
  link:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  link:SetScript("OnEscapePressed", function() p:Hide() end)

  local sf = CreateFrame("ScrollFrame", "SkillPfadReportScroll", p, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 20, -86); sf:SetPoint("BOTTOMRIGHT", -38, 48)
  local eb = CreateFrame("EditBox", nil, sf)        -- bewusst nicht uebersetzt
  eb:SetMultiLine(true); eb:SetAutoFocus(false); eb:SetFontObject(ChatFontNormal)
  eb:SetWidth(490); eb:SetMaxLetters(0)
  eb:SetScript("OnEscapePressed", function() p:Hide() end)
  sf:SetScrollChild(eb)
  p.eb = eb

  local again = ns.CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  again:SetSize(150, 24); again:SetPoint("BOTTOMLEFT", 18, 16); again:SetText("Neu erstellen")
  again:SetScript("OnClick", function() ns.ShowReport() end)
  local ok = ns.CreateFrame("Button", nil, p, "UIPanelButtonTemplate")
  ok:SetSize(120, 24); ok:SetPoint("BOTTOMRIGHT", -18, 16); ok:SetText("Schließen")
  ok:SetScript("OnClick", function() p:Hide() end)
  tinsert(UISpecialFrames, "SkillPfadReport")      -- ESC schliesst
end

function ns.ShowReport()
  if not p then build() end
  local txt = ns.ReportText()
  p.eb:SetText(txt)
  p:Show()
  p.eb:SetFocus()
  p.eb:HighlightText()
  p.eb:SetCursorPosition(0)
  p.eb:HighlightText()
end
