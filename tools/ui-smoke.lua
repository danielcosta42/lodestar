-- Fumaça da interface (specs/lodestar-3): carrega o addon inteiro na ordem do .toc sob um cliente falso — frames
-- que guardam tamanho, pontos, texto e scripts — dispara o login e monta e atualiza cada janela: o guia, a
-- Navegação, a Central e todas as páginas, o diário, o relatório, as configurações. Nos dois temas. Não prova
-- layout (não há pixel aqui); prova que nada estoura: campo nil, função que não existe, conta com texto.
--
--   luajit tools/ui-smoke.lua [light|dark]
--
-- Sai com 1 no primeiro erro.
local ROOT = (arg and arg[0] or ""):gsub("[^/\\]*$", "") .. ".."
local THEME = arg and arg[1] or "light"

local function noop() end
local Obj = {}
local function new(kind, name, parent)
	local o = setmetatable({ _kind = kind, _shown = true, _w = 0, _h = 0, _scripts = {}, _parent = parent, _name = name },
		Obj)
	if name then _G[name] = o end
	if parent and type(parent) == "table" then parent._kids = parent._kids or {}; parent._kids[#parent._kids + 1] = o end
	return o
end
local M = {}
Obj.__index = function(t, k)
	if M[k] then return M[k] end
	if type(k) == "string" and k:match("^%u") then return noop end
	return nil
end
function M:CreateTexture() return new("Texture", nil, self) end
function M:CreateFontString() return new("FontString", nil, self) end
function M:CreateLine() return new("Line", nil, self) end
function M:CreateAnimationGroup() return new("AnimationGroup", nil, self) end
function M:CreateAnimation() return new("Animation", nil, self) end
function M:SetSize(w, h) self._w, self._h = w or 0, h or 0 end
function M:SetWidth(w) self._w = w or 0 end
function M:SetHeight(h) self._h = h or 0 end
function M:GetWidth() return self._w > 0 and self._w or 300 end
function M:GetHeight() return self._h end
function M:GetSize() return self:GetWidth(), self._h end
function M:Show() self._shown = true end
function M:Hide() self._shown = false end
function M:SetShown(v) self._shown = v and true or false end
function M:IsShown() return self._shown end
function M:IsVisible() return self._shown end
function M:SetText(t) self._text = t end
function M:SetFormattedText(f, ...) self._text = f:format(...) end
function M:GetText() return self._text or "" end
function M:GetStringWidth() return #(self._text or "") * 6 end
-- a altura do texto segue a fonte e quebra em linhas como no jogo (~68 letras por linha na largura dos painéis)
function M:SetFont(_, size) self._fs = size end
function M:GetStringHeight()
	local n = #(self._text or "")
	return (self._fs or 14) * (n > 70 and math.ceil(n / 68) or 1)
end
function M:GetFont() return "font", 12, "" end
function M:SetScript(k, f) self._scripts[k] = f end
function M:HookScript(k, f) self._scripts[k] = f end
function M:GetScript(k) return self._scripts[k] end
function M:GetPoint() return "CENTER", nil, "CENTER", 0, 0 end
function M:SetPoint(p, ...)
	self._pts = self._pts or {}; self._pts[#self._pts + 1] = p
	self._ptargs = self._ptargs or {}; self._ptargs[p] = { ... }
end
function M:ClearAllPoints() self._pts, self._ptargs = {}, {} end
function M:GetParent() return self._parent end
function M:GetName() return self._name end
function M:GetFrameLevel() return 1 end
function M:GetVerticalScroll() return 0 end
function M:GetValue() return self._value or 0 end
function M:SetValue(v) self._value = v end
function M:GetMinMaxValues() return 0, 1 end
function M:IsMouseOver() return false end
function M:GetNumPoints() return 1 end
function M:GetCenter() return 100, 100 end
function M:GetEffectiveScale() return 1 end
function M:GetScale() return 1 end
function M:GetAlpha() return 1 end
function M:GetTexture() return self._tex end
function M:SetTexture(t) self._tex = t end
function M:GetCursorPosition() return 0 end
function M:Click() local f = self._scripts.OnClick; if f then f(self, "LeftButton") end end
function M:GetObjectType() return self._kind end
function M:SetAttribute(k, v) self._attr = self._attr or {}; self._attr[k] = v end
function M:GetAttribute(k) return self._attr and self._attr[k] end
function M:IsObjectType() return false end
function M:GetChildren() return end
function M:GetRegions() return end
function M:GetLeft() return 0 end
function M:GetTop() return 0 end
function M:GetRight() return 0 end
function M:GetBottom() return 0 end

-- ── a API do jogo que o addon toca ───────────────────────────────────────────
local G = _G
G.CreateFrame = function(kind, name, parent) return new(kind, name, parent) end
G.UIParent = new("Frame", "UIParent")
G.Minimap = new("Frame", "Minimap")
G.WorldMapFrame = new("Frame", "WorldMapFrame"); WorldMapFrame.ScrollContainer = new("Frame")
G.GameTooltip = new("GameTooltip", "GameTooltip")
G.ItemRefTooltip = new("GameTooltip", "ItemRefTooltip")
G.ChatFontNormal, G.GameFontHighlightSmall, G.GameFontNormal = {}, {}, {}
G.UISpecialFrames, G.StaticPopupDialogs = {}, {}
G.StaticPopup_Show = noop
G.SlashCmdList = {}
G.STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"
G.YES, G.NO, G.OKAY, G.CANCEL = "Yes", "No", "Okay", "Cancel"
G.tinsert, G.tremove = table.insert, table.remove
G.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
G.hooksecurefunc = noop
G.strsplit = function(sep, s)
	local out = {}
	for p in (s .. sep):gmatch("([^" .. sep .. "]*)" .. sep) do out[#out + 1] = p end
	return unpack(out)
end
G.strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
G.tostringall = function(...) local t = {} for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end return unpack(t) end
-- o Core embrulha cada evento em pcall e manda o erro ao chat em vermelho: aqui, isso é falha
G.print = function(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
	local line = table.concat(parts, " ")
	if line:find("ff5555", 1, true) or line:find("attempt to", 1, true) or line:find("%.lua:%d+:") then
		io.stderr:write("ERROR (chat/debug): " .. line .. "\n"); os.exit(1)
	end
end
G.issecretvalue = function() return false end
G.GetLocale = function() return "ptBR" end
G.GetBuildInfo = function() return "1.60.1", "71139", "Nov 25 2026", 16001 end
G.GetTime = function() return 1000 end
G.GetServerTime = function() return os.time() end
G.time, G.date = os.time, os.date
G.debugprofilestop = function() return 0 end
G.GetMaxPlayerLevel = function() return 60 end
G.GetMaxLevelForPlayerExpansion = G.GetMaxPlayerLevel
G.UnitLevel = function() return 18 end
G.UnitClass = function() return "Guerreiro", "WARRIOR", 1 end
G.UnitRace = function() return "Humano", "HUMAN", 1 end
G.UnitFactionGroup = function() return "Alliance", "Aliança" end
G.UnitName = function() return "Teste" end
G.UnitFullName = function() return "Teste", "Reino" end
G.GetRealmName = function() return "Reino" end
G.UnitGUID = function() return nil end
G.UnitXP, G.UnitXPMax = function() return 1200 end, function() return 5000 end
G.GetXPExhaustion = function() return nil end
G.UnitIsDeadOrGhost, G.UnitIsGhost = function() return false end, function() return false end
G.UnitExists = function() return false end
G.UnitAffectingCombat = function() return false end
G.UnitOnTaxi = function() return false end
G.UnitPosition = function() return -10500, 1000, 0, 0 end
G.GetPlayerFacing = function() return 0 end
G.IsInInstance = function() return false, "none" end
G.GetInstanceInfo = function() return "Azeroth", "none", 0, "", 5, 0, false, 0 end
G.IsInGroup, G.IsInRaid = function() return false end, function() return false end
G.InCombatLockdown = function() return false end
G.IsShiftKeyDown = function() return false end
G.IsControlKeyDown, G.IsAltKeyDown = G.IsShiftKeyDown, G.IsShiftKeyDown
G.GetZoneText = function() return "Westfall" end
G.GetSubZoneText = function() return "" end
G.GetMinimapZoneText = G.GetZoneText
G.GetMoney = function() return 12345 end
G.GetInventoryItemLink = function() return nil end
G.GetBindLocation = function() return "Sentinel Hill" end
G.GetCVar = function() return "0" end
G.GetCVarBool = function() return false end
G.PlaySound = noop
G.GetNumTalentTabs = function() return 3 end
G.GetTalentTabInfo = function(i) return "Tree" .. i, nil, i == 1 and 11 or 0 end
G.GetCategoryList = function() return {} end
G.GetCategoryInfo = function() return nil, -1 end
G.GetCategoryNumAchievements = function() return 0 end
G.GetAchievementInfo = function() return nil end
G.NumTaxiNodes = function() return 0 end
G.C_Timer = { After = noop, NewTicker = function() return new("Ticker") end, NewTimer = function() return new("Ticker") end }
G.C_Map = {
	GetBestMapForUnit = function() return 1436 end,
	GetMapInfo = function(id) return { mapID = id, name = "Westfall", parentMapID = 1415, mapType = 3 } end,
	GetPlayerMapPosition = function() return { GetXY = function() return 0.52, 0.47 end, x = 0.52, y = 0.47 } end,
	GetWorldPosFromMapPos = function() return nil end,
	GetMapWorldSize = function() return 1000, 1000 end,
	GetMapRectOnMap = function() return 0, 1, 0, 1 end,
}
G.C_QuestLog = {
	IsQuestFlaggedCompleted = function() return false end, GetLogIndexForQuestID = function() return nil end,
	GetQuestObjectives = function() return {} end, GetNumQuestLogEntries = function() return 0 end,
	GetInfo = function() return nil end, GetTitleForQuestID = function(id) return "Quest " .. id end,
	IsComplete = function() return false end, IsFailed = function() return false end,
	GetTimeAllowed = function() return nil end, GetQuestWatchType = noop,
}
G.C_Item = {
	GetItemInfo = function() return nil end, GetItemInfoInstant = function(id) return id, nil, nil, nil end,
	-- a bolsa de mentira (FAKE_BAG[item] = n): o Guide lê a função na carga, então a tabela muda e a função fica
	GetItemCount = function(id) return G.FAKE_BAG and G.FAKE_BAG[id] or 0 end, RequestLoadItemDataByID = noop,
	GetItemStats = function() return nil end,
	IsEquippableItem = function() return false end, GetItemIconByID = function() return 134400 end,
	IsEquippedItem = function() return false end,
}
G.C_Container = { GetContainerNumSlots = function() return 0 end, GetContainerItemLink = function() return nil end }
G.C_MountJournal = {
	GetMountIDs = function() return { 1, 2 } end,
	-- tipo de origem 0, como neste cliente (issue #109): a origem sai do texto
	GetMountInfoByID = function(id) return "Montaria " .. id, 100 + id, 132226, false, true, 0, false, false, nil, false, id == 1, id end,
	GetMountInfoExtraByID = function() return nil, "", "|cFFFFD200Vendedor: |rKatie Hunter|n|cFFFFD200Zona: |rFloresta de Elwynn" end,
}
-- caixa de brinquedos com os filtros do jogador: só mostra tudo com coletados, não coletados e busca vazia
local toyState = { coll = false, unc = true, filter = "x" }
G.C_ToyBox = {
	GetCollectedShown = function() return toyState.coll end, GetUncollectedShown = function() return toyState.unc end,
	SetCollectedShown = function(v) toyState.coll = v end, SetUncollectedShown = function(v) toyState.unc = v end,
	SetFilterString = function(v) toyState.filter = v end, ForceToyRefilter = noop,
	GetNumFilteredToys = function() return (toyState.coll and toyState.unc and toyState.filter == "") and 2 or 0 end,
	GetToyFromIndex = function(i) return 900 + i end,
	GetToyInfo = function(id) return id, "Brinquedo " .. id, 134400, false, false end,
}
G.ToyBox = { searchString = "x" }
G.PlayerHasToy = function(id) return id == 901 end
G.C_PetJournal = {
	GetNumPets = function() return 1 end,
	GetPetInfoByIndex = function() return "pet1", 7, false, nil, 1, false, false, "Galinha", 132834, 1, 0, "|cFFFFD200Missão: |rUma Galinha", "" end,
	IsFilterChecked = function() return true end, SetFilterChecked = noop, SetAllPetSourcesChecked = noop,
	SetAllPetTypesChecked = noop, ClearSearchFilter = noop,
}
G.C_AddOns = { GetAddOnMetadata = function() return "@project-version@" end, IsAddOnLoaded = function() return false end,
	GetNumAddOns = function() return 0 end, GetAddOnEnableState = function() return 0 end, LoadAddOn = noop }
G.C_SkillInfo = { GetNumSkillLines = function() return 0 end }
G.C_Spell = { GetSpellInfo = function() return nil end, GetSpellCooldown = function() return nil end }
G.C_SpellBook = { IsSpellKnown = function() return false end }
G.C_CurrencyInfo = { GetCoinTextureString = function(c) return tostring(c) end }
-- o que sai em mensagem de addon fica em _G._sent quando um passo quer conferir
G.C_ChatInfo = { RegisterAddonMessagePrefix = noop,
	SendAddonMessage = function(p, m, c) if G._sent then G._sent[#G._sent + 1] = { p, m, c } end end }
G.C_GossipInfo = {}
G.C_NamePlate = { GetNamePlates = function() return {} end, GetNamePlateForUnit = function() return nil end }
G.C_TaxiMap = { GetAllTaxiNodes = function() return {} end }
G.Enum = { TooltipDataType = { Unit = 1, Item = 0 } }
G.TooltipDataProcessor = { AddTooltipPostCall = noop }
G.TooltipUtil = { GetDisplayedUnit = noop, GetDisplayedItem = noop }
G.LE_PARTY_CATEGORY_HOME = 1
G.SOUNDKIT = {}

-- o que faltar: uma função que não faz nada para nome que começa maiúsculo (API), nil para o resto
setmetatable(G, { __index = function(_, k)
	if type(k) == "string" and k:match("^C_") then return setmetatable({}, { __index = function() return noop end }) end
	if type(k) ~= "string" then return nil end
	for _, pre in ipairs({ "Get", "Is", "Unit", "Has", "Can", "Set", "Send", "Take", "Select", "Accept", "Complete",
		"Abandon", "Toggle", "Show", "Hide", "Play", "Request", "Load", "Num", "Clear", "Close", "Open" }) do
		if k:sub(1, #pre) == pre then return noop end
	end
	return nil
end })

-- ── carrega o addon ──────────────────────────────────────────────────────────
local ns = {}
for line in io.lines(ROOT .. "/Lodestar.toc") do
	local f = line:match("^([%w_\\/%.%-]+%.lua)%s*$")
	if f then
		f = f:gsub("\\", "/")
		local chunk, err = loadfile(ROOT .. "/" .. f)
		if not chunk then io.stderr:write("LOAD " .. f .. ": " .. tostring(err) .. "\n"); os.exit(1) end
		local ok, e = pcall(chunk, "Lodestar", ns)
		if not ok then io.stderr:write("RUN " .. f .. ": " .. tostring(e) .. "\n"); os.exit(1) end
	end
end
local Guides = { "Guides/Leveling/Alliance/Westfall_10-20.lua" }
for _, gf in ipairs(Guides) do
	local chunk = loadfile(ROOT .. "/" .. gf)
	if chunk then chunk("Lodestar", ns) end
end
-- um guia de verdade da pasta (o primeiro de Westfall que existir), e um de masmorra
-- (no Windows o cmd.exe não tem `ls` nem `2>/dev/null`: `dir /b` lista só o nome, e o caminho vem da pasta)
local WIN = package.config:sub(1, 1) == "\\"
local function loadFirst(pattern)
	local f
	if WIN then
		local full = (ROOT .. "/" .. pattern):gsub("/", "\\")
		local dir = full:match("^(.*)\\[^\\]*$") or "."
		local p = io.popen('dir /b "' .. full .. '" 2>NUL')
		local name = p and p:read("*l"); if p then p:close() end
		f = name and name ~= "" and (dir .. "\\" .. name) or nil
	else
		local p = io.popen('ls ' .. ROOT .. '/' .. pattern .. ' 2>/dev/null')
		f = p and p:read("*l"); if p then p:close() end
	end
	if f then local c = loadfile(f); if c then c("Lodestar", ns) end end
end
loadFirst("Guides/Leveling/Alliance/Westfall*.lua")
loadFirst("Guides/Dungeons/Alliance/The_Deadmines.lua")
-- o 0.5 (#147): o guia da cadeia, e a sintonia de AQ (cita 9061 como id que não é de quest aceita)
loadFirst("Guides/Attunements/Alliance/Dungeon_Set_2_Alliance.lua")
loadFirst("Guides/Attunements/AhnQiraj_-_Scepter_of_the_Shifting_Sands.lua")

local function step(what, fn)
	local ok, err = pcall(fn)
	if not ok then io.stderr:write("FAIL " .. what .. ": " .. tostring(err) .. "\n"); os.exit(1) end
end

-- login (o tema vale no ADDON_LOADED)
-- partyTell = false: o padrão antigo gravado num save de antes do #127 (vira ligado uma vez no ADDON_LOADED)
_G.LodestarDB = { theme = THEME, debug = true, partyTell = false }   -- debug: o erro de ticker e de página vai ao "chat"
step("ADDON_LOADED", function() ns.fire("ADDON_LOADED", "Lodestar") end)
step("PLAYER_LOGIN", function() ns.fire("PLAYER_LOGIN") end)
step("PLAYER_ENTERING_WORLD", function() ns.fire("PLAYER_ENTERING_WORLD") end)
assert(ns.UI.theme == (THEME == "dark" and "dark" or "light"), "o tema salvo vale")

-- um guia aberto: o primeiro de leveling que houver
if not ns.currentGuide then
	for k in pairs(ns.guides) do if k:match("^Leveling/") then step("LoadGuide", function() ns:LoadGuide(k) end); break end end
end
step("Viewer:Show", function() ns.Viewer:Show() end)
step("Viewer:Refresh", function() ns.Viewer:Refresh() end)
step("Viewer:UpdateTimers", function() ns.Viewer:UpdateTimers() end)
step("Viewer collapse", function() ns.Viewer:ToggleCollapse(); ns.Viewer:ToggleCollapse() end)
step("AdvanceStep", function() ns:AdvanceStep(1); ns:AdvanceStep(-1) end)
step("SkipQuest + Undo", function()
	local step1 = ns:GetStep()
	for _, g in ipairs(step1 and step1.goals or {}) do
		local q = ns.QuestState.QuestOf(g)
		if q then ns.QuestState:SkipQuest(q); ns.Viewer:Refresh(); ns.QuestState:Undo(); break end
	end
end)
step("Viewer empty", function() local k = ns.currentGuide.key; ns:CloseGuide(k); ns.Viewer:Refresh(); ns:LoadGuide(k, true) end)
step("TravelPanel", function() ns.TravelPanel:Toggle(); ns.TravelPanel.Refresh(); ns.TravelPanel.MeasureServices() end)
-- espera do barco (issue #110): na perna de barco, a animação no lugar da seta; na perna a pé, a seta de volta
step("Arrow wait", function()
	local T = ns.Travel
	local savedRoute, savedPW = T.Route, T.PlayerWorld
	local a, b, c = { c = 0, x = 0, y = 0 }, { c = 0, x = 100, y = 0 }, { c = 1, x = 900, y = 0 }
	local route = { leg = 2, kind = "manual", dest = { label = "Grom'gol" }, legs = {
		{ k = "walk", a = a, b = b, s = 20 },
		{ k = "ship", ship = "zeppelin", a = b, b = c, s = 240, name = "Grom'gol" },
		{ k = "walk", a = c, b = c, s = 10 } } }
	T.Route = function() return route end
	T.PlayerWorld = function() return { c = 0, x = 100, y = 0 } end
	ns.db.arrow.enabled = true
	local ok, err = pcall(function()
		ns.Waypoint:Update()
		local ar = _G.LodestarArrow
		assert(ar and ar._shown, "seta escondida")
		assert(ar.wait and ar.wait._shown, "sem a animação de espera na perna de barco")
		assert(not ar.tex._shown, "a agulha continua na perna de barco")
		local upd = ar.wait:GetScript("OnUpdate")
		for _ = 1, 30 do upd(ar.wait, 0.05) end
		-- o tique seguinte não esconde e mostra de novo (o OnHide devolveria o brilho cheio: piscaria)
		local hides, hide = 0, ar.wait.Hide
		ar.wait.Hide = function(self) hides = hides + 1; hide(self) end
		ns.Waypoint:Update()
		ar.wait.Hide = nil
		assert(ar.wait._shown and hides == 0, "a espera piscou no tique")
		route.legs[2].boarded = 1
		ns.Waypoint:Update()
		assert(ar.wait._shown and ar.wait.period == 2.4, "a bordo: giro mais lento")
		route.leg = 3; route.legs[3].b = { c = 1, x = 950, y = 40 }
		T.PlayerWorld = function() return { c = 1, x = 900, y = 0 } end
		ns.Waypoint:Update()
		assert(not ar.wait._shown, "a animação ficou na perna a pé")
	end)
	T.Route, T.PlayerWorld = savedRoute, savedPW
	assert(ok, err)
end)
-- Navegação com rota (issue #108): cada perna aparece, ancorada só pelo topo, e a linha do tempo tem altura
step("TravelPanel route", function()
	local T = ns.Travel
	local savedRoute, savedPW = T.Route, T.PlayerWorld
	local a, b, c = { c = 0, x = 0, y = 0 }, { c = 0, x = 100, y = 0 }, { c = 0, x = 900, y = 0 }
	local route = { leg = 2, kind = "guide", dest = { label = "Silvermane Stalker" }, legs = {
		{ k = "walk", a = a, b = b, s = 20, name = "Revantusk Village" },
		{ k = "flight", a = b, b = c, s = 120, name = "Aerie Peak" },
		{ k = "walk", a = c, b = c, s = 10 } } }
	T.Route = function() return route end
	T.PlayerWorld = function() return { c = 0, x = 100, y = 0 } end
	local ok, err = pcall(ns.TravelPanel.Refresh)
	T.Route, T.PlayerWorld = savedRoute, savedPW
	assert(ok, err)
	local tl = _G.LodestarTravel.timeline
	assert(tl._h >= 3 * 46, "linha do tempo sem altura: " .. tl._h)
	local shown = 0
	for _, r in ipairs(tl._kids or {}) do
		if r._shown then
			shown = shown + 1
			local pts = table.concat(r._pts or {}, " ")
			assert(pts == "TOPLEFT TOPRIGHT", "perna " .. shown .. " ancorada por " .. pts)
			assert(r.text._text and r.text._text ~= "", "perna " .. shown .. " sem texto")
		end
	end
	assert(shown == 3, "pernas na linha do tempo: " .. shown)
	-- o cartão começa abaixo do cabeçalho (#113): da linha da zona e da coluna da direita, com e sem o Limpar
	local fr = _G.LodestarTravel
	local function topo()
		local a = fr.timelineCard._ptargs.TOPLEFT
		return -a[#a]
	end
	-- o fundo do cabeçalho pelos pontos que o build() pôs (não pelas contas do Refresh): mover um rótulo sem ajustar o
	-- Refresh tem de falhar aqui
	local function off(f, pt) local a = f._ptargs[pt]; return -a[#a] end
	local function fundo()
		local esq = off(fr.dest, "TOPLEFT") + fr.dest:GetStringHeight() + off(fr.destSub, "TOPLEFT")
			+ fr.destSub:GetStringHeight()
		local dir = off(fr.total, "TOPRIGHT") + fr.total:GetStringHeight() + off(fr.eta, "TOPRIGHT")
			+ fr.eta:GetStringHeight()
		if fr.clear:IsShown() then dir = dir + off(fr.clear, "TOPRIGHT") + fr.clear:GetHeight() end
		return math.max(esq, dir)
	end
	ns.TravelPanel.Refresh()
	assert(topo() >= fundo() + 8, ("cartão em cima do cabeçalho: %d < %d"):format(topo(), fundo() + 8))
	ns.Waypoint:SetCustom("The Hinterlands", 68, 52.9, "Silvermane Stalker")
	ns.TravelPanel.Refresh()
	assert(fr.clear:IsShown() and topo() >= fundo() + 8, "com o Limpar, o cartão em cima do cabeçalho")
	ns.Waypoint:ClearCustom()
	ns.TravelPanel.Refresh()
end)
-- paradas (#117): o serviço e a coordenada entram antes do destino, Shift vai direto, × tira, chegar ou abrir a janela
-- do serviço conclui, Limpar tira tudo. O mundo de mentira: o mapa vira um quadrado de 200 jd em volta do jogador.
step("TravelPanel stops", function()
	local T, D, WP = ns.Travel, ns.Destinations, ns.Waypoint
	local pw, w, shift, repair = T.PlayerWorld, T.World, _G.IsShiftKeyDown, _G.CanMerchantRepair
	local eu = { c = 0, x = -10500, y = 1050 }
	UIParent:SetHeight(1080)              -- tela alta: a linha do tempo inteira cabe (a de 768 é o passo seguinte)
	T.PlayerWorld = function() return { c = eu.c, x = eu.x, y = eu.y } end
	T.World = function(_, x, y) return { c = 0, x = -10500 + (x or 0) * 2, y = 1000 + (y or 0) * 2 } end
	local ok, err = pcall(function()
		local fr = _G.LodestarTravel
		if not fr:IsShown() then ns.TravelPanel:Toggle() end
		D:Set("manual", { zone = "Westfall", x = 60, y = 60, label = "Silvermane Stalker" })
		local function svc(kind)
			for _, b in ipairs(fr.svc._kids or {}) do if b.kind == kind then return b end end
		end
		-- clique num serviço: parada, o destino fica
		svc("repair"):GetScript("OnClick")(svc("repair"))
		local s1 = D:Stops()[1]
		assert(#D:Stops() == 1 and s1.service == "repair" and s1.short and s1.npc, "o serviço não virou parada")
		assert(D:Get("manual").label == "Silvermane Stalker", "a parada trocou o destino")
		-- o mesmo serviço de novo: nada entra e não se avisa como se tivesse entrado (#117)
		local foi, msg = ns.Services:GoTo("repair", nil, true)
		assert(not foi and #D:Stops() == 1 and msg == ns.L.STOP_ALREADY:format(s1.label),
			"o serviço repetido virou parada (ou avisou que entrou): " .. tostring(msg))
		local r = T:Route()
		assert(r and r.kind == "manual" and r.stops and #r.stops == 1, "a rota não passa pela parada")
		assert(r.stops[1].leg < #r.legs and r.legs[r.stops[1].leg].parada == s1, "a parada não fica antes do destino")
		-- coordenada no campo (Ir): segunda parada, depois da primeira
		fr.box:SetText("30 40")
		fr.box:GetScript("OnEnterPressed")(fr.box)
		local s2 = D:Stops()[2]
		assert(#D:Stops() == 2 and s2.x == 30 and s2.y == 40 and s2.label:find("30.0, 40.0", 1, true),
			"a coordenada não virou parada")
		r = T:Route()
		assert(#r.stops == 2 and r.stops[1].dest == s1 and r.stops[2].dest == s2 and r.stops[2].leg < #r.legs,
			"a rota não vai parada 1 -> parada 2 -> destino")
		-- a seta: a parada e o que vem depois
		local goal = WP:PickTarget()
		assert(goal and goal.text:find(ns.L.STOP_THEN:format(s1.short, s2.short), 1, true),
			"a seta não diz a parada e o depois: " .. tostring(goal and goal.text))
		-- a Navegação: a lista com o ×, o marcador na linha do tempo, o tempo total com o desvio
		ns.TravelPanel.Refresh()
		assert(fr.stops:IsShown() and fr.clear:IsShown(), "a lista de paradas (ou o Limpar) não apareceu")
		local rows, marks = {}, 0
		for _, k in ipairs(fr.stops._kids or {}) do if k._shown then rows[#rows + 1] = k end end
		assert(#rows == 2 and rows[1].text._text == s1.label and rows[1].remove, "a lista não mostra as duas paradas")
		for _, k in ipairs(fr.timeline._kids or {}) do
			if k._shown and k.text._text == s1.label then marks = marks + 1 end
			if k._shown then assert(table.concat(k._pts or {}, " ") == "TOPLEFT TOPRIGHT", "linha mal ancorada") end
		end
		assert(marks == 1, "o marcador da parada não está na linha do tempo")
		assert(fr.total._text ~= "" and fr.eta._text ~= "", "sem o tempo total")
		-- Shift: vai direto (troca o destino, sem parada nova), no serviço e na coordenada
		_G.IsShiftKeyDown = function() return true end
		svc("vendor"):GetScript("OnClick")(svc("vendor"))
		assert(#D:Stops() == 2 and D:Get("manual").service == "vendor", "Shift+clique no serviço não foi direto")
		fr.box:SetText("70 70")
		fr.box:GetScript("OnEnterPressed")(fr.box)
		assert(#D:Stops() == 2 and D:Get("manual").x == 70, "Shift+Ir não foi direto")
		_G.IsShiftKeyDown = shift
		-- o × tira a parada
		rows[2].remove:GetScript("OnClick")(rows[2].remove)
		assert(#D:Stops() == 1 and D:Stops()[1] == s1 and #T:Route().stops == 1, "o × não tirou a parada")
		-- a janela do serviço: longe da parada não conta; perto, conclui
		local ws = T.World(s1.zone, s1.x, s1.y, s1.map)
		eu.x, eu.y = ws.x + 400, ws.y
		ns.fire("MERCHANT_SHOW")
		assert(#D:Stops() == 1, "vendedor aberto longe concluiu a parada")
		eu.x, eu.y = ws.x + 5, ws.y
		ns.fire("BANKFRAME_OPENED")
		assert(#D:Stops() == 1, "o banco concluiu a parada do reparo")
		_G.CanMerchantRepair = function() return false end
		ns.fire("MERCHANT_SHOW")
		assert(#D:Stops() == 1, "o vendedor que não conserta concluiu a parada do reparo")
		_G.CanMerchantRepair = function() return true end
		ns.fire("MERCHANT_SHOW")
		assert(#D:Stops() == 0, "abrir o vendedor perto da parada não a concluiu")
		r = T:Route()
		assert(r and r.kind == "manual" and #r.stops == 0, "sem a parada, a rota não seguiu para o destino")
		-- chegar perto conclui (o relógio da rota avança a perna) e a seta segue para o destino
		eu.x, eu.y = -10500, 1050
		WP:Way("20 20")
		local s3 = D:Stops()[1]
		assert(s3 and T:Route().stops[1].dest == s3, "/ls way não virou parada")
		local w3 = T.World(nil, 20, 20)
		eu.x, eu.y = w3.x + 3, w3.y
		local upd = ns.eventFrame:GetScript("OnUpdate")
		upd(ns.eventFrame, 1.01)
		assert(#D:Stops() == 0, "chegar à parada não a concluiu")
		r = T:Route()
		assert(r and #r.stops == 0 and r.kind == "manual", "depois da parada, a rota não foi ao destino")
		-- chegar à parada: a rota nova herda o caminho já calculado do trecho seguinte (não refaz a busca do zero)
		do
			eu.x, eu.y = -10500, 1050
			WP:Way("20 20")
			local rt = T:Route()
			local marca = { 1, 2, 3 }
			rt.legs[2].path, rt.legs[2].pathFail, rt.legs[2].pathAt = false, true, marca
			local w1 = T.World(nil, 20, 20)
			eu.x, eu.y = w1.x + 3, w1.y
			upd(ns.eventFrame, 1.01)
			local nr = T:Route()
			assert(#D:Stops() == 0 and nr and nr.legs[1].pathAt == marca, "depois da parada, o caminho seguinte foi perdido")
			D:ClearStops()
		end
		-- passar antes pela segunda parada também a conclui (#117): ela sai, a primeira fica e a rota volta a ela
		eu.x, eu.y = -10500, 1050
		WP:Way("20 20"); WP:Way("35 35")
		local p1 = D:Stops()[1]
		local w2 = T.World(nil, 35, 35)
		eu.x, eu.y = w2.x + 4, w2.y
		upd(ns.eventFrame, 1.01)
		assert(#D:Stops() == 1 and D:Stops()[1] == p1, "passar pela segunda parada antes da primeira não a concluiu")
		r = T:Route()
		assert(r and #r.stops == 1 and r.stops[1].dest == p1, "a rota não voltou para a primeira parada")
		-- em voo (ou a bordo), mexer na fila não refaz a rota do meio do ar: ela se refaz ao pousar (#117)
		_G.UnitOnTaxi = function() return true end
		local noAr = T:Route()
		WP:Way("45 50")
		assert(#D:Stops() == 2 and T:Route() == noAr and #noAr.stops == 1, "em voo, a parada nova refez a rota")
		upd(ns.eventFrame, 1.01)
		assert(T:Route() == noAr, "em voo, o relógio refez a rota")
		_G.UnitOnTaxi = nil
		upd(ns.eventFrame, 1.01)
		r = T:Route()
		assert(r ~= noAr and #r.stops == 2, "pousou e a rota não passou pela parada nova")
		-- zona que não se conhece: a parada não entra (nem trava a rota) e o chat diz por quê; a caixa não importa
		local fake, say, said = T.World, _G.print, nil
		T.World = function(z, ...) if z == "Lugar Nenhum" then return nil end return fake(z, ...) end
		_G.print = function(...) said = table.concat({ ... }, " "); say(...) end
		local entrou, disse = WP:Way("45 30 Lugar Nenhum")
		_G.print, T.World = say, fake
		assert(not entrou and disse and #D:Stops() == 2 and said and said:find("Lugar Nenhum", 1, true),
			"a parada fora do mapa entrou (ou o chat não disse): " .. tostring(said))
		assert(WP.ZoneKey("westfall") == "Westfall", "a zona digitada em minúsculas não achou o mapa")
		D:ClearStops()
		-- o corpo passa na frente: as paradas esperam e voltam ao reviver
		WP:Way("25 25")
		D:Set("corpse", { map = 1436, x = 10, y = 10, label = "corpo", red = true })
		r = T:Route()
		assert(r and r.kind == "corpse" and #r.stops == 0 and #D:Stops() == 1, "o corpo não passou na frente da parada")
		ns.TravelPanel.Refresh()
		assert(fr.stopsLabel._text == ns.L.V3_NAV_STOPS_WAIT, "a lista não diz que as paradas esperam o corpo")
		D:Clear("corpse")
		assert(#T:Route().stops == 1, "reviveu: a parada não voltou")
		-- Shift+clique no mapa: parada; em cima dela, tira
		WP:ClickDest(1436, 33, 33)
		assert(#D:Stops() == 2, "Shift+clique no mapa não pôs parada")
		WP:ClickDest(1436, 0, 0, { dest = D:Stops()[2], kind = "stop" })
		assert(#D:Stops() == 1, "Shift+clique em cima da parada não a tirou")
		-- Limpar: o destino manual e as paradas
		fr.clear:GetScript("OnClick")(fr.clear)
		assert(#D:Stops() == 0 and D:Get("manual") == nil, "Limpar não tirou tudo")
		-- fechar o guia leva as paradas junto (#93)
		WP:Way("40 40")
		ns.Viewer:Hide()
		assert(#D:Stops() == 0, "fechar o guia deixou a parada")
		ns.Viewer:Show()
	end)
	_G.IsShiftKeyDown, _G.CanMerchantRepair, _G.UnitOnTaxi = shift, repair, nil
	UIParent:SetHeight(0)
	D:ClearStops(); D:Clear("manual"); D:Clear("corpse")
	T.PlayerWorld, T.World = pw, w
	assert(ok, err)
end)
-- altura da Navegação (#117): muitas paradas e pernas encolhem a lista (até 4 e "+N a mais") e a linha do tempo (o
-- trecho atual, "+N" e o destino), e a janela cabe numa tela de 768. Antes: 6 paradas e 7 pernas davam 1120 px e o
-- 13º item (a perna até o destino) sumia calado.
step("TravelPanel height", function()
	local T, D = ns.Travel, ns.Destinations
	local savedRoute, savedPW = T.Route, T.PlayerWorld
	local fr = _G.LodestarTravel
	if not fr:IsShown() then ns.TravelPanel:Toggle() end
	UIParent:SetHeight(768)
	local route
	T.Route = function() return route end
	T.PlayerWorld = function() return { c = 0, x = 0, y = 0 } end
	-- nStops paradas, uma em cada uma das primeiras pernas a pé; nLegs pernas (a pé e voo alternados depois delas)
	local function monta(nStops, nLegs, atual)
		D:ClearStops()
		local legs, stops, a = {}, {}, { c = 0, x = 0, y = 0 }
		for i = 1, nLegs do
			local b = { c = 0, x = i * 100, y = 0 }
			legs[i] = { k = (i > nStops and (i - nStops) % 2 == 0) and "flight" or "walk", a = a, b = b, s = 30,
				name = "Voo " .. i }
			a = b
		end
		legs[nLegs].k = "walk"                                  -- a última perna chega a pé ao destino
		for j = 1, nStops do
			D:AddStop({ zone = "Westfall", x = j, y = j, label = "Parada " .. j, short = "P" .. j })
			local sj = D:Stops()[j]
			legs[j].parada = sj
			stops[j] = { leg = j, dest = sj }
		end
		route = { leg = atual or 1, legs = legs, stops = stops, kind = "manual", dest = { label = "Destino final" } }
		ns.TravelPanel.Refresh()
	end
	-- as linhas mostradas, de cima para baixo (a ordem de criação não é a da tela: o "+N" nasce depois)
	local function visiveis()
		local out = {}
		for _, k in ipairs(fr.timeline._kids or {}) do if k._shown then out[#out + 1] = k end end
		local function topo(k) local a = k._ptargs.TOPLEFT; return -a[#a] end
		table.sort(out, function(x, y) return topo(x) < topo(y) end)
		return out
	end
	local ok, err = pcall(function()
		for _, caso in ipairs({ { 6, 7 }, { 2, 3 }, { 0, 9 }, { 1, 3 }, { 1, 5 }, { 2, 6 }, { 6, 7, 3 }, { 9, 12 } }) do
			local nS, nL, atual = caso[1], caso[2], caso[3]
			monta(nS, nL, atual)
			local nome = ("%d paradas, %d pernas%s"):format(nS, nL, atual and (", na perna " .. atual) or "")
			assert(fr._h <= 768 - 64, nome .. ": a janela passou da tela (" .. fr._h .. " px)")
			local vis = visiveis()
			local fim = vis[#vis]
			assert(fim and fim.text._text == "Destino final", nome .. ": o destino final sumiu da linha do tempo ("
				.. tostring(fim and fim.text._text) .. ")")
			local itens = nL + nS - (atual and (atual - 1) + math.min(nS, atual - 1) or 0)
			if #vis < itens then
				local mais = false
				for _, k in ipairs(vis) do
					if k.text._text and k.text._text:find("^%+%d") then mais = true end
					assert(table.concat(k._pts or {}, " ") == "TOPLEFT TOPRIGHT", nome .. ": linha mal ancorada")
				end
				assert(mais, nome .. ": a linha do tempo encolheu sem o \"+N\"")
				for _, k in ipairs(vis) do
					assert(not (k.text._text or ""):find("^%+1 "), nome .. ": \"+1\" no lugar de um item só")
				end
			end
			local linhas = 0
			for _, k in ipairs(fr.stops._kids or {}) do if k._shown and k.remove then linhas = linhas + 1 end end
			assert(linhas <= 4 and (nS == 0 or linhas >= 1), nome .. ": paradas na lista: " .. linhas)
			if linhas < nS then
				assert(fr.stopsMore:IsShown() and fr.stopsMore._text == ns.L.V3_NAV_STOPS_MORE:format(nS - linhas),
					nome .. ": a lista encolheu sem o \"+N a mais\"")
			else
				assert(not fr.stopsMore:IsShown(), nome .. ": \"+N a mais\" com todas as paradas na lista")
			end
		end
		-- poucas: tudo aparece, como antes (as feitas também)
		monta(1, 2)
		assert(#visiveis() == 3 and not fr.stopsMore:IsShown(), "1 parada e 2 pernas: a linha do tempo encolheu")
	end)
	T.Route, T.PlayerWorld = savedRoute, savedPW
	route = nil
	D:ClearStops()
	UIParent:SetHeight(0)
	ns.TravelPanel.Refresh()
	assert(ok, err)
end)
for _, id in ipairs({ "home", "leveling", "dungeons", "gear", "collections", "legacy", "rares", "characters",
	"class", "dungeonguides", "reputation",
	"attunements", "events", "professions" }) do
	step("Hub:" .. id, function() ns.Hub:Show(id); ns.Hub:Show(id) end)
end
-- o modo Sets do Equipamento (#147): a lista da classe (guerreiro, Aliança), o detalhe com as peças e onde fazer
step("GearSets", function()
	ns.Hub:Show("gear")
	local page = ns.GearSets._page
	assert(page and page.mode, "a página Equipamento sem o seletor")
	local b3 = page.mode.buttons[3]
	assert(b3 and b3.value == -1, "o seletor sem o modo Sets")
	b3:Click()
	assert(page.sets:IsShown() and not page.table:IsShown() and not page.side:IsShown(), "o modo Sets não trocou a tela")
	local sets = ns.GearSets:Sets()
	local valor, heroismo
	for _, s in ipairs(sets) do
		if s.id == 189 then valor = s end
		if s.id == 511 then heroismo = s end
		assert(s.c == 0 or ns.GearSets.Has(s.c, 1), "set de outra classe na lista: " .. s.n)
		assert(not s.f or s.f == "" or s.f == "A", "set de PvP da Horda para a Aliança: " .. s.n)
	end
	assert(valor and heroismo, "o guerreiro sem Battlegear of Valor (0) ou de Heroism (0.5)")
	ns.GearSets:Select(511); ns.Hub:Show("gear")
	local box = page.sets
	assert(box.title:GetText() == heroismo.n and box.prows[1]:IsShown(), "o detalhe do 0.5")
	local where = ns.GearSets:Where(heroismo)
	assert(where[1] and where[1].title and where[1].action, "onde fazer do 0.5 sem a quest e o guia")
	ns.GearSets:Select(189)
	local w0 = ns.GearSets:Where(valor)
	assert(#w0 > 1 and w0[1].n >= w0[2].n, "as masmorras do 0 fora da ordem de mais peças")
	-- o Guia só pelo aceite da quest: o `##id` de NPC/item/mob com o mesmo número não conta (9061 abria a sintonia
	-- de AQ)
	local g9061 = ns.GearSets.GuideWithQuest(9061)
	assert(not (g9061 and g9061.key:find("Ahn", 1, true)), "9061 abriu a sintonia de AQ: " .. tostring(g9061 and g9061.key))
	local g8937 = ns.GearSets.GuideWithQuest(8937)
	assert(g8937 and g8937.key == "Attunements/Alliance/Dungeon Set 2 (Alliance)",
		"o 0.5 do guerreiro da Aliança não abre o Dungeon Set 2: " .. tostring(g8937 and g8937.key))
	page.mode.buttons[1]:Click()
	assert(page.table:IsShown() and not page.sets:IsShown(), "voltar ao modo Agora")
end)
-- Profissões (#149): a página com o plano de cada uma, a rota viva (treino, circuito, criação) e as condições de skill
step("Professions", function()
	local P = ns.Profs
	local n0, s0 = ns.NumSkillLines, ns.SkillLine
	local skills = { { name = "Mining", rank = 60, maxRank = 75 }, { name = "Blacksmithing", rank = 30, maxRank = 75 } }
	ns.NumSkillLines = function() return #skills end
	ns.SkillLine = function(i) return skills[i] end
	local s, m = P.Skill(186)
	assert(s == 60 and m == 75 and P.Skill(171) == nil, "o skill lido do cliente")
	assert(ns:EvalCondition("skill(186)<65") and not ns:EvalCondition("skill(186)>=65")
		and ns:EvalCondition("skillmax(186)>=75") and not ns:EvalCondition("skill(171)>=1")
		and ns:EvalCondition("skill(171)<1"), "as condições de skill no guia")
	for _, l in ipairs(P.LINES) do
		local plan = P:Build(l.id)
		assert(plan and plan.itens and plan.linhas, "o plano de " .. l.en)
	end
	local mine = P:Build(186)
	local temLoop, temTreino
	for _, it in ipairs(mine.itens) do
		if it.kind == "loop" then temLoop = true end
		if it.kind == "train" and it.cap == 150 then temTreino = true end
	end
	assert(temLoop and temTreino, "Mineração 60/75: o treino de Jornaleiro e o circuito")
	-- os treinos especiais: o livro de Culinária de Especialista e o Artesão da Ferraria (Brikk Keencraft)
	skills[3] = { name = "Cooking", rank = 140, maxRank = 150 }
	local fac = UnitFactionGroup("player") == "Horde" and "H" or "A"
	local livro
	for _, it in ipairs(P:Build(185).itens) do
		if it.kind == "train" and it.cap == 225 then livro = it end
	end
	assert(livro and livro.npc == ns.profSpecial[185].EXPERT[fac].id and livro.note:find("Expert Cookbook", 1, true),
		"Culinária 140/150: o livro de Especialista no vendedor da facção")
	skills[2] = { name = "Blacksmithing", rank = 210, maxRank = 225 }
	local mestre
	for _, it in ipairs(P:Build(164).itens) do
		if it.kind == "train" and it.cap == 300 then mestre = it end
	end
	assert(mestre and mestre.npc == 2836, "Ferraria 210/225: o Artesão com Brikk Keencraft")
	skills[2], skills[3] = { name = "Blacksmithing", rank = 30, maxRank = 75 }, nil
	local bs = P:Build(164)
	local temCraft, ultimo, refaz = false, 30, false
	local SHORT = ns.L.PROF_CRAFT_SHORT:format(0):match("^[^0]+")
	-- o próximo passo que não é material (a compra da receita conta: é aprender)
	local function proximo(lista, i)
		for j = i + 1, #lista do
			local o = lista[j]
			if not ((o.kind == "buy" or o.kind == "collect") and not o.spell) then return o end
		end
	end
	for i, it in ipairs(bs.itens) do
		if it.kind == "craft" then
			temCraft = true
			-- o de criar de novo (depois de juntar mais) repete o fim do lote; os outros, não se sobrepõem
			assert(it.to > ultimo or (refaz and it.to == ultimo),
				"Ferraria: as faixas não se sobrepõem (" .. it.to .. " depois de " .. ultimo .. ")")
			-- no meio da receita, o criar sai sem o material (need: o lote seguinte cobre); no fim dela, espera o
			-- skill (a receita seguinte pode pedir o skill que falta)
			local o = proximo(bs.itens, i)
			local meio = o and o.kind == "craft" and o.name == it.name
			assert((meio and it.need and #it.need > 0) or (not meio and not it.need),
				it.name .. " até " .. it.to .. ": need " .. tostring(it.need ~= nil) .. " (meio " .. tostring(meio) .. ")")
			ultimo, refaz = it.to, false
		elseif (it.kind == "buy" or it.kind == "collect") and not it.sem then      -- a ferramenta não tem faixa
			local junta = it.note and it.note:find(SHORT, 1, true)
			assert(it.to and (it.to > ultimo or (junta and it.to == ultimo)), "o material vale só até o fim da faixa dele")
			assert(not junta == not it.ifless, "juntar mais só com menos que o pedido na bolsa (ifless)")
			if junta then refaz = true end
		end
	end
	assert(temCraft and ultimo == 300, "Ferraria: do 30 ao 300 (" .. ultimo .. ")")
	-- cada receita de treinador que o plano usa tem o passo de aprender antes do primeiro "fazer" dela
	local aprende, ok2 = {}, true
	for _, it in ipairs(bs.itens) do
		if it.kind == "learnrc" then aprende[it.spell] = true end
		if it.kind == "craft" then
			for _, r in ipairs(ns.profRecipes[164]) do
				if r.n == it.name and r.src == 0 and not r.a and not aprende[r.id] then ok2 = false end
			end
		end
	end
	assert(ok2, "Ferraria: aprender a receita no treinador antes de fazê-la")
	-- As ferramentas (#149): o cliente pede a ferramenta na bolsa para criar (o martelo, o bastão rúnico, a chave) e
	-- para colher (a picareta, a faca; a vara equipada). Sem ela, a rota compra (ou cria) antes do primeiro passo que
	-- pede; o passo sai com qualquer item que serve na bolsa.
	local function comFerramentas(id, itens)
		local tem, viu = {}, {}
		local function serve(cat)
			for _, x in ipairs(ns.profTools[cat].sat) do
				if tem[x] or (G.FAKE_BAG and G.FAKE_BAG[x]) then return true end
			end
		end
		for i, it in ipairs(itens) do
			-- minerar (o minério, a barra) e esfolar da parceira pedem a picareta e a faca
			if it.kind == "collect" then
				local k = (ns.profReagents[it.item][3] or ""):match("^(%a+)")
				local c = (k == "m" or k == "smelt") and 165 or k == "s" and 166 or nil
				assert(not c or serve(c), id .. ": " .. it.name .. " sem a ferramenta da parceira")
			end
			if it.sem then
				-- o passo da ferramenta: some com qualquer item que serve (o `only` com not hasitem de cada um)
				assert(it.kind ~= "loop" and #it.sem > 0, id .. ": a ferramenta sem a lista do que serve")
				local propria = false                 -- a compra da ferramenta (o item está na lista do que serve)
				for _, x in ipairs(it.sem) do if x == it.item then propria = true end end
				if it.kind == "buy" and propria then tem[it.item] = true; viu[#viu + 1] = it end
				if it.kind == "craft" then
					assert(it.tool and it.n == 1 and not it.to, id .. ": criar 1 ferramenta, até tê-la na bolsa")
					tem[it.tool] = true; viu[#viu + 1] = it
				end
			elseif it.kind == "craft" then
				for _, rc in ipairs(ns.profRecipes[id]) do
					if rc.n == it.name then
						for _, c in ipairs(rc.tl or {}) do
							assert(serve(c), id .. ": " .. it.name .. " sem a ferramenta " .. ns.profTools[c].n)
						end
					end
				end
			elseif it.kind == "loop" then
				local c = ns.profLineTools[id]
				assert(not c or serve(c), id .. ": colher sem a ferramenta")
			end
		end
		return viu
	end
	local vbs = comFerramentas(164, bs.itens)
	-- (com Mineração 60, a barra vem de minerar: a picareta antes, e o martelo)
	local martelo, picareta = nil, nil
	for k, v in ipairs(vbs) do
		if v.item == 5956 then martelo = v end
		if v.item == 2901 then picareta = k end
	end
	assert(martelo and martelo.note == ns.L.PROF_TOOL_BUY and martelo.zone, "Ferraria: comprar o Blacksmith Hammer no vendedor")
	assert(picareta, "Ferraria com Mineração: a picareta para minerar o material")
	local corpo = P.Body(164, bs.itens)
	assert(corpo:find("only not hasitem(5956) not hasitem(260811)", 1, true)
		and corpo:find("buy 1 Blacksmith Hammer##5956", 1, true), "o passo do martelo some com ele na bolsa")
	local pagina = false
	for _, l in ipairs(bs.linhas) do if l.title == ns.L.PROF_TOOL_T:format("Blacksmith Hammer") then pagina = true end end
	assert(pagina, "a página mostra o martelo")
	-- já com o martelo (ou o que serve) na bolsa: nenhum passo
	G.FAKE_BAG = { [260811] = 1 }
	assert(#comFerramentas(164, P:Build(164).itens) == 0, "Ferraria com a ferramenta: sem comprar o martelo")
	G.FAKE_BAG = nil
	-- Encantamento do zero: o Runed Copper Rod (receita automática) antes do primeiro encantamento, com o material
	local enc = P:Build(333)
	local venc = comFerramentas(333, enc.itens)
	assert(venc[1] and venc[1].tool == 6218, "Encantamento: criar o Runed Copper Rod")
	local ce = P.Body(333, enc.itens)
	local soRod = ce:match("  only ([^\n]*)\n[^\n]*\n  craft 1× Runed Copper Rod |complete hasitem%(6218%)")
	assert(soRod and soRod:find("not hasitem(6218) not hasitem(6339)", 1, true), "o criar do bastão: " .. tostring(soRod))
	assert(ns:EvalCondition(soRod), "sem o bastão, o passo vale")
	G.FAKE_BAG = { [6339] = 1 }
	assert(not ns:EvalCondition(soRod), "com o bastão de prata, o de cobre não se cria")
	G.FAKE_BAG = nil
	local temSilver = false
	for _, v in ipairs(venc) do if v.tool == 6339 then temSilver = true end end
	assert(temSilver, "Encantamento: o Runed Silver Rod para as receitas do 110 em diante")
	-- a receita da ferramenta se aprende na mesma visita ao treinador (com as receitas que o skill já deixa)
	local function mesmaVisita(itens, sp, nome)
		for k, it in ipairs(itens) do
			if it.kind == "learnrc" and it.spell == sp then
				local a = itens[k - 1]
				return it.note == ns.L.PROF_LEARN_TOOL:format(nome) and a and a.kind == "learnrc" and a.npc == it.npc
			end
		end
	end
	assert(mesmaVisita(enc.itens, 7795, "Runed Silver Rod"), "Encantamento: o Runed Silver Rod na mesma visita ao treinador")
	-- a ferramenta da primeira receita da visita também (o Truesilver Rod com o Enchant Cloak - Greater Defense)
	for k, it in ipairs(enc.itens) do
		if it.kind == "learnrc" and it.sem then
			local a, d = enc.itens[k - 1], enc.itens[k + 1]
			assert((a and a.kind == "learnrc" and a.npc == it.npc) or (d and d.kind == "learnrc" and d.npc == it.npc),
				"Encantamento: a receita da ferramenta " .. it.spell .. " numa volta só ao treinador")
		end
	end
	-- a receita que pede a ferramenta que não dá para ter no skill dela (o Runed Arcanite Rod só no 290, de item
	-- que não se vende) fica fora do plano, por mais barata que seja
	local barata = { id = 999001, n = "Teste Arcanite", item = 0, c = 1, min = 1, y = 300, g = 300, src = 0, a = 1,
		tl = { 377 }, r = { 247786, 1 } }
	table.insert(ns.profRecipes[333], barata)
	local usou = false
	for _, it in ipairs(P:Build(333).itens) do if it.name == barata.n then usou = true end end
	table.remove(ns.profRecipes[333])
	assert(not usou, "Encantamento: a receita sem o bastão que dá para ter ficou no plano")
	-- Engenharia do zero: o martelo (vendedor), depois a Arclight Spanner (aprender e criar)
	local eng = P:Build(202)
	-- (a chave também é receita de skill: a rota a aprende e cria antes; o passo da ferramenta pede só uma na bolsa,
	-- e o "limpar a bolsa" manda guardar uma)
	local veng, aprendeChave, guarda = comFerramentas(202, eng.itens), nil, false
	for k, it in ipairs(eng.itens) do
		if it.kind == "learnrc" and it.spell == 7430 then aprendeChave = aprendeChave or k end
		if it.tool == 6219 then assert(aprendeChave and aprendeChave < k, "Engenharia: aprender a chave antes de criá-la") end
		if it.kind == "craft" and it.name == "Arclight Spanner" and not it.tool and it.note then
			guarda = it.note:find(ns.L.PROF_CRAFT_KEEP, 1, true) ~= nil
		end
	end
	local iM, iC = nil, nil                       -- (com Mineração, a picareta vem antes: a pedra é minerada)
	for k, v in ipairs(veng) do
		if v.item == 5956 then iM = k end
		if v.tool == 6219 then iC = k end
	end
	assert(iM and iC and iM < iC and guarda, "Engenharia: o martelo, depois a Arclight Spanner (guardar uma das feitas)")
	-- sem Mineração (a barra na AH), a chave não é receita de skill: só ferramenta, aprendida na visita de antes
	local s1 = skills[1]
	skills[1] = { name = "Herbalism", rank = 1, maxRank = 75 }
	assert(mesmaVisita(P:Build(202).itens, 7430, "Arclight Spanner"),
		"Engenharia: a Arclight Spanner na mesma visita ao treinador")
	skills[1] = s1
	-- a fundição do treinador que o jogador não sabe (só a do cobre vem com a Mineração): a rota a ensina no
	-- treinador de Mineração antes do primeiro `collect` da barra — e a das barras que entram nela (o estanho no
	-- bronze, o ferro no aço), na mesma visita; o que entra do vendedor (o carvão), comprar; a de quest (Dark Iron),
	-- só sabida. O custo da barra é o do que entra.
	local s1, s2 = skills[1], skills[2]
	assert(P.Source(3860, { [186] = { s = 200, m = 225 } }) == "gather"
		and P.Source(3860, { [186] = { s = 150, m = 150 } }) ~= "gather", "o Mithril: a rota ensina a fundição com a Mineração 175")
	assert(P.Source(11371, { [186] = { s = 250, m = 300 } }) ~= "gather", "a Dark Iron: só sabendo a fundição de quest")
	local m300 = { [186] = { s = 300, m = 300 } }
	local _, cAco = P.Source(3859, m300)
	local _, cFerro = P.Source(3575, m300)
	local _, cCarvao = P.Source(3857, m300)
	assert(cAco >= cFerro + cCarvao, "o aço custa o ferro e o carvão (" .. cAco .. ")")
	local porSp = {}
	for _, f in pairs(ns.profSmelt) do porSp[f.sp] = f end
	local function fundicoes(linha, mineracao, sk)
		skills[1], skills[2] = { name = "Mining", rank = mineracao, maxRank = 300 },
			{ name = P.BY_ID[linha].en, rank = sk, maxRank = sk < 75 and 75 or sk < 150 and 150 or sk < 225 and 225 or 300 }
		local sabeF, comprou, fundiu, coletou, zonas = {}, {}, {}, false, {}
		for k, it in ipairs(P:Build(linha).itens) do
			local fs = it.kind == "learnrc" and porSp[it.spell]
			if it.kind == "craft" then coletou = false end
			-- as fundições do material de uma receita numa visita (bronze e prata: não volta ao treinador no meio)
			assert(not (fs and coletou), "a fundição " .. (fs and fs.n or "") .. " depois de juntar o material da receita")
			if it.kind == "collect" then coletou = true; if it.zone then zonas[#zonas + 1] = it.zone end end
			if fs then
				sabeF[it.spell] = true
				assert(it.note == ns.L.PROF_LEARN_SMELT:format(fs.n), "a nota de aprender a fundição")
				local ok = false
				for _, x in ipairs(fs.t) do if x == it.npc then ok = true end end
				assert(ok, fs.n .. ": num treinador que a ensina")
				local a = P:Build(linha).itens[k - 1]
				if a and a.kind == "learnrc" and porSp[a.spell] then
					assert(a.npc == it.npc, fs.n .. ": as fundições da mesma barra numa visita")
				end
			elseif it.kind == "buy" then
				comprou[it.item] = true
			elseif it.kind == "collect" and ns.profSmelt[it.item] then
				fundiu[it.item] = true
				local function anda(b)
					local f = ns.profSmelt[b]
					if not f then return end
					assert(not f.t or sabeF[f.sp], it.name .. ": fundir sem aprender " .. f.n)
					for i = 1, #f.r - 1, 2 do
						if ns.profReagents[f.r[i]][2] == 1 then
							assert(comprou[f.r[i]], it.name .. ": sem comprar " .. ns.profReagents[f.r[i]][1])
						else anda(f.r[i]) end
					end
				end
				anda(it.item)
				assert(it.note:find(ns.L.PROF_MAT_SMELT:match("^[^%(]+"), 1, true) and it.zone, it.name .. ": minerar e fundir, no minério")
				-- a zona tem todos os minérios da barra (o bronze: cobre e estanho), e a nota diz quais
				local function minas(b)
					local f = ns.profSmelt[b]
					for i = 1, #f.r - 1, 2 do
						local rr = ns.profReagents[f.r[i]]
						local no = rr[3]:match("^m:([^:]+)")
						if no then
							assert(it.note:find(rr[1], 1, true), it.name .. ": a nota sem " .. rr[1])
							local tem = false
							for _, n in ipairs(ns.profNodes[186]) do
								if n.n == no and #(n.z[it.zone] or "") > 0 then tem = true end
							end
							assert(tem, it.name .. ": " .. it.zone .. " sem " .. no)
						elseif rr[2] ~= 1 and rr[2] ~= (UnitFactionGroup("player") == "Horde" and "H" or "A") then
							minas(f.r[i])
						end
					end
				end
				minas(it.item)
			end
		end
		return fundiu, sabeF, zonas
	end
	local fb, sb = fundicoes(164, 200, 100)
	assert(fb[2841] and sb[3304], "Ferraria 100 com Mineração 200: o bronze, com a fundição do estanho")
	-- na Horda em Kalimdor, o melhor cobre (Durotar) não tem estanho: o bronze vai aonde há os dois
	-- (o cliente falso não tem mapas: o continente pelo nome da zona)
	local KAL = { Durotar = 1, Mulgore = 1, ["The Barrens"] = 1, Darkshore = 1, Ashenvale = 1, ["Thousand Needles"] = 1,
		Desolace = 1, ["Stonetalon Mountains"] = 1, Teldrassil = 1, Orgrimmar = 1, ["Thunder Bluff"] = 1, Tanaris = 1,
		Feralas = 1, ["Dustwallow Marsh"] = 1, Azshara = 1, Felwood = 1, ["Un'Goro Crater"] = 1, Silithus = 1,
		Winterspring = 1, Moonglade = 1, Darnassus = 1 }
	local fg0, pw0, w0 = G.UnitFactionGroup, ns.Travel.PlayerWorld, ns.Travel.World
	G.UnitFactionGroup = function() return "Horde", "Horda" end
	ns.Travel.PlayerWorld = function() return { c = 1, x = 50, y = 50 } end
	ns.Travel.World = function(z, x, y) return { c = KAL[z] and 1 or 0, x = x, y = y } end
	local okH, fh, _, zh = pcall(fundicoes, 164, 200, 100)
	local okC, _, _, zc = pcall(fundicoes, 164, 150, 60)          -- a Coarse Stone (o melhor nó é o de Arathi)
	assert(okC, zc)
	for _, z in ipairs(zc) do zh[#zh + 1] = z end
	-- o material de colher no continente do jogador (a erva da Alquimia também)
	local herbasK = {}
	if okH then
		skills[3] = { name = "Herbalism", rank = 150, maxRank = 150 }
		skills[2] = { name = "Alchemy", rank = 60, maxRank = 75 }
		for _, it in ipairs(P:Build(171).itens) do
			if it.kind == "collect" and (ns.profReagents[it.item][3]):match("^h:") then herbasK[#herbasK + 1] = it.zone end
		end
		skills[3] = nil
	end
	G.UnitFactionGroup, ns.Travel.PlayerWorld, ns.Travel.World = fg0, pw0, w0
	assert(okH, fh)
	assert(fh[2841], "Horda em Kalimdor: o bronze")
	-- (todo material de colher: as barras, a pedra da Mineração)
	for _, z in ipairs(zh) do assert(KAL[z], "Horda em Kalimdor: o material em " .. z .. " (outro continente)") end
	assert(#herbasK > 0, "Alquimia em Kalimdor: colher as ervas")
	for _, z in ipairs(herbasK) do assert(KAL[z], "Horda em Kalimdor: a erva em " .. z .. " (outro continente)") end
	local fg = fundicoes(164, 300, 140)
	assert(fg[2841] and fg[2842], "Ferraria 140 com Mineração 300: bronze e prata (Silvered Bronze Gauntlets)")
	local fa = fundicoes(164, 300, 186)
	local fe = fundicoes(202, 300, 171)
	assert(fa[3859] or fe[3859], "o aço: o ferro e o carvão")
	skills[1], skills[2] = s1, s2
	-- no 300, nada a subir: sem rota só para comprar a ferramenta
	local s1b = skills[1]
	skills[1] = { name = "Mining", rank = 300, maxRank = 300 }
	local m300 = P:Build(186)
	skills[1] = s1b
	assert(#m300.itens == 0 and #m300.linhas == 0, "Mineração 300 sem a picareta: nada (" .. #m300.itens .. ")")
	skills[1] = { name = "Skinning", rank = 255, maxRank = 300 }
	local sk255 = P:Build(393)
	skills[1] = s1b
	-- sem lugar para o nível (Esfolamento 255 no 18): nada a colher, nem a faca
	assert(#sk255.itens == 0 and #sk255.linhas == 1, "Esfolamento 255 no 18: só o aviso de sem lugar (" .. #sk255.itens .. ")")
	-- nem o treino da faixa sem lugar (o de Artesão pede o nível 35): Esfolamento 225/225 no 18, a rota vazia
	skills[1] = { name = "Skinning", rank = 225, maxRank = 225 }
	local sk225 = P:Build(393)
	skills[1] = s1b
	assert(#sk225.itens == 0, "Esfolamento 225/225 no 18: sem o treino que o nível não deixa (" .. #sk225.itens .. ")")
	-- a coleta: a ferramenta logo depois de aprender e antes do treino da faixa (a pesca: equipar a vara)
	local function ferrPrimeiro(c, pl)
		comFerramentas(c[1], pl.itens)
		local k = 1
		while pl.itens[k] and pl.itens[k].kind == "learn" do k = k + 1 end
		local it = pl.itens[k]
		assert(it and it.kind == "buy" and it.item == c[2] and it.zone, c[1] .. ": a ferramenta depois de aprender")
		assert((c[1] == 356) == (it.note == ns.L.PROF_TOOL_POLE), c[1] .. ": a nota da vara")
	end
	for _, c in ipairs({ { 186, 2901 }, { 393, 7005 }, { 356, 6256 } }) do ferrPrimeiro(c, P:Build(c[1])) end
	-- a Dwarven Fishing Pole (arma de fogo) e a Primitive Fishing Pole (arma de haste) na bolsa não pescam: a vara
	-- continua; a Fishing Pole na bolsa, sim (sem a compra)
	for _, x in ipairs({ 3567, 276203 }) do
		G.FAKE_BAG = { [x] = 1 }
		ferrPrimeiro({ 356, 6256 }, P:Build(356))
	end
	G.FAKE_BAG = { [6256] = 1 }
	for _, it in ipairs(P:Build(356).itens) do assert(not (it.kind == "buy" and it.item == 6256), "com a vara: sem a compra") end
	G.FAKE_BAG = nil
	-- o reagente que só a Aliança vende (Thunder Ale): de vendedor para a Aliança; para a Horda, não
	assert(P.Source(2686, {}) == "vendor", "Thunder Ale: vendedor da Aliança")
	local fgV = G.UnitFactionGroup
	G.UnitFactionGroup = function() return "Horde", "Horda" end
	local srcH = P.Source(2686, {})
	G.UnitFactionGroup = fgV
	assert(srcH ~= "vendor", "Thunder Ale: nenhum vendedor da Horda (" .. tostring(srcH) .. ")")
	-- o Artesão da Pesca é a quest de pescar (Nat Pagle): a vara antes dela (Pesca 225/225 no 60)
	local lvlF = _G.UnitLevel
	_G.UnitLevel = function() return 60 end
	skills[1] = { name = "Fishing", rank = 225, maxRank = 225 }
	local pesca = P:Build(356)
	skills[1] = s1b
	_G.UnitLevel = lvlF
	ferrPrimeiro({ 356, 6256 }, pesca)
	assert(pesca.itens[2] and pesca.itens[2].kind == "train", "Pesca 225: a quest de Artesão depois da vara")
	-- a Horda treina o Artesão de Pesca com o Katoom the Angler (o treinador ensina: sem a quest do Nat Pagle)
	local fgK = G.UnitFactionGroup
	G.UnitFactionGroup = function() return "Horde", "Horda" end
	_G.UnitLevel = function() return 60 end
	skills[1] = { name = "Fishing", rank = 225, maxRank = 225 }
	local pescaH = P:Build(356)
	skills[1] = s1b
	_G.UnitLevel = lvlF
	G.UnitFactionGroup = fgK
	local trH = pescaH.itens[2]
	assert(trH and trH.kind == "train" and trH.npc == 14740 and not (trH.note or ""):find("Nat Pagle", 1, true),
		"Pesca 225 da Horda: o Katoom the Angler (" .. tostring(trH and trH.n) .. ")")
	-- a Culinária com a Pesca (a parceira): o peixe cru se pesca — a vara antes, a zona da facção —, não se compra
	_G.UnitLevel = function() return 60 end
	-- a rota de Pesca: cada circuito com pontos para a facção (o NPC de pesca da vila dela; o da outra, não)
	for _, lado in ipairs({ "Alliance", "Horde" }) do
		local fgP = G.UnitFactionGroup
		G.UnitFactionGroup = function() return lado, lado end
		skills[1] = { name = "Fishing", rank = 1, maxRank = 75 }
		local loops = 0
		for _, it in ipairs(P:Build(356).itens) do
			if it.kind == "loop" then
				loops = loops + 1
				assert(#it.pts > 0, lado .. ": o circuito de pesca em " .. it.zone .. " sem ponto")
			end
		end
		G.UnitFactionGroup = fgP
		skills[1] = s1b
		assert(loops > 0, lado .. ": a rota de Pesca")
	end
	for _, caso in ipairs({ { "Alliance", 300 }, { "Horde", 300 }, { "Alliance", 100 }, { "Horde", 100 } }) do
		local lado, pv = caso[1], caso[2]
		local fgC = G.UnitFactionGroup
		G.UnitFactionGroup = function() return lado, lado end
		skills[1] = { name = "Fishing", rank = pv, maxRank = 300 }
		local co = P:Build(185)
		local inimiga = P.ENEMY[lado == "Horde" and "H" or "A"]
		local pescou, vara = 0, nil
		for k, it in ipairs(co.itens) do
			local r = it.item and ns.profReagents[it.item]
			local peixe = r and r[3]:match("^f:")
			if it.kind == "buy" and it.item == 6256 then vara = vara or k end
			-- o peixe que a Pesca do jogador alcança (o skill da fonte) não se compra
			local req = peixe and tonumber(r[3]:match("(%d+)$"))
			assert(not (peixe and it.kind == "buy" and req <= pv), lado .. ": " .. tostring(it.name) .. " comprado com a Pesca " .. pv)
			if peixe and it.kind == "collect" then
				pescou = pescou + 1
				assert(vara and vara < k, lado .. ": a vara antes de pescar " .. it.name)
				assert(it.zone and not inimiga[it.zone], lado .. ": onde pescar " .. it.name .. " (" .. tostring(it.zone) .. ")")
				-- o lugar da nota: o cardume (com o ponto), a subzona, ou a água aberta da zona (sem ponto)
				local nota, esc = it.note or "", nil
				for _, o in ipairs(ns.profFishFor[it.item]) do
					if o.z == it.zone and (o.pool or o.sub) and nota:find(o.pool or o.sub, 1, true) then esc = esc or o end
				end
				for _, o in ipairs(ns.profFishFor[it.item]) do
					if o.z == it.zone and not (o.pool or o.sub) then esc = esc or o end
				end
				assert(esc and nota:find(ns.LocalizedZone(it.zone), 1, true), it.name .. " não sai em " .. it.zone .. ": " .. nota)
				assert((it.x ~= nil) == (esc.pts ~= nil), it.name .. ": o ponto só no cardume")
				-- o lugar que a Pesca do jogador pesca sem escapar (o nível + 95, até 300); a vila dela ou nenhuma
				assert(math.min(300, esc.r + 95) <= pv, it.name .. ": " .. it.zone .. " pede mais que " .. pv)
				assert(not esc.f or esc.f == (lado == "Horde" and "H" or "A"), it.name .. ": a vila da outra facção")
			end
		end
		assert(pcall(P.Body, 185, co.itens), lado .. ": o guia da Culinária com a Pesca " .. pv)
		G.UnitFactionGroup = fgC
		assert(pescou > 0, lado .. ": a Culinária com a Pesca " .. pv .. " pesca o peixe (" .. pescou .. ")")
		-- sem a Pesca: o peixe cru não tem fonte (nem vendedor nem pesca)
		skills[1] = s1b
		for _, it in ipairs(P:Build(185).itens) do
			local r = it.item and ns.profReagents[it.item]
			assert(not (r and r[3]:match("^f:") and it.kind == "collect"), "sem a Pesca, nada de pescar")
		end
	end
	-- onde pescar (a Brilliant Smallfish, só neste lugar): o cardume (o ponto), a subzona, a zona longe das subzonas
	-- sem ele, a zona inteira (sem ponto: a nota diz, e o guia sem |goto); a vila da Horda, nada para a Aliança
	local ff = ns.profFishFor[6291]
	skills[1] = { name = "Fishing", rank = 300, maxRank = 300 }
	local L_ = ns.L
	for _, c in ipairs({
		{ { z = "Elwynn Forest", p = 85, r = -70, pool = "X School", pts = "8080" }, L_.PROF_FISH_POOL:format("X School", ns.LocalizedZone("Elwynn Forest")) },
		{ { z = "Elwynn Forest", p = 59, r = -70, sub = "Y Sub" }, L_.PROF_FISH_IN:format("Y Sub", ns.LocalizedZone("Elwynn Forest")) },
		{ { z = "Teldrassil", p = 59, r = -70, fora = { "Rut'theran Village", "W" } },
			L_.PROF_FISH_ZONE_BUT:format(ns.LocalizedZone("Teldrassil"), "Rut'theran Village, W") },
		{ { z = "Elwynn Forest", p = 59, r = -70 }, L_.PROF_FISH_ZONE:format(ns.LocalizedZone("Elwynn Forest")) },
		{ { z = "Elwynn Forest", p = 59, r = -70, sub = "Z Sub", f = "H" }, L_.PROF_MAT_FISH },
	}) do
		ns.profFishFor[6291] = { c[1] }
		local co = P:Build(185)
		local achou
		for _, it in ipairs(co.itens) do
			if it.kind == "collect" and it.item == 6291 then
				achou = true
				assert((it.note or ""):sub(-#c[2]) == c[2], "Smallfish: " .. tostring(it.note) .. " ~= " .. c[2])
				assert((it.x ~= nil) == (c[1].pts ~= nil), "Smallfish: o ponto só no cardume")
			end
		end
		assert(achou, "Smallfish pescada")
		local ok, body = pcall(P.Body, 185, co.itens)
		assert(ok, "o guia com o peixe: " .. tostring(body))
		local linha = body:match("collect %d+ Raw Brilliant Smallfish##6291[^\n]*")
		assert(linha and (linha:find("|goto", 1, true) ~= nil) == (c[1].pts ~= nil), "o |goto só com o ponto: " .. tostring(linha))
	end
	-- o continente do jogador antes da chance; o skill antes do continente
	local pwF, wF = ns.Travel.PlayerWorld, ns.Travel.World
	ns.Travel.PlayerWorld = function() return { c = 1, x = 0, y = 0 } end
	ns.Travel.World = function(z, x, y) return { c = (z == "Teldrassil" or z == "Darkshore") and 1 or 0, x = x, y = y } end
	local function ondePesca(pv, lista)
		skills[1] = { name = "Fishing", rank = pv, maxRank = 300 }
		ns.profFishFor[6291] = lista
		for _, it in ipairs(P:Build(185).itens) do
			if it.kind == "collect" and it.item == 6291 then return it.zone end
		end
	end
	local zc = ondePesca(300, { { z = "Elwynn Forest", p = 85, r = -70 }, { z = "Teldrassil", p = 40, r = -70 } })
	local zs = ondePesca(100, { { z = "Elwynn Forest", p = 85, r = -70 }, { z = "Teldrassil", p = 90, r = 55 } })
	-- a de mais chance (a lista em qualquer ordem); o lugar de nível 330 (não pesca no 300) só sem outro
	local zp = ondePesca(300, { { z = "Darkshore", p = 40, r = -70 }, { z = "Teldrassil", p = 85, r = -70 } })
	local z3 = ondePesca(300, { { z = "Teldrassil", p = 18, r = 330 }, { z = "Darkshore", p = 15, r = 205 } })
	local z4 = ondePesca(300, { { z = "Teldrassil", p = 18, r = 330 } })
	ns.Travel.PlayerWorld, ns.Travel.World = pwF, wF
	assert(zp == "Teldrassil", "pescar onde o peixe sai mais (" .. tostring(zp) .. ")")
	assert(z3 == "Darkshore" and z4 == "Teldrassil", "o 330 só sem outro lugar (" .. tostring(z3) .. ", " .. tostring(z4) .. ")")
	assert(zc == "Teldrassil", "pescar no continente do jogador (" .. tostring(zc) .. ")")
	assert(zs == "Elwynn Forest", "pescar onde o skill não deixa escapar, mesmo no outro continente (" .. tostring(zs) .. ")")
	ns.profFishFor[6291] = ff
	skills[1] = s1b
	_G.UnitLevel = lvlF
	assert(not ns:EvalCondition("knows(2661)"), "knows(): a receita que o jogador não sabe")
	-- a receita à venda se compra uma vez, mesmo usada em duas faixas (Primeiros Socorros: Mageweave)
	skills[3] = { name = "First Aid", rank = 210, maxRank = 225 }
	local manuais = {}
	local fa = P:Build(129)
	for _, it in ipairs(fa.itens) do
		if it.kind == "buy" and ns.profRecipeItems[it.item] then
			assert(not manuais[it.item], "a receita " .. it.name .. " comprada duas vezes")
			assert(it.spell, "a compra da receita conclui ao aprender")
			manuais[it.item] = true
		end
	end
	assert(next(manuais) and P.Body(129, fa.itens):find("|complete knows(", 1, true), "a compra da receita: knows()")
	-- o material de coleta aponta o melhor ponto do nó (Alquimia com Herborismo)
	skills[3] = { name = "Herbalism", rank = 150, maxRank = 150 }
	local herbas = 0
	for _, it in ipairs(P:Build(171).itens) do
		if it.kind == "collect" and (ns.profReagents[it.item][3]):match("^h:") then
			assert(it.zone and it.x, "o collect de " .. it.name .. " sem o ponto do nó")
			herbas = herbas + 1
		end
	end
	assert(herbas > 0, "Alquimia com Herborismo: colher as ervas")
	-- a receita de quem fica dentro de instância (Annora, em Uldaman): "dentro de"
	skills[3] = { name = "Enchanting", rank = 250, maxRank = 300 }
	local annora
	for _, it in ipairs(P:Build(333).itens) do
		if it.kind == "learnrc" and it.npc == 11073 then annora = it end
	end
	assert(annora and annora.note:find(ns.L.PROF_INSIDE:format("Uldaman"), 1, true), "Annora: aprender dentro de Uldaman")
	-- e o treino de Artesão com ela (ninguém de fora ensina): "dentro de Uldaman" no passo do treino
	skills[3] = { name = "Enchanting", rank = 225, maxRank = 225 }
	local lvlA = _G.UnitLevel
	_G.UnitLevel = function() return 60 end
	local trA
	for _, it in ipairs(P:Build(333).itens) do
		if it.kind == "train" and it.npc == 11073 then trA = it end
	end
	_G.UnitLevel = lvlA
	assert(trA and (trA.note or ""):find(ns.L.PROF_INSIDE:format("Uldaman"), 1, true), "Annora: o treino dentro de Uldaman")
	skills[3] = { name = "Enchanting", rank = 250, maxRank = 300 }
	-- os lotes e os avisos do passo de criar (o que o P:Build põe, não o texto à mão): cada lote cabe na bolsa, ou é
	-- um ponto só e avisa (PROF_CRAFT_FULL); o item que não empilha avisa para limpar; a conta de chance, para juntar
	local function receitaDe(linha, nome)
		for _, r in ipairs(ns.profRecipes[linha]) do if r.n == nome then return r end end
	end
	local function lotes(linha, sk)
		skills[3] = { name = P.BY_ID[linha].en, rank = sk, maxRank = sk < 75 and 75 or sk < 150 and 150 or sk < 225 and 225 or 300 }
		local cheio, limpa, curta = {}, 0, 0
		local itens = P:Build(linha).itens
		-- limpar: o que não empilha nada (a poção empilha 5) e os passos seguintes do plano não gastam todo (o cinto
		-- fino que nenhum passo vira escuro); de trás para a frente, o que se pede do item contra o que se faz
		local soltoEm, pedem = {}, {}
		for k = #itens, 1, -1 do
			local it = itens[k]
			if it.kind == "craft" then
				local rc = receitaDe(linha, it.name)
				if not it.tool and rc.item ~= 0 and (rc.ps or 20) == 1 then
					soltoEm[k] = (pedem[rc.item] or 0) < (rc.c or 1) * it.n
					pedem[rc.item] = math.max(0, (pedem[rc.item] or 0) - (rc.c or 1) * it.n)
				end
				for i = 1, #rc.r - 1, 2 do pedem[rc.r[i]] = (pedem[rc.r[i]] or 0) + rc.r[i + 1] * it.n end
			end
		end
		for k, it in ipairs(itens) do
			if it.kind == "craft" and not it.tool then           -- (criar a ferramenta: uma, até tê-la)
				local rc = receitaDe(linha, it.name)
				local nota = it.note or ""
				assert(P.Slots(rc, it.n) <= P.BAG_SLOTS or nota:find(ns.L.PROF_CRAFT_FULL, 1, true),
					it.name .. " até " .. it.to .. ": passa da bolsa sem aviso")
				if nota:find(ns.L.PROF_CRAFT_FULL, 1, true) then cheio[it.to] = true end
				local solto = soltoEm[k]
				if solto and not cheio[it.to] then
					assert(nota:find(ns.L.PROF_CRAFT_CLEAR, 1, true), it.name .. ": não empilha, sem o aviso de limpar")
					limpa = limpa + 1
				elseif not solto then
					assert(not nota:find(ns.L.PROF_CRAFT_CLEAR, 1, true), it.name .. ": o aviso de limpar no que empilha ou serve")
				end
			elseif (it.kind == "buy" or it.kind == "collect") and (it.note or ""):find(SHORT, 1, true) then
				curta = curta + 1
			end
		end
		return cheio, limpa, curta
	end
	local cheio, limpa, curta = lotes(197, 250)
	assert(cheio[295] and limpa > 0 and curta > 0, "Alfaiataria 250: Runecloth Cuffs no 295 avisa a bolsa cheia")
	-- no guia: sem o material (a bolsa do cliente falso está vazia), o passo de criar sai e o guia cai no de juntar mais
	local antes, antesStep = ns.currentGuide and ns.currentGuide.key, ns.char.currentStep
	assert(P:Start(164), "a rota de Ferraria")
	local g, idx = ns.currentGuide, nil
	for i, st in ipairs(g.steps) do
		local cria = false
		for _, goal in ipairs(st.goals) do if goal.verb == "craft" then cria = true end end
		local prox = g.steps[i + 1]
		-- o último lote da receita: o criar de novo espera o skill (ativo sem material), e "a seguir" o esconde
		local refazer
		for j = i + 1, #g.steps do
			for _, goal in ipairs(g.steps[j].goals) do if goal.verb == "craft" then refazer = g.steps[j] end end
			if refazer then break end
		end
		-- (um reagente só: o juntar mais é um passo, e "a seguir" chega ao criar de novo)
		if cria and prox and refazer == g.steps[i + 2] and not (refazer.only or ""):find("hasitem(", 1, true) then
			for _, goal in ipairs(prox.goals) do
				if goal.verb == "note" and (goal.text or ""):find(SHORT, 1, true) then idx = idx or i end
			end
		end
	end
	assert(idx, "Ferraria: o passo de juntar mais depois do de criar")
	assert(g.steps[idx].only and g.steps[idx].only:find("hasitem(", 1, true), "o criar pede o material (only hasitem)")
	-- "a seguir", como se o jogador seguisse o plano (a bolsa vazia do cliente falso não conta): no material, o criar
	-- do lote primeiro; no criar, nem o juntar mais nem o criar de novo do mesmo lote
	local function texto(st)
		for _, goal in ipairs(st.goals) do
			if goal.verb ~= "note" then return (ns.L["VERB_" .. goal.verb] or goal.verb) .. " " .. (goal.text or "") end
		end
	end
	local function fila()
		ns.Viewer:Refresh()
		local t = {}
		for i = 1, 2 do
			local p = ns.Viewer._preview[i]
			if p and p:IsShown() then t[#t + 1] = p.text:GetText() end
		end
		return t
	end
	local A, topo, B = texto(g.steps[idx]), texto(g.steps[idx + 1]), texto(g.steps[idx + 2])
	ns.char.hold, ns.char.currentStep = nil, idx - 1
	local f1 = fila()
	assert(f1[1] == A and f1[2] ~= topo and f1[2] ~= B, "a seguir no material: " .. table.concat(f1, " | "))
	ns.char.currentStep = idx
	local f2 = fila()
	assert(#f2 > 0 and f2[1] ~= topo and f2[1] ~= B and f2[2] ~= B, "a seguir no criar: " .. table.concat(f2, " | "))
	-- no meio da receita (o criar de novo com hasitem, um reagente), o criar do lote seguinte aparece (os três
	-- criar da mesma receita: não o fim de uma e o começo da outra)
	local meio
	local function receitaDoCriar(t) return t and t:match("× (.+)$") end
	for i = 1, #g.steps - 4 do
		local a, b2, a2 = texto(g.steps[i]), g.steps[i + 2], g.steps[i + 4]
		if meio == nil and a and a:find(ns.L.VERB_craft or "craft", 1, true) and (b2.only or ""):find("hasitem(", 1, true)
			and texto(b2):find(ns.L.VERB_craft or "craft", 1, true) and texto(a2):find(ns.L.VERB_craft or "craft", 1, true)
			and receitaDoCriar(a) and receitaDoCriar(a) == receitaDoCriar(texto(b2))
			and receitaDoCriar(a) == receitaDoCriar(texto(a2)) then
			meio = i
		end
	end
	if meio then
		ns.char.currentStep = meio
		local f3 = fila()
		assert(f3[1] == texto(g.steps[meio + 3]) and f3[2] == texto(g.steps[meio + 4]),
			"a seguir no meio da receita: " .. table.concat(f3, " | "))
	end
	assert(meio, "Ferraria: um lote no meio da receita")
	-- no juntar mais de uma receita de dois reagentes, o juntar mais do outro vem a seguir (a bolsa de verdade)
	skills[2] = { name = "Blacksmithing", rank = 120, maxRank = 150 }
	assert(P:Start(164), "a rota de Ferraria 120")
	local g2, dupla = ns.currentGuide, nil
	for i = 1, #g2.steps - 1 do
		local a, b3 = g2.steps[i].only or "", g2.steps[i + 1].only or ""
		if not dupla and a:find("not hasitem(", 1, true) and b3:find("not hasitem(", 1, true) then dupla = i end
	end
	assert(dupla, "Ferraria 120: dois juntar mais seguidos")
	ns.char.hold, ns.char.currentStep = nil, dupla
	local f4 = fila()
	assert(f4[1] == texto(g2.steps[dupla + 1]), "a seguir no juntar mais: o outro juntar mais (" .. table.concat(f4, " | ") .. ")")
	skills[2] = { name = "Blacksmithing", rank = 30, maxRank = 75 }
	assert(P:Start(164), "a rota de Ferraria de volta")
	g = ns.currentGuide
	ns.char.currentStep = idx
	ns:CheckProgress()
	assert(ns.char.currentStep == idx + 1, "sem material, o guia vai ao juntar mais (" .. ns.char.currentStep .. ")")
	ns:CloseGuide(P.Key(164))
	if antes then ns:LoadGuide(antes, true, true); ns.char.currentStep = antesStep end
	-- "a seguir" mostra a ferramenta (a bolsa de verdade, não a do plano): Pesca do zero, no aprender, a vara
	local s3 = skills[3]
	skills[3] = nil
	assert(P:Start(356), "a rota de Pesca")
	ns.char.hold, ns.char.currentStep = nil, 1
	local vara, fv = texto(ns.currentGuide.steps[2]), fila()
	assert(vara and vara:find("Fishing Pole", 1, true) and fv[1] == vara,
		"a seguir no aprender: a vara (" .. table.concat(fv, " | ") .. ")")
	ns:CloseGuide(P.Key(356))
	if antes then ns:LoadGuide(antes, true, true); ns.char.currentStep = antesStep end
	skills[3] = s3
	local _, limpa2 = lotes(197, 75)
	assert(limpa2 > 0, "Alfaiataria 75: a capa avisa para limpar a bolsa")
	lotes(164, 1); lotes(165, 1); lotes(202, 1); lotes(171, 1)
	-- logo depois do treino de rank, a receita que o treinador do treino ensina é com ele (o jogador está ali), não
	-- com outro mais perto de onde a rota foi montada (Alfaiataria 225: o Mageweave Bag com o Timothy Worthington)
	local s3t, comEle = skills[3], 0
	for _, linha in ipairs({ 164, 165, 171, 185, 129, 197, 202, 333 }) do
		for _, sk in ipairs({ 75, 150, 225 }) do
			skills[3] = { name = P.BY_ID[linha].en, rank = sk, maxRank = sk }
			local its = P:Build(linha).itens
			for k = 1, #its - 1 do
				local tr, lr = its[k], its[k + 1]
				if (tr.kind == "train" or tr.kind == "learn") and lr.kind == "learnrc" then
					local ensinaEle = false
					for _, r in ipairs(ns.profRecipes[linha]) do
						if r.id == lr.spell then
							for _, e in ipairs(r.t or {}) do if e == tr.npc then ensinaEle = true end end
						end
					end
					if ensinaEle then
						assert(lr.npc == tr.npc, linha .. " " .. sk .. ": " .. tostring(lr.spell) .. " com " .. lr.n
							.. ", não com " .. tr.n .. " do treino")
						comEle = comEle + 1
					end
				end
			end
		end
	end
	skills[3] = s3t
	assert(comEle > 0, "a receita logo depois do treino com o treinador dele")
	-- cada treino com quem ensina o rank (o Drakk Stonehand só o de Artesão de Couraria; o Simon Tanner só o de
	-- Artífice): as 12, as duas facções, do aprender ao 225, de quatro lugares (um mapa falso: o ponto na zona é o
	-- lugar, para o mais perto mudar com o jogador); o nível do livro, não o do rank
	local salvaSk, fgT, lvlT, treinos, naVisita = {}, G.UnitFactionGroup, _G.UnitLevel, 0, 0
	local pwT, wT = ns.Travel.PlayerWorld, ns.Travel.World
	ns.Travel.World = function(_, x, y) return { c = 1, x = x, y = y } end
	_G.UnitLevel = function() return 60 end
	for i, v in ipairs(skills) do salvaSk[i] = v end
	for _, onde in ipairs({ { 0, 0 }, { 100, 100 }, { 100, 0 }, { 59, 39 } }) do   -- (o último: junto do Twizwick)
		ns.Travel.PlayerWorld = function() return { c = 1, x = onde[1], y = onde[2] } end
		for _, fa in ipairs({ "Alliance", "Horde" }) do
			G.UnitFactionGroup = function() return fa, fa end
			local fl = fa == "Horde" and "H" or "A"
			for _, l in ipairs(P.LINES) do
				for _, sk in ipairs({ 0, 75, 150, 225 }) do
					for i = #skills, 1, -1 do skills[i] = nil end
					if sk > 0 then skills[1] = { name = l.en, rank = sk, maxRank = sk } end
					-- (e a receita: com quem a ensina de fora da instância, se há — a Annora, dentro de Uldaman, por
					-- último —; a que o treinador do treino ensina e o skill do começo da faixa deixa, na visita do treino)
					local function teachers(pede)        -- (`dentro`: de instância ou da terra inicial da outra facção)
						local fora, dentro = false, {}
						for _, e in ipairs(ns.profTeachers[l.id] or {}) do
							if e.f:find(fl, 1, true) and pede(e) then
								if e.inst or P.ENEMY[fl][e.zone] then dentro[e.id] = true else fora = true end
							end
						end
						return fora, dentro
					end
					local function daRank(cap) return function(e)
						for _, c in ipairs(e.rk or {}) do if c == cap then return true end end
					end end
					local rcPor = {}
					for _, r in ipairs(ns.profRecipes[l.id] or {}) do rcPor[r.id] = r end
					local function ensinaRc(r) return function(e)
						for _, x in ipairs(r.t or {}) do if x == e.id then return true end end
					end end
					local visita, colado                    -- o treino de agora: o treinador e o skill da faixa
					for _, it in ipairs(P:Build(l.id).itens) do
						colado = colado and (it.kind == "learnrc")    -- (ainda no treinador do treino)
						if it.kind == "train" or it.kind == "learn" then
							local key
							for _, r in ipairs(P.RANKS) do if r.cap == it.cap then key = r.key end end
							local esp = ns.profSpecial[l.id] and ns.profSpecial[l.id][key]
							local especial = esp and esp[fl] and esp[fl].id == it.npc
							local ok = especial
							for _, e in ipairs(ns.profTeachers[l.id] or {}) do
								if e.id == it.npc then
									for _, c in ipairs(e.rk or {}) do if c == it.cap then ok = true end end
								end
							end
							assert(ok, fa .. " " .. l.en .. " " .. sk .. ": " .. it.n .. " não ensina o " .. it.cap)
							local fora, dentro = teachers(daRank(it.cap))
							assert(not (dentro[it.npc] and fora), l.en .. " " .. it.cap .. ": " .. it.n .. ", dentro de instância ou na terra da outra facção")
							visita = not especial and { npc = it.npc, n = it.n, de = math.max(sk, it.cap - 75, 1) } or nil
							colado = true
							treinos = treinos + 1
						elseif it.kind == "learnrc" and rcPor[it.spell] then
							local r = rcPor[it.spell]
							local fora, dentro = teachers(ensinaRc(r))
							assert(not (dentro[it.npc] and fora) or (colado and visita and visita.npc == it.npc),
								l.en .. ": " .. r.n .. " com " .. it.n .. ", dentro de instância ou na terra da outra facção (fora da visita do treino)")
							if visita and r.min <= visita.de and ensinaRc(r)({ id = visita.npc }) then
								assert(it.npc == visita.npc, fa .. " " .. l.en .. " " .. sk .. ": " .. r.n .. " com " .. it.n
									.. ", não na visita do treino a " .. visita.n)
								naVisita = naVisita + 1
							end
						end
					end
				end
			end
		end
	end
	ns.Travel.PlayerWorld, ns.Travel.World = pwT, wT
	assert(treinos > 100 and naVisita > 100, "os treinos conferidos (" .. treinos .. ", " .. naVisita .. ")")
	_G.UnitLevel = function() return 14 end
	for i = #skills, 1, -1 do skills[i] = nil end
	local function notaDoLivro(id)
		skills[1] = { name = P.BY_ID[id].en, rank = 140, maxRank = 150 }
		for _, it in ipairs(P:Build(id).itens) do if it.kind == "train" and it.cap == 225 then return it.note or "" end end
	end
	local nivel20 = ns.L.PROF_TRAIN_LVL:format(20)
	assert(not notaDoLivro(129):find(nivel20, 1, true), "o livro de Primeiros Socorros não pede nível")
	assert(not notaDoLivro(185):find(nivel20, 1, true), "o Expert Cookbook não pede nível")
	assert(notaDoLivro(356):find(nivel20, 1, true), "o livro de Pesca pede o 20")
	for i = #skills, 1, -1 do skills[i] = nil end
	for i, v in ipairs(salvaSk) do skills[i] = v end
	G.UnitFactionGroup, _G.UnitLevel = fgT, lvlT
	-- o cinto fino (reagente do escuro) que o plano não gasta: limpar a bolsa (Couraria do 1 com Esfolamento 300)
	local s1c = skills[1]
	skills[1] = { name = "Skinning", rank = 300, maxRank = 300 }
	lotes(165, 1)
	local cintos = 0
	for _, it in ipairs(P:Build(165).itens) do
		if it.kind == "craft" and it.name == "Fine Leather Belt" then
			assert((it.note or ""):find(ns.L.PROF_CRAFT_CLEAR, 1, true), "Fine Leather Belt sem o aviso de limpar")
			cintos = cintos + 1
		end
	end
	assert(cintos > 0, "Couraria do 1: o Fine Leather Belt no plano")
	skills[1] = s1c
	-- a página: as vezes do passo com uma margem só (a sobra de cada lote serve ao seguinte)
	skills[3] = { name = "Tailoring", rank = 250, maxRank = 300 }
	local tl = P:Build(197)
	local somaGuia, cuffs = 0, nil
	for _, it in ipairs(tl.itens) do if it.kind == "craft" and it.name == "Runecloth Cuffs" then somaGuia = somaGuia + it.n end end
	for _, li in ipairs(tl.linhas) do
		local n = li.title:match("· (%d+)× Runecloth Cuffs$")
		if n then cuffs = tonumber(n) end
	end
	assert(cuffs and cuffs < somaGuia, "a página não soma a margem de cada lote (" .. tostring(cuffs) .. " / " .. somaGuia .. ")")
	skills[3] = nil
	-- a fonte do reagente pede o skill da parceira: Mineração 1 não funde Mithril
	skills[4] = { name = "Mining", rank = 1, maxRank = 75 }
	assert(P.Source(3860, { [186] = { s = 1, m = 75 } }) ~= "gather" and
		P.Source(3860, { [186] = { s = 200, m = 225 } }) == "gather", "fundir Mithril pede Mineração 175")
	local _, cm = P.Source(3858, { [186] = { s = 200, m = 225 } })
	assert(cm == 250 * 4 * P.GATHER_FACTOR, "o custo de colher segue o valor do item (" .. cm .. ")")
	local _, cb = P.Source(3860, { [186] = { s = 200, m = 225 } })
	assert(cb == cm, "a barra fundida custa o minério que entra (" .. cb .. ")")
	-- sem fonte conhecida: o dobro do valor, sem piso (o pano barato não custa o mesmo que o rolo)
	local _, linho = P.Source(2589, {})
	local _, rolo = P.Source(2996, {})
	assert(linho == 13 * 4 * 2 and rolo == 40 * 4 * 2, "o custo do desconhecido segue o valor (" .. linho .. ", " .. rolo .. ")")
	-- com a AH, o custo de colher não salta nos 10 prata (só o lugar muda)
	local A0 = _G.Auctionator
	local precos = { [3858] = 1000 }
	_G.Auctionator = { API = { v1 = { GetAuctionPriceByItemID = function(_, i) return precos[i] end } } }
	local k1, c1 = P.Source(3858, { [186] = { s = 200, m = 225 } })
	precos[3858] = 1001
	local k2, c2 = P.Source(3858, { [186] = { s = 200, m = 225 } })
	_G.Auctionator = A0
	assert(k1 == "ah" and k2 == "gather" and c1 == 500 and math.abs(c2 - 500.5) < 1e-9, "sem salto nos 10 prata")
	assert(P.Source(11371, { [186] = { s = 300, m = 300 } }) ~= "gather", "Dark Iron: fundir pede o feitiço (quest)")
	skills[4] = nil
	-- a linha pelo id direto (com o cabeçalho fechado, a lista não a mostra)
	ns.SkillLineByID = function(i) if i == 393 then return { skillID = 393, rank = 42, maxRank = 75 } end end
	assert(P.Skill(393) == 42, "a linha pelo GetSkillLineInfoByID")
	ns.SkillLineByID = nil
	-- o id da linha vale em qualquer idioma (o nome do cliente não bate)
	skills[1] = { name = "Minería", skillID = 186, rank = 60, maxRank = 75 }
	assert(P.Skill(186) == 60, "a linha pelo skillID")
	skills[4] = { name = "Mining", skillID = 999, rank = 5, maxRank = 75 }
	assert(P.Skill(186) == 60, "outra linha com o nome igual não conta")
	skills[1], skills[4] = { name = "Mining", rank = 60, maxRank = 75 }, nil
	-- a página
	P:Select(186)
	ns.Hub:Show("professions")
	local page = P._page
	assert(page and page.title:GetText() == ns.L.PROF_MINING and page.prows[1]:IsShown(), "a página de Mineração")
	P:Select(171); ns.Hub:Show("professions")
	assert(page.title:GetText() == ns.L.PROF_ALCHEMY, "a página de Alquimia (não aprendida)")
	assert(page.cLabel:IsShown() and page.crows[1]:IsShown(), "Alquimia: combina com a Herborismo")
	-- Primeiros Socorros não combina com nenhuma: sem o título "combina com"
	P:Select(129); ns.Hub:Show("professions")
	assert(not page.cLabel:IsShown() and not (page.crows[1] and page.crows[1]:IsShown()), "Primeiros Socorros: sem combinações")
	P:Select(171); ns.Hub:Show("professions")
	assert(page.cLabel:IsShown(), "o título das combinações volta")
	-- a rota viva e a volta
	local back, backStep = ns.currentGuide and ns.currentGuide.key, ns.char.currentStep
	assert(P:Start(186), "a rota de Mineração não abriu")
	assert(ns.currentGuide.key == P.Key(186) and #ns.currentGuide.steps > 3, "a aba da Mineração")
	assert(P.TitleOf(P.Key(186)) == ns.L.PROF_MINING, "o nome da aba")
	local espera
	for _, st in ipairs(ns.currentGuide.steps) do
		for _, goal in ipairs(st.goals) do
			if goal.goto_ and goal.complete == "skill(186)>=150" then espera = true end
		end
	end
	assert(espera, "o circuito espera o skill antes de seguir")
	-- outra rota de profissão aberta da de Mineração volta ao guia de antes, não à Mineração
	assert(P:Start(171), "a rota de Alquimia não abriu")
	assert(ns.currentGuide.meta.next == back, "a cadeia pula a outra rota de profissão")
	assert(P:Start(186), "a rota de Mineração de novo")
	ns.char.currentStep = #ns.currentGuide.steps
	ns:AdvanceStep(1)
	assert(ns.currentGuide.key == back and ns.char.currentStep == backStep, "no fim, o guia de antes volta")
	ns.NumSkillLines, ns.SkillLine = n0, s0
	ns.Hub:Hide()
end)
step("GuideMenu = Hub", function() assert(ns.GuideMenu == ns.Hub, "ns.GuideMenu aponta a Central") end)
step("Dungeons:GoToDoor", function() ns.Dungeons:GoToDoor(ns.dungeonData[3]) end)
-- masmorra nova do Forever, sem chefes no banco (#146): o detalhe abre sem erro
step("Dungeons:sem chefes", function()
	local nova
	for _, d in ipairs(ns.dungeonData) do if d.nobosses then nova = d end end
	assert(nova, "nenhuma masmorra sem chefes no DungeonData")
	ns.Dungeons:Select(nova); ns.Hub:Show("dungeons"); ns.Hub:Show("dungeons")
	local page = ns.Dungeons._page
	assert(page and page.sub:GetText():find(ns.LocalizedZone(nova.zone), 1, true)
		and not page.sub:GetText():find("%d+ " .. "chefes") and not page.sub:GetText():find("%d+ bosses"),
		"o subtítulo da sem chefes conta chefes: " .. tostring(page and page.sub:GetText()))
	assert(page.brows[1]:IsShown() and page.brows[1].name:GetText() == ns.L.V3_NO_BOSS_DATA_T
		and page.brows[1].items:GetText():find(ns.L.V3_NO_BOSS_DATA, 1, true), "o aviso de sem chefes")
	ns.Dungeons:Select(nil)
end)
step("Collections:GuideTo", function() ns.Collections:GuideTo(ns.Collections:Mounts()[2]) end)
-- issue #109: origens pelo texto (o tipo do jogo não vem), "Todas" uma vez cada, e a aba de brinquedos
step("Collections:sources+toys", function()
	ns.Hub:Show("collections")
	local pg = ns.Collections.Page.page
	local function rows()
		local out = {}
		for _, r in ipairs(pg.srcRows) do
			if r._shown then out[#out + 1] = r.fs._text .. "=" .. (r.count.text._text or "") end
		end
		return table.concat(out, " ")
	end
	pg.tabs.buttons[1]:GetScript("OnClick")()
	assert(rows() == ns.L.V3_ALL .. "=1 Vendedor=1", "origens das montarias: " .. rows())
	pg.tabs.buttons[3]:GetScript("OnClick")()
	assert(rows() == ns.L.V3_ALL .. "=1", "brinquedos: " .. rows())
	local toys = ns.Collections:Toys()
	assert(#toys == 2 and toys[1].collected and not toys[2].collected, "brinquedos lidos")
	assert(toyState.coll == false and toyState.unc == true and toyState.filter == "x", "filtros da caixa não voltaram")
	pg.tabs.buttons[1]:GetScript("OnClick")()
end)
step("Tidy", function() ns.QuestLogTidy:Toggle() end)
-- os passos à frente perto de você: o harness não tem mundo, então a distância é fixa e as linhas têm de aparecer
step("Nearby", function()
	local WP, dist = ns.Waypoint, ns.Waypoint.DistanceTo
	WP.DistanceTo = function() return 50 end
	ns.Nearby.Scan(); ns.Viewer:Refresh()
	WP.DistanceTo = dist
	assert(#ns.Nearby:List() > 0, "enquanto está aqui: nada à frente")
	assert(ns.Viewer:GetFrame().nearRows[1]:IsShown(), "enquanto está aqui: a linha não apareceu")
	-- fora do diário o jogo pode não saber o nome da quest: o rótulo usa o do guia
	local title = C_QuestLog.GetTitleForQuestID
	C_QuestLog.GetTitleForQuestID = function() return nil end
	for _, c in ipairs(ns.Nearby:List()) do
		local s = ns.Nearby.Label(c)
		assert(not s:find("Quest #") and not s:find("%d%d+$"), "rótulo sem o nome: " .. s)
	end
	C_QuestLog.GetTitleForQuestID = title
end)
-- fechar o guia some com a seta, mesmo com um destino avulso (issue #93)
step("Arrow", function()
	ns.Waypoint:SetCustom("Westfall", 50, 50, "x")
	assert(_G.LodestarArrow and _G.LodestarArrow:IsShown(), "seta não apareceu para o destino avulso")
	ns.Viewer:Hide()
	assert(not (_G.LodestarArrow and _G.LodestarArrow:IsShown()), "seta com o guia fechado")
	ns.Viewer:Show()
end)
step("TargetButton", function()
	ns.TargetButton.Apply()
	ns.Viewer:Hide(); ns.TargetButton.Apply()
	assert(not (_G.LodestarTarget and _G.LodestarTarget:IsShown()), "botão de alvo com o guia fechado")
	ns.Viewer:Show()
end)
-- a marca vai na macro do clique (#119: o SetRaidTarget é protegido): limpa o alvo, mira e marca com o ~ (só sem
-- marca); a macro roda ao soltar, e o PostClick da borda de apertar não mexe nela; em combate só mira; desligada, só mira
step("TargetButton mark", function()
	local sGet, sSet = ns.GetStep, _G.SetRaidTarget
	local chamou = false
	_G.SetRaidTarget = function() chamou = true end
	local passo = { goals = { { verb = "kill", id = 7777, text = "Javali Teste" } } }
	ns.GetStep = function() return passo end
	local ok, err = pcall(function()
		ns.TargetButton.Apply()
		local b = _G.LodestarTarget
		local marca = "/cleartarget\n/targetexact Javali Teste\n/tm [@target,exists,nodead] ~8"
		assert(b:GetAttribute("macrotext") == marca, "macro sem a marca: " .. tostring(b:GetAttribute("macrotext")))
		assert(b:GetAttribute("useOnKeyDown") == false, "a macro não roda na borda de soltar")
		b:GetScript("PostClick")(b, "LeftButton", true)      -- apertar: antes da macro, não mexe
		assert(b:GetAttribute("macrotext") == marca, "o PostClick de apertar tirou a marca antes da macro")
		b:GetScript("PostClick")(b, "LeftButton", false)
		assert(b:GetAttribute("macrotext") == marca, "um alvo só: a macro muda depois do clique")
		assert(not chamou, "chamou o SetRaidTarget (protegido) fora da macro")
		ns.fire("PLAYER_REGEN_DISABLED")
		assert(b:GetAttribute("macrotext") == "/targetexact Javali Teste", "em combate a macro ainda limpa/marca")
		ns.TargetButton.Apply()
		ns.db.markTarget = false
		ns.TargetButton.Apply()
		assert(b:GetAttribute("macrotext") == "/targetexact Javali Teste", "marca desligada e a macro marca")
		ns.db.markTarget = nil
	end)
	ns.GetStep, _G.SetRaidTarget = sGet, sSet
	ns.TargetButton.Apply()
	assert(ok, err)
end)
-- em grupo: a contagem de quem também usa o Lodestar sob a quest do passo
step("PartySync", function()
	local q
	for _, g in ipairs(ns:GetStep().goals) do q = q or ns.QuestState.QuestOf(g) end
	for _, st in ipairs(q and {} or ns.currentGuide.steps) do   -- o passo de agora pode ser só o voo
		for _, g in ipairs(st.goals or {}) do q = q or ns.QuestState.QuestOf(g) end
	end
	assert(q, "guia sem quest")
	local inGroup, inParty = _G.IsInGroup, _G.UnitInParty
	_G.IsInGroup, _G.UnitInParty = function() return true end, function() return true end
	ns.fire("CHAT_MSG_ADDON", "LSParty", "LS3|S|" .. q .. ":x,153:3/15", "PARTY", "Ana Silva-Reino")
	local who = ns.PartySync:For(q)
	assert(#who == 1 and who[1].name == "Ana" and who[1].state == "x", "grupo: a mensagem não chegou")
	ns.PartySync.Broadcast(true); ns.Viewer:Refresh(); ns.PartySync:CanShare(q)
	_G.IsInGroup, _G.UnitInParty = inGroup, inParty
end)
step("Rares", function() ns.Rares:GoTo(ns.rareData["Elwynn Forest"][1], "Elwynn Forest") end)
-- os colecionáveis (issue #94): os guias gerados carregam, a página passa pelas abas, marcar fecha o passo, pinos
step("Secrets", function()
	local CO, back = ns.Collect, ns.currentGuide.key
	assert(ns.guides[CO.GUIDE_BOOKS] and ns.guides[CO.GUIDE_PETS], "guias dos livros e dos pets")
	local n = 0
	for key, g in pairs(ns.guides) do
		if key:find("^Collectibles/") then n = n + 1; assert(#ns.ensureParsed(g) > 0, "guia vazio: " .. key) end
	end
	assert(n >= 3, "poucos guias de colecionável")
	ns.Hub:Show("secrets")
	assert(ns.Hub:Current() == "secrets", "página Segredos")
	for _, v in ipairs({ "books", "quests" }) do
		for _, b in ipairs(ns.Collect.PageTabs().buttons) do if b.value == v then b:GetScript("OnClick")(b) end end
	end
	CO:OpenGuide(CO.GUIDE_BOOKS)
	assert(ns.currentGuide.key == CO.GUIDE_BOOKS, "o guia dos livros não abriu")
	local step = ns:GetStep()
	local goal = step.goals[1]
	local kind, id = goal.complete:match("collected%((%a+):([%w_]+)%)")
	assert(kind == "books" and not ns:IsStepComplete(step), "passo do livro já feito")
	CO:Mark(kind, id, true)
	assert(ns:IsStepComplete(step) and CO:IsDoneKey(kind, id), "marcar não fecha o passo")
	CO:Mark(kind, id, false)
	assert(#CO:MapPoints() > 0, "nada no mapa")
	CO.WorldUpdate(); CO.MiniUpdate()
	ns.char.manualPick = nil
	ns:LoadGuide(back, true)
end)
-- aceite e entrega automáticos valem para as quests do guia mais adiante, não só do passo (issue #100)
step("AutoAcceptAhead", function()
	local step = ns:GetStep()
	local here = {}
	for _, g in ipairs(step.goals) do if g.id then here[g.id] = true end end
	local qid
	for id in pairs(ns.GuideQuestGoals("accept")) do if not here[id] then qid = id; break end end
	assert(qid, "nenhuma quest mais adiante no guia")
	local saved = { _G.GetQuestID, _G.AcceptQuest, _G.IsShiftKeyDown }
	local accepted
	_G.GetQuestID, _G.AcceptQuest, _G.IsShiftKeyDown = function() return qid end, function() accepted = qid end,
		function() return false end
	ns.db.autoAccept = true
	ns.fire("QUEST_DETAIL")
	assert(accepted == qid, "não aceitou a quest que o guia pega mais adiante")
	accepted = nil
	_G.GetQuestID = function() return 999999 end
	ns.fire("QUEST_DETAIL")
	assert(accepted == nil, "aceitou quest fora do guia")
	_G.GetQuestID, _G.AcceptQuest, _G.IsShiftKeyDown = saved[1], saved[2], saved[3]
end)
-- NPC do passo que não dá a quest (#142): sem quest nenhuma e sem opção de conversa, o passo pula e a quest vai para
-- o relatório; com opção de conversa, não decide; na saudação de várias quests, sem a do passo, pula
step("SkipUnavailable", function()
	local back = ns.currentGuide and ns.currentGuide.key
	ns:RegisterGuide("Leveling/Horde/Teste Indisponivel (50-60)", { faction = "Horde" }, table.concat({
		"step", "  talk Knight of Mourning##276110", "  accept The Knight of Mourning##990030",
		"step", "  talk Outro##276111", "  accept Outra##990031",
		"step", "  talk Terceiro##276112", "  accept Terceira##990032",
		"step", "  ding 60",
	}, "\n"))
	ns:LoadGuide("Leveling/Horde/Teste Indisponivel (50-60)", true)
	ns.char.currentStep, ns.char.hold = 1, nil
	local GI = _G.C_GossipInfo
	local saved = { _G.UnitGUID, GI.GetAvailableQuests, GI.GetActiveQuests, GI.GetOptions, _G.IsShiftKeyDown,
		_G.GetNumAvailableQuests, _G.GetAvailableQuestInfo, _G.GetNumActiveQuests, ns.db.autoSkip }
	local npc = 276110
	_G.UnitGUID = function(u) return (u == "npc" or u == "target") and ("Creature-0-1-0-1-" .. npc .. "-0000") or nil end
	_G.IsShiftKeyDown = function() return false end
	GI.GetAvailableQuests = function() return {} end
	GI.GetActiveQuests = function() return {} end
	local opcoes = { { gossipOptionID = 1, name = "Conte mais" } }
	GI.GetOptions = function() return opcoes end
	ns.db.autoSkip, ns.db.unavailable, ns.char.dropped = true, nil, nil
	ns.fire("GOSSIP_SHOW")
	assert(ns.char.currentStep == 1, "pulou com opção de conversa (a quest pode abrir nela)")
	opcoes = {}
	ns.fire("GOSSIP_SHOW")
	assert(ns.char.currentStep == 2 and ns.char.dropped[990030], "NPC sem quest nenhuma: o passo não pulou")
	local u = ns.db.unavailable and ns.db.unavailable[990030]
	assert(u and u.npc == 276110 and u.level, "a quest pulada não ficou registrada")
	local rel = ns.Report.ReportText(ns.Report.Context(), "x")
	assert(rel:find("Quests the NPC did not offer", 1, true) and rel:find("990030 npc 276110", 1, true),
		"o relatório não lista a quest pulada")
	-- outro NPC (não o do passo): não decide
	npc = 999
	ns.fire("GOSSIP_SHOW")
	assert(ns.char.currentStep == 2, "pulou falando com outro NPC")
	-- a saudação lista outra quest, não a do passo: pula; lista a do passo: não
	npc = 276111
	_G.GetNumAvailableQuests = function() return 1 end
	local oferta = 990031
	_G.GetAvailableQuestInfo = function() return false, 0, false, false, oferta end
	_G.GetNumActiveQuests = function() return 0 end
	ns.fire("QUEST_GREETING")
	assert(ns.char.currentStep == 2, "pulou com a quest do passo na saudação")
	oferta = nil
	ns.fire("QUEST_GREETING")
	assert(ns.char.currentStep == 2, "saudação com quest sem id: decidiu")
	oferta = 4
	ns.fire("QUEST_GREETING")
	assert(ns.char.currentStep == 3 and ns.char.dropped[990031], "saudação sem a quest do passo: não pulou")
	-- desligado: não pula
	npc, ns.db.autoSkip = 276112, false
	ns.fire("GOSSIP_SHOW")
	assert(ns.char.currentStep == 3, "pulou com o pular automático desligado")
	-- quest de nível acima do jogador: o NPC a esconde por isso; o passo fica (e o chat diz o nível)
	ns.db.autoSkip = true
	local req0 = ns.questReq[990032]
	ns.questReq[990032] = { r = (UnitLevel("player") or 1) + 3 }
	ns.fire("GOSSIP_SHOW")
	assert(ns.char.currentStep == 3 and not (ns.char.dropped and ns.char.dropped[990032]),
		"pulou a quest de nível acima do jogador")
	ns.questReq[990032] = req0
	ns.fire("GOSSIP_SHOW")
	assert(ns.char.currentStep == 4, "no nível: o NPC sem quest pula")
	-- aceitar à mão devolve a quest e tira a anotação; de outra classe, a anotação fica (confirma a restrição)
	ns.db.unavailable[990031].class = "PALADIN"
	ns.fire("QUEST_ACCEPTED", 990031)
	assert(ns.db.unavailable[990031], "o alt de outra classe apagou a anotação")
	ns.fire("QUEST_ACCEPTED", 990030)
	assert(not ns.char.dropped[990030] and not ns.db.unavailable[990030], "aceitar à mão não tirou a anotação")
	_G.UnitGUID, GI.GetAvailableQuests, GI.GetActiveQuests, GI.GetOptions, _G.IsShiftKeyDown = saved[1], saved[2],
		saved[3], saved[4], saved[5]
	_G.GetNumAvailableQuests, _G.GetAvailableQuestInfo, _G.GetNumActiveQuests, ns.db.autoSkip = saved[6], saved[7],
		saved[8], saved[9]
	ns.char.dropped, ns.db.unavailable = nil, nil
	if back then ns:LoadGuide(back, true) end
	local tk = "Leveling/Horde/Teste Indisponivel (50-60)"
	ns.guides[tk] = nil
	if ns.char.steps then ns.char.steps[tk] = nil end
	for i = #(ns.char.openGuides or {}), 1, -1 do
		if ns.char.openGuides[i] == tk then table.remove(ns.char.openGuides, i) end
	end
	-- o núcleo: com a lista, sem quest, com opção; o nível que falta
	local SB, nada = ns.StepBlocked, function() return false end
	assert(SB({ 1 }, { [2] = true }, true, false, nada) and not SB({ 1 }, { [1] = true }, true, false, nada)
		and SB({ 1 }, {}, false, false, nada) and not SB({ 1 }, {}, false, true, nada)
		and not SB({}, {}, false, false, nada) and not SB({ 1 }, {}, false, false, function() return true end),
		"StepBlocked: casos básicos")
	local b, falta = SB({ 1, 2 }, {}, false, false, nada, 50, function(id) return id == 2 and 53 or nil end)
	assert(b == false and falta == 53, "StepBlocked: o nível que falta")
	-- o relatório: as mais recentes primeiro, e quantas ficaram de fora
	local lista = {}
	for i = 1, 32 do lista[90000 + i] = { npc = 1, class = "SHAMAN", race = "Tauren", level = 52, t = i } end
	local txt = ns.Report.Unavailable(lista)
	assert(#txt == 31 and txt[1]:find("^90032 ") and txt[31] == "(+2 more)", "relatório: ordem ou corte")
end)
-- rota do diário (#144): fora da rota, a que vale vira a aba "Quests do diário" (objetivo e entrega), a cinza vai para
-- Abandonar, a janela mostra as três seções, o aviso sai uma vez, e no fim da aba o guia de antes volta no passo dele
step("LogRoute", function()
	local LR, QLT, QS, T = ns.LogRoute, ns.QuestLogTidy, ns.QuestState, ns.Travel
	local back, backStep = ns.currentGuide and ns.currentGuide.key, ns.char.currentStep
	assert(back, "sem guia aberto para voltar")
	local saved = { QLT.Lists, QS.Objectives, QS.IsGreyQuest, QS.IsFailed, T.PlayerWorld, ns.Toast.Show, ns.db.logAdvice,
		T.World }
	T.World = function(_, x, y) return { c = 0, x = (x or 0) * 10, y = (y or 0) * 10 } end
	QLT.Lists = function()
		return { { id = 9, title = "The Killing Fields", level = 14 }, { id = 99, title = "Velha", level = 2 } }, {}
	end
	QS.Objectives = function(q)
		if q == 9 then
			return { { type = "monster", text = "Harvest Watcher slain: 3/20", numRequired = 20, numFulfilled = 3,
				finished = false } }
		end
		return {}
	end
	QS.IsGreyQuest = function(q) return q == 99 end
	QS.IsFailed = function() return false end
	local here = T.World("Westfall", 56, 40)
	T.PlayerWorld = function() return { c = here.c, x = here.x, y = here.y } end
	local plan = LR:Analyze()
	assert(plan and #plan.keep == 1 and plan.keep[1].id == 9, "a quest perto não ficou em vale fazer")
	assert(#plan.drop == 1 and plan.drop[1].why == "grey", "a cinza não foi para abandonar")
	assert(plan.order[1].o and plan.order[#plan.order].ender, "a rota não é objetivo e depois entrega")
	-- a janela: três seções, a cinza com o motivo
	QLT:Show()
	local f = _G.LodestarQuestLogTidy
	assert(f and f:IsShown() and f.go:IsShown(), "a janela não abriu com Fazer a rota")
	local worth, drop, nodata = QLT.Sections(plan, ns.L)
	assert(#worth == 1 and worth[1].note:find("XP", 1, true) and #drop == 1 and drop[1].note == ns.L.LOGR_WHY_GREY
		and #nodata == 0, "as seções da janela (a cinza com o motivo)")
	-- o aviso: uma vez por lista
	local toasts = 0
	ns.Toast.Show = function() toasts = toasts + 1 end
	ns.db.logAdvice, ns.char.logAdviceSig = true, nil
	LR.Advise(); LR.Advise()
	assert(toasts == 1, "o aviso não saiu uma vez só (" .. toasts .. ")")
	ns.db.logAdvice, ns.char.logAdviceSig = false, nil
	LR.Advise()
	assert(toasts == 1, "o aviso saiu desligado")
	-- sem posição (masmorra): a lista é outra (sem o "não compensa"), o aviso não sai
	local pw = T.PlayerWorld
	T.PlayerWorld = function() return nil end
	ns.db.logAdvice, ns.char.logAdviceSig = true, nil
	LR.Advise()
	assert(toasts == 1, "o aviso saiu sem a posição do jogador")
	T.PlayerWorld = pw
	-- fazer a rota: a aba nova, com os passos; no fim, o guia de antes no passo dele
	f.go:Click()
	assert(ns.currentGuide and ns.currentGuide.key == LR.KEY and not f:IsShown(), "a aba da rota não abriu")
	local st = ns.currentGuide.steps
	assert(#st == 2 and st[1].goals[1].verb == "kill" and st[1].goals[1].q.id == 9 and st[1].goals[1].q.obj == 1
		and st[2].goals[1].verb == "turnin", "os passos da rota")
	assert(ns.char.logRoute and ns.char.logRoute.next == back, "a rota não guardou o guia de antes")
	-- com a aba da rota aberta, a rota do Arrumar o diário é o guia de antes, do passo dele (a aba não conta: as quests
	-- dela seguem candidatas, e refazer a rota não as perde)
	local rl = QLT.RouteLists()
	assert(rl[1] and rl[1].steps == ns.guides[back].steps and rl[1].from == backStep, "a rota contou a aba do diário")
	for _, l in ipairs(rl) do assert(l.steps ~= ns.currentGuide.steps, "a aba do diário entrou na rota") end
	ns.char.currentStep = #st
	ns:AdvanceStep(1)
	assert(ns.currentGuide.key == back and ns.char.currentStep == backStep, "no fim, não voltou ao guia de antes")
	assert(not ns:IsGuideOpen(LR.KEY), "a aba da rota ficou aberta")
	QLT.Lists, QS.Objectives, QS.IsGreyQuest, QS.IsFailed, T.PlayerWorld, ns.Toast.Show, ns.db.logAdvice, T.World =
		saved[1], saved[2], saved[3], saved[4], saved[5], saved[6], saved[7], saved[8]
	f:Hide()
end)
-- diário de mascotes vazio (a interface de Coleções do jogo ainda não carregou): pede a carga e mostra os
-- companheiros que o personagem tem, em vez de "0 de 0" (issue #100)
step("PetsEmptyJournal", function()
	local PJ = _G.C_PetJournal
	local savedPJ, savedN, savedI, savedAddOns = PJ, _G.GetNumCompanions, _G.GetCompanionInfo, _G.C_AddOns
	local loaded
	_G.C_PetJournal = { GetNumPets = function() return 0, 0 end, GetPetInfoByIndex = function() end }
	_G.C_AddOns = { LoadAddOn = function(n) loaded = n end }
	_G.GetNumCompanions = function(kind) return kind == "CRITTER" and 2 or 0 end
	_G.GetCompanionInfo = function(_, i) return 100 + i, i == 1 and "Cat" or "Owl", 200 + i, 1 end
	local pets = ns.Collections:Pets()
	assert(#pets == 2 and pets[1].name == "Cat" and pets[1].collected, "diário vazio: sem os companheiros")
	assert(loaded == "Blizzard_Collections", "diário vazio: não pediu a carga das Coleções")
	_G.C_PetJournal, _G.GetNumCompanions, _G.GetCompanionInfo, _G.C_AddOns = savedPJ, savedN, savedI, savedAddOns
end)
-- gravar passagem (issue #99): anda, grava, a busca recebe, o relatório leva
step("Passages", function()
	local T, pw = ns.Travel, ns.Travel.PlayerWorld
	local pos = { c = 0, x = -635, y = -4720 }
	T.PlayerWorld = function() return { c = pos.c, x = pos.x, y = pos.y } end
	ns.db.passages = {}
	ns.Passages:Command("")
	assert(ns.Passages:Recording(), "não começou a gravar")
	local upd = ns.eventFrame and ns.eventFrame:GetScript("OnUpdate")
	for _ = 1, 10 do pos.x = pos.x + 5; if upd then upd(ns.eventFrame, 0.25) end end
	ns.Passages:Command("")
	T.PlayerWorld = pw
	assert(#ns.db.passages == 1, "passagem não foi gravada")
	assert(ns.terrain.passages and #ns.terrain.passages >= #(ns.passagesData or {}) + 1, "a busca não recebeu a passagem")
	local txt = ns.Report.ReportText(ns.Report.Context(), "x")
	assert(txt:find("Recorded passages"), "o relatório não leva as passagens")
	ns.Passages:Command("limpar")
	assert(#ns.db.passages == 0, "limpar não apagou")
end)
-- entrou no mundo (#114): a rota velha (com caminho que falhou) é refeita do zero alguns tiques depois, como fechar
-- e abrir o guia; o relatório leva o estado da rota
step("Fresh route after entering world", function()
	local T = ns.Travel
	local pw, w = T.PlayerWorld, T.World
	T.PlayerWorld = function() return { c = 0, x = -10500, y = 1050 } end
	T.World = function() return { c = 0, x = -10560, y = 1010 } end
	local ok, err = pcall(function()
		local upd = ns.eventFrame:GetScript("OnUpdate")
		ns.Destinations:Set("manual", { zone = "Westfall", x = 50, y = 50, label = "X" })
		upd(ns.eventFrame, 1.01)                           -- o jogador já está aqui (sem salto no tique seguinte, #123)
		local r1 = T:Route()
		assert(r1 and r1.legs[1], "sem rota")
		r1.legs[1].path, r1.legs[1].pathFail, r1.legs[1].pathAt = false, true, { c = 0, x = -10500, y = 1050 }
		assert(T:Describe():find("fail"), "o relatório não mostra a falha do caminho")
		-- os deslocamentos que o plano vê (#138): o vínculo, a pedra ou o Recall e os teleportes
		assert(T:Describe():find("bind ? · no hearth · tp 0", 1, true), "o relatório sem a pedra: " .. T:Describe())
		local bind0, count0 = ns.char.bind, ns.ItemCount
		ns.char.bind = { name = "Goldshire", c = 0, x = -9460, y = 50 }
		ns.ItemCount = function(id) return id == 6948 and 1 or 0 end
		assert(T:Describe():find("bind ok · stone 0s · tp 0", 1, true), "o relatório não mostra a pedra: " .. T:Describe())
		ns.char.bind, ns.ItemCount = bind0, count0
		-- tela de carregamento comum (masmorra, pedra, barco entre continentes): não refaz
		ns.fire("PLAYER_ENTERING_WORLD", false, false); ns.fire("LOADING_SCREEN_DISABLED")
		for _ = 1, 4 do upd(ns.eventFrame, 1.01) end
		assert(T:Route() == r1, "refez a rota numa tela de carregamento comum")
		-- login: refaz do zero
		ns.fire("PLAYER_ENTERING_WORLD", true, false)
		for _ = 1, 4 do upd(ns.eventFrame, 1.01) end
		local r2 = T:Route()
		assert(r2 and r2 ~= r1 and not r2.legs[1].pathFail, "a rota não foi refeita do zero ao entrar no mundo")
		-- /reload a bordo: a perna de barco fica
		r2.legs[1].k, r2.legs[1].boarded = "ship", 1
		ns.fire("PLAYER_ENTERING_WORLD", false, true)
		for _ = 1, 4 do upd(ns.eventFrame, 1.01) end
		assert(T:Route() == r2, "refez a rota a bordo")
		r2.legs[1].k, r2.legs[1].boarded = "walk", nil
		assert(ns.Report.ReportText(ns.Report.Context(), "x"):find("Route: dest manual"), "relatório sem a rota")
	end)
	ns.Destinations:Clear("manual")
	T.PlayerWorld, T.World = pw, w
	assert(ok, err)
end)
-- horário dividido com a guilda e o grupo (#116): a observação própria sai; a de outro entra; o eco e o lixo não;
-- a pergunta tem resposta
step("TransitShare", function()
	local sent, guild, after = {}, _G.IsInGuild, _G.C_Timer.After
	_G._sent, _G.IsInGuild = sent, function() return true end
	_G.C_Timer.After = function(_, f) f() end
	local ok, err = pcall(function()
		local ship = ns.travel.ships[1]
		local now = GetServerTime()
		local store = ns.Travel:Transit()
		store[ship.id] = nil
		ns.Travel:Observe(ship.id, 1, "arr", now - 50)
		local foi = false
		for _, m in ipairs(sent) do
			if m[1] == "LSTransit" and m[3] == "GUILD" and m[2]:find("^o|" .. ship.id .. "|1|a|") then foi = true end
		end
		assert(foi, "a observação própria não foi para a guilda")
		assert(store[ship.id].own == now - 50, "a própria não ficou marcada")
		store[ship.id] = nil
		ns.fire("CHAT_MSG_ADDON", "LSTransit", ("o|%d|2|d|%d"):format(ship.id, now - 30), "GUILD", "Outro")
		assert(store[ship.id] and store[ship.id].last == now - 30 and not store[ship.id].own,
			"a observação da guilda não entrou")
		ns.fire("CHAT_MSG_ADDON", "LSTransit", ("o|%d|1|a|%d"):format(ship.id, now - 10), "GUILD", "Teste")
		assert(store[ship.id].last == now - 30, "o eco da própria mensagem entrou")
		ns.fire("CHAT_MSG_ADDON", "LSTransit", ("o|%d|1|a|%d"):format(ship.id, now - 10), "WHISPER", "Outro")
		assert(store[ship.id].last == now - 30, "sussurro entrou (só guilda e grupo)")
		ns.fire("CHAT_MSG_ADDON", "LSTransit", ("o|%d|1|a|%d"):format(ship.id, now - 10), "GUILD", "Alguem-OutroReino")
		assert(store[ship.id].last == now - 30, "horário de outro reino entrou")
		ns.fire("CHAT_MSG_ADDON", "LSTransit", "o|999999|1|a|5", "GUILD", "Outro")
		assert(store[999999] == nil, "transporte desconhecido entrou")
		-- de fora só move a fase: o período aprendido fica
		store[ship.id].T = 999
		ns.fire("CHAT_MSG_ADDON", "LSTransit", ("o|%d|1|a|%d"):format(ship.id, now - 20), "GUILD", "Outro")
		assert(store[ship.id].last == now - 20 and store[ship.id].T == 999, "a de fora mexeu no período aprendido")
		store[ship.id].T = nil
		-- pergunta sem nada a dizer não trava o canal: a seguinte, com horário, tem resposta (numa mensagem só)
		local guarda = store[ship.id]
		for _, sh in ipairs(ns.travel.ships) do store[sh.id] = nil end
		local antes = #sent
		ns.fire("CHAT_MSG_ADDON", "LSTransit", "q", "GUILD", "Outro")
		assert(#sent == antes, "respondeu sem ter horário")
		store[ship.id] = guarda
		ns.fire("CHAT_MSG_ADDON", "LSTransit", "q", "GUILD", "Outro")
		local resp = 0
		for i = antes + 1, #sent do
			if sent[i][3] == "GUILD" and sent[i][2]:find(("%d|1|a|%d"):format(ship.id, now - 20), 1, true) then
				resp = resp + 1
			end
		end
		assert(resp == 1, "a pergunta ficou sem resposta (ou foi em várias)")
		-- ao entrar num grupo, pergunta só ao grupo
		local ig = _G.IsInGroup
		_G.IsInGroup = function() return true end
		antes = #sent
		ns.TransitShare:Ask(true)
		_G.IsInGroup = ig
		for i = antes + 1, #sent do assert(sent[i][3] ~= "GUILD", "a pergunta do grupo acordou a guilda") end
		assert(#sent > antes, "a pergunta do grupo não saiu")
		ns.db.transitShare = false
		antes = #sent
		ns.Travel:Observe(ship.id, 1, "arr", now - 5)
		assert(#sent == antes, "desligado e ainda manda")
		ns.db.transitShare = nil
	end)
	_G._sent, _G.IsInGuild, _G.C_Timer.After = nil, guild, after
	assert(ok, err)
end)
-- o que o guia não cita (#118): quest pronta com a entrega perto e livros na cidade do bibliotecário — na lista do
-- "Enquanto está aqui" e um aviso só
step("Nearby off-guide", function()
	local N, WP, TP, QL = ns.Nearby, ns.Waypoint, ns.TravelPlanner, _G.C_QuestLog
	local sDist, sIn, sNum, sInfo, sComp = WP.DistanceTo, TP.InZone, QL.GetNumQuestLogEntries, QL.GetInfo, QL.IsComplete
	local sCount, sShow = ns.ItemCount, ns.Toast.Show
	local toasts = {}
	local ok, err = pcall(function()
		local gq = N.Excluded(N.GuideTurnins(ns.currentGuide.steps, function(g) return ns.QuestState.QuestOf(g) end),
			ns.char.currentStep, ns.char.skipped)
		local fora
		for q in pairs(ns.questEnd) do if not gq[q] then fora = q; break end end
		local livro = ns.Collect:Lists().books[1]
		assert(fora and livro, "sem quest fora do guia ou sem livro nos dados")
		-- só os pontos de fora do guia ficam perto (os do guia têm verbo): o limite de 3 linhas não os esconde
		WP.DistanceTo = function(_, g) return (g and not g.verb) and 40 or nil end
		TP.InZone = function() return true end
		QL.GetNumQuestLogEntries = function() return 1 end
		QL.GetInfo = function() return { questID = fora } end
		QL.IsComplete = function(q) return q == fora end
		ns.ItemCount = function(id) return id == livro.item and 1 or 0 end
		ns.Toast.Show = function(_, t) toasts[#toasts + 1] = t end
		N.Scan()
		local temQ, temL = false, false
		for _, c in ipairs(N:List()) do
			if c.offGuide and c.q == fora then temQ = true end
			if c.kind == "books" and c.n == 1 then temL = true end
		end
		assert(temQ, "a quest pronta fora do guia não apareceu")
		assert(temL, "os livros na cidade do bibliotecário não apareceram")
		assert(#toasts == 2, "avisos: " .. #toasts)
		N.Scan()
		assert(#toasts == 2, "avisou de novo")
		ns.Viewer:Refresh()
	end)
	WP.DistanceTo, TP.InZone, QL.GetNumQuestLogEntries, QL.GetInfo, QL.IsComplete = sDist, sIn, sNum, sInfo, sComp
	ns.ItemCount, ns.Toast.Show = sCount, sShow
	ns.Nearby.Scan()
	assert(ok, err)
end)
-- áreas de nascimento (#121): o passo com um mob em 3+ áreas da mesma zona desenha as manchas no mapa aberto; a seta
-- fica no ponto do guia (onde quer que o jogador esteja), o clique leva às outras áreas (e dá a volta, com o tooltip
-- seguindo), o arrasto não; goal sem `goto` não vira alvo; desligado, o mapa limpa. O mundo de mentira: a zona vira
-- um quadrado de 1000 jd.
step("SpawnAreas", function()
	local SA, D, T, WP, TP = ns.SpawnAreas, ns.Destinations, ns.Travel, ns.Waypoint, ns.TravelPlanner
	local ids = {}
	for q in pairs(ns.spawnQuest) do ids[#ids + 1] = q end
	table.sort(ids)
	local qid, obj, zone, mesma
	for _, q in ipairs(ids) do
		local o = SA.For(q)[1]
		local z = o.areas[1] and o.areas[1].zone
		mesma = {}
		for _, a in ipairs(o.areas) do if a.zone == z then mesma[#mesma + 1] = a end end
		if o.kind == "c" and #mesma >= 3 and ns.zoneUiMap[z] then qid, obj, zone = q, o, z; break end
	end
	assert(qid, "sem quest com um mob em 3 áreas da mesma zona")
	-- o guia manda à área maior; o jogador está em cima da última (a mais perto dele): a seta fica no guia
	local alvoGuia, longe = mesma[1], mesma[#mesma]
	local goal = { verb = "kill", id = obj.id, text = "Mob Teste", q = { id = qid },
		goto_ = { zone = zone, x = alvoGuia.x, y = alvoGuia.y } }
	local passo = { goals = { goal } }
	local sGet, sPW, sW, sRoute, sDist, sIn = ns.GetStep, T.PlayerWorld, T.World, T.Route, WP.DistanceTo, TP.InZone
	local sGrey, sOwner, sAdd, canvas = ns.greySkip, GameTooltip.GetOwner, GameTooltip.AddLine, CreateFrame("Frame")
	canvas:SetSize(1000, 667)
	ns.GetStep = function() return passo end
	ns.greySkip = {}
	T.World = function(_, x, y) return { c = 0, x = (x or 0) * 10, y = (y or 0) * 10 } end
	T.PlayerWorld = function() return { c = 0, x = longe.x * 10, y = longe.y * 10 } end
	T.Route = function() return nil end
	WP.DistanceTo = function() return 50, 1, 1 end
	TP.InZone = function() return true end
	WorldMapFrame.GetMapID = function() return ns.zoneUiMap[zone] end
	WorldMapFrame.GetCanvas = function() return canvas end
	WorldMapFrame:Show()
	D:ClearStops(); D:Clear("manual")
	ns.db.arrow.enabled, ns.db.spawnAreas = true, true
	local ok, err = pcall(function()
		local alvo = D.GuideTarget()
		assert(alvo and alvo.x == goal.goto_.x and alvo.y == goal.goto_.y and alvo.goal.goto_ == goal.goto_,
			"a seta saiu do ponto do guia")
		assert(alvo.area == alvoGuia, "o ponto do guia não ficou com a área dele")
		local n = #mesma                       -- as da zona do passo
		assert(alvo.label:find("1/" .. n, 1, true), "o rótulo não diz a área: " .. tostring(alvo.label))
		SA.Update()
		local nF, nL = SA.Drawn()
		assert(_G.LodestarSpawnMap and _G.LodestarSpawnMap:IsShown() and nF > 0 and nL > 0,
			("manchas no mapa: %d faixas, %d linhas"):format(nF, nL))
		ns.Waypoint:Update()
		local ar = _G.LodestarArrow
		assert(ar and ar:IsShown() and ar.name._text:find("1/" .. n, 1, true),
			"a seta não diz a área: " .. tostring(ar and ar.name._text))
		-- arrastar não troca a área
		ar:GetScript("OnMouseDown")(ar, "LeftButton")
		ar:GetScript("OnDragStart")(ar)
		ar:GetScript("OnDragStop")(ar)
		ar:GetScript("OnMouseUp")(ar, "LeftButton")
		assert(D.GuideTarget().area == alvoGuia, "o arrasto trocou a área")
		-- clicar leva às outras áreas da zona, e dá a volta; o tooltip aberto segue
		local dica
		GameTooltip.GetOwner = function() return ar end
		GameTooltip.AddLine = function(_, t) dica = t end
		local vistas = { [alvoGuia] = true }
		for i = 2, n do
			ar:GetScript("OnMouseDown")(ar, "LeftButton")
			ar:GetScript("OnMouseUp")(ar, "LeftButton")
			local a = D.GuideTarget().area
			assert(a and not vistas[a] and a.zone == zone, "o clique " .. (i - 1) .. " não foi a uma área nova da zona")
			assert(D.GuideTarget().x == a.x, "a seta não foi ao ponto da área")
			vistas[a] = true
			assert(ar.name._text:find(i .. "/" .. n, 1, true), "a seta não seguiu: " .. tostring(ar.name._text))
			assert(dica and dica:find(i .. " de " .. n, 1, true), "o tooltip ficou na área de antes: " .. tostring(dica))
		end
		ar:GetScript("OnMouseDown")(ar, "LeftButton")
		ar:GetScript("OnMouseUp")(ar, "LeftButton")
		assert(D.GuideTarget().x == goal.goto_.x and D.GuideTarget().area == alvoGuia,
			"depois da última, a volta ao ponto do guia")
		GameTooltip.GetOwner, GameTooltip.AddLine = sOwner, sAdd
		assert(SA.ArrowHint(), "sem a dica do clique")
		ar:GetScript("OnEnter")(ar); ar:GetScript("OnLeave")(ar)
		local perto = SA.NearPlayer({ qid }, 30)
		assert(perto[1] and perto[1].area == longe and perto[1].d == 0 and perto[1].q == qid and perto[1].obj == 1,
			"perto do jogador (#122): a área onde ele está")
		-- o goal sem goto, mesmo com área, não vira alvo; o mapa ainda desenha as áreas dele
		local semGoto = { verb = "kill", id = obj.id, text = "Mob Teste", q = { id = qid } }
		passo.goals = { semGoto }
		assert(D.GuideTarget() == nil, "o goal sem goto ganhou um alvo")
		SA.Update()
		assert(_G.LodestarSpawnMap:IsShown() and SA.Drawn() > 0, "o goal sem goto não desenhou as áreas")
		passo.goals = { goal }
		-- desligado, o mapa limpa e a seta fica no ponto do passo (sem a volta)
		ns.db.spawnAreas = false
		SA.Refresh(); SA.Update()
		assert(not _G.LodestarSpawnMap:IsShown(), "desligado e a mancha ficou no mapa")
		local g = D.GuideTarget()
		assert(g and not g.spawn and g.x == goal.goto_.x and g.goal == goal, "desligado e a seta não voltou ao passo")
		assert(not SA.Click(), "desligado, o clique fez algo")
	end)
	ns.db.spawnAreas = true
	ns.GetStep, T.PlayerWorld, T.World, T.Route, WP.DistanceTo, TP.InZone = sGet, sPW, sW, sRoute, sDist, sIn
	ns.greySkip, GameTooltip.GetOwner, GameTooltip.AddLine = sGrey, sOwner, sAdd
	WorldMapFrame.GetMapID, WorldMapFrame.GetCanvas = nil, nil
	SA.Refresh(); SA.Update()
	T:Replan(true)
	assert(ok, err)
end)
-- nesta área (#122): um diário de mentira com 3 quests e 5 objetivos numa área só (o jogador dentro de todas): os
-- abertos aparecem, os da quest do passo primeiro, com a contagem; o feito não; o do cartão do passo não repete; o
-- clique guia à área; fora da área a lista esvazia; desligado, some. O mundo: a zona vira um quadrado de 1000 jd.
step("AreaGoals", function()
	local AG, SA, D, T, TP, WP, QL = ns.AreaGoals, ns.SpawnAreas, ns.Destinations, ns.Travel, ns.TravelPlanner,
		ns.Waypoint, _G.C_QuestLog
	local DIG = "0123456789abcdefghijklmnopqrstuvwxyz"
	local function b36(v)
		v = math.floor(v + 0.5)
		local hi = math.floor(v / 36)
		return DIG:sub(hi + 1, hi + 1) .. DIG:sub(v % 36 + 1, v % 36 + 1)
	end
	local zi
	for i, z in ipairs(ns.spawnZones) do if z == "Westfall" then zi = i end end
	assert(zi, "Westfall fora do SpawnAreas")
	local function area(cx, cy, hull)
		local t = b36(zi) .. b36(cx * 10) .. b36(cy * 10) .. b36(6)
		for _, v in ipairs(hull) do t = t .. b36(v * 10) end
		return t
	end
	local sq = function(x0, y0, x1, y1) return { x0, y0, x1, y0, x1, y1, x0, y1 } end
	local A, B, C = 990001, 990002, 990003
	-- A: dois mobs (o 1º também nasce longe, e numa área vizinha a leste); B: o objeto e o item na ordem do banco (o
	-- diário tem o item antes); C: um mob
	ns.spawnQuest[A] = { "c9001;" .. area(52, 48, sq(45, 45, 55, 55)) .. ";" .. area(80, 80, sq(78, 78, 82, 82))
		.. ";" .. area(58, 50, sq(55.5, 45, 62, 55)), "c9002;" .. area(51, 50, sq(48, 46, 58, 56)) }
	ns.spawnQuest[B] = { "o9003;" .. area(50, 50, sq(44, 44, 56, 56)), "i9004;" .. area(49, 51, sq(46, 47, 54, 57)) }
	ns.spawnQuest[C] = { "c9005;" .. area(47, 52, { 40, 40, 60, 40, 50, 60 }) }
	local function ob(t, text, have, need, done)
		return { type = t, text = text, numFulfilled = have, numRequired = need, finished = done or false }
	end
	local log = {
		[A] = { ob("monster", "Lobo Alfa slain: 2/10", 2, 10), ob("monster", "Lobo Beta slain: 0/6", 0, 6) },
		[B] = { ob("item", "Caixa de suprimentos: 2/8", 2, 8), ob("object", "Totem: 1/1", 1, 1, true) },
		[C] = { ob("monster", "Coruja Selvagem slain: 0/20", 0, 20) },
	}
	local ids = { A, B, C }
	local passo = { goals = { { verb = "goto_", text = "Lá", q = { id = A } } } }
	local sGet, sPW, sW, sRoute, sDist, sIn = ns.GetStep, T.PlayerWorld, T.World, T.Route, WP.DistanceTo, TP.InZone
	local sNum, sInfo, sObj, sIdx = QL.GetNumQuestLogEntries, QL.GetInfo, QL.GetQuestObjectives, QL.GetLogIndexForQuestID
	local px, py = 500, 500
	ns.GetStep = function() return passo end
	T.World = function(_, x, y) return { c = 0, x = (x or 0) * 10, y = (y or 0) * 10 } end
	T.PlayerWorld = function() return px and { c = 0, x = px, y = py } or nil end
	T.Route = function() return nil end
	WP.DistanceTo = function() return 50, 1, 1 end
	TP.InZone = function() return true end
	QL.GetNumQuestLogEntries = function() return #ids end
	QL.GetInfo = function(i) return ids[i] and { questID = ids[i] } end
	QL.GetQuestObjectives = function(q) return log[q] or sObj(q) end
	QL.GetLogIndexForQuestID = function(q) if log[q] then return 1 end return sIdx(q) end
	D:ClearStops(); D:Clear("manual")
	ns.db.areaGoals = true
	local canvas = CreateFrame("Frame"); canvas:SetSize(1000, 667)
	local ok, err = pcall(function()
		AG.Scan(true)
		local rows = AG.List()
		local got = {}
		for _, r in ipairs(rows) do got[#got + 1] = r.q .. ":" .. r.log end
		assert(table.concat(got, ",") == ("%d:1,%d:2,%d:1,%d:1"):format(A, A, B, C),
			"nesta área: os abertos, os da quest do passo primeiro: " .. table.concat(got, ","))
		assert(rows[1].name == "Lobo Alfa" and AG.Count(rows[1]) == "2/10" and rows[3].name == "Caixa de suprimentos"
			and AG.Count(rows[3]) == "2/8" and rows[3].kind == "i", "nome e contagem do diário")
		local f = ns.Viewer:GetFrame()
		assert(f.areaLabel:IsShown() and f.areaCard:IsShown() and not f.areaMore:IsShown(), "o bloco não apareceu")
		for i = 1, 4 do assert(f.areaRows[i]:IsShown(), "linha " .. i .. " não apareceu") end
		assert(not f.areaRows[5]:IsShown(), "linha a mais")
		assert(f.areaRows[1].text._text == "Lobo Alfa" and f.areaRows[3].count._text == "2/8",
			"a linha: " .. tostring(f.areaRows[1].text._text) .. " / " .. tostring(f.areaRows[3].count._text))
		f.areaRows[3]:GetScript("OnEnter")(f.areaRows[3]); f.areaRows[3]:GetScript("OnLeave")(f.areaRows[3])
		-- o clique guia à área de onde ele está (o ponto-alvo dela)
		f.areaRows[3]:Click()
		local m = D:Get("manual")
		assert(m and m.zone == "Westfall" and math.abs(m.x - 49) < 0.01 and math.abs(m.y - 51) < 0.01,
			"o clique não guiou à área: " .. tostring(m and m.x))
		D:Clear("manual")
		f.areaRows[1]:Click()
		m = D:Get("manual")
		assert(m and math.abs(m.x - 52) < 0.01, "o objetivo com duas áreas: a de onde ele está, não a longe")
		D:Clear("manual")
		-- andou para a área vizinha do mesmo objetivo: o clique na linha (ainda a velha) vai à área nova, e a janela
		-- segue (a área entra na assinatura)
		local velha = f.areaRows[1]._row
		px, py = 590, 500
		f.areaRows[1]:Click()
		m = D:Get("manual")
		assert(m and math.abs(m.x - 58) < 0.01,
			"a área vizinha do mesmo objetivo: o clique foi à velha " .. tostring(m and m.x))
		assert(f.areaRows[1]._row ~= velha and f.areaRows[1]._row.area.k == 3, "a janela não seguiu a área nova")
		D:Clear("manual")
		px, py = 500, 500
		AG.Scan()
		assert(#AG.List() == 4 and AG.List()[1].area.k == 1, "de volta: a área de antes")
		local rel = ns.Report.ReportText(ns.Report.Context(), "x")
		assert(rel:find("In this area: 4 lines · unmapped objectives: 0 now", 1, true), "o relatório sem o Nesta área")
		-- o Enquanto está aqui não repete o objetivo que está aqui
		assert(AG.Covers({ verb = "kill", id = 9005, q = { id = C } }) and not AG.Covers({ verb = "kill", q = { id = 7 } }),
			"Covers: o objetivo da lista")
		-- o mapa: as áreas deles, mais suaves (o passo não tem área)
		WorldMapFrame.GetMapID = function() return ns.zoneUiMap.Westfall end
		WorldMapFrame.GetCanvas = function() return canvas end
		WorldMapFrame:Show()
		SA.Update()
		local nF, nL = SA.Drawn()
		assert(_G.LodestarSpawnMap and _G.LodestarSpawnMap:IsShown() and nF > 0 and nL > 0,
			("nesta área no mapa: %d faixas, %d linhas"):format(nF, nL))
		-- o objetivo que o cartão do passo mostra sai da lista
		passo.goals = { { verb = "kill", id = 9001, text = "Lobo Alfa", q = { id = A, obj = 1 } } }
		AG.Scan(true)
		assert(#AG.List() == 3 and AG.List()[1].q == A and AG.List()[1].log == 2, "o do cartão repetiu na lista")
		-- a contagem muda: a linha segue
		log[C][1] = ob("monster", "Coruja Selvagem slain: 5/20", 5, 20)
		ns.fire("QUEST_LOG_UPDATE")
		AG.Scan()
		local cnt
		for _, r in ipairs(AG.List()) do if r.q == C then cnt = AG.Count(r) end end
		assert(cnt == "5/20", "a contagem não seguiu o diário: " .. tostring(cnt))
		-- fora da área: a lista esvazia
		px, py = 950, 950
		AG.Scan()
		assert(#AG.List() == 0 and not f.areaCard:IsShown() and not f.areaRows[1]:IsShown(), "fora da área e a lista ficou")
		px, py = 500, 500
		AG.Scan()
		assert(#AG.List() == 3, "de volta à área: a lista voltou")
		-- sem posição (masmorra, tela de carga): a lista esvazia
		px = nil
		AG.Scan()
		assert(#AG.List() == 0 and not f.areaCard:IsShown(), "sem posição e a lista ficou")
		px, py = 500, 500
		AG.Scan()
		assert(#AG.List() == 3, "com posição de novo: a lista voltou")
		-- desligado, some (a janela e o mapa; o passo de novo sem área própria)
		passo.goals = { { verb = "goto_", text = "Lá", q = { id = A } } }
		AG.Scan(true); SA.Update()
		assert(_G.LodestarSpawnMap:IsShown(), "as áreas de nesta área sumiram do mapa")
		ns.db.areaGoals = false
		AG.Refresh()
		assert(#AG.List() == 0 and not f.areaCard:IsShown(), "desligado e a lista ficou")
		assert(not _G.LodestarSpawnMap:IsShown(), "desligado e as áreas ficaram no mapa")
	end)
	ns.db.areaGoals = true
	ns.GetStep, T.PlayerWorld, T.World, T.Route, WP.DistanceTo, TP.InZone = sGet, sPW, sW, sRoute, sDist, sIn
	QL.GetNumQuestLogEntries, QL.GetInfo, QL.GetQuestObjectives, QL.GetLogIndexForQuestID = sNum, sInfo, sObj, sIdx
	ns.spawnQuest[A], ns.spawnQuest[B], ns.spawnQuest[C] = nil, nil, nil
	WorldMapFrame.GetMapID, WorldMapFrame.GetCanvas = nil, nil
	D:Clear("manual")
	AG.Refresh()
	assert(ok, err)
end)
-- voo que passa por outros (#124): a linha diz por onde, depois do " · " (a linha de baixo na Navegação)
step("LegText via", function()
	local t = ns.Waypoint.LegText({ leg = 1, legs = { { k = "flight", name = "Hammerfall, Arathi", s = 250,
		via = { "Tarren Mill, Hillsbrad" } } } }, 1)
	local head, tail = t:match("^(.-) · (.+)$")
	assert(head and head:find("Hammerfall", 1, true) and tail:find("Tarren Mill", 1, true)
		and not tail:find("Hillsbrad", 1, true), "voo sem o via: " .. t)
	-- a linha de baixo da Navegação: só os do meio (o tempo já está à direita)
	local v = ns.Waypoint.ViaText({ k = "flight", via = { "Tarren Mill, Hillsbrad" } })
	assert(v and v:find("Tarren Mill", 1, true) and not v:find(":%d"), "via: " .. tostring(v))
	assert(ns.Waypoint.ViaText({ k = "flight" }) == nil and ns.Waypoint.ViaText({ k = "walk", via = { "X" } }) == nil,
		"via sem os do meio")
end)
-- desvio do terreno (#125): a perna a pé que ainda não começou, bem mais longa pelo terreno, corrige a rota
step("Terrain detour", function()
	local T, TR = ns.Travel, ns.Terrain
	local pw, w0, ctx0, path0 = T.PlayerWorld, T.World, T.Context, TR.Path
	local sw, sh
	for _, v in pairs(ns.travel.nodes) do
		if v.n:find("^Stormwind") then sw = v elseif v.n:find("^Sentinel Hill") then sh = v end
	end
	local eu = { c = sw.c, x = sw.x + 15, y = sw.y }
	T.PlayerWorld = function() return { c = eu.c, x = eu.x, y = eu.y } end
	T.World = function() return { c = sh.c, x = sh.x - 400, y = sh.y } end          -- 400 jd ao sul de Sentinel Hill
	T.Context = function(self)
		local c = ctx0(self)
		c.known = {}
		for id, v in pairs(ns.travel.nodes) do if v.f:find("A", 1, true) then c.known[id] = true end end
		return c
	end
	local desvio = 0
	TR.Path = function(_, de, para)
		if math.abs(de.x - eu.x) < 1 and math.abs(de.y - eu.y) < 1 then return { de, para } end
		desvio = desvio + 1                                -- do mestre de voo: dá a volta (3000 jd para o lado)
		return { de, { c = de.c, x = de.x + 3000, y = de.y }, para }
	end
	local ok, err = pcall(function()
		local upd = ns.eventFrame:GetScript("OnUpdate")
		ns.Destinations:Set("manual", { zone = "Westfall", x = 62, y = 60, label = "X" })
		T:Fresh()
		local r1 = T:Route()
		local ks = {}
		for _, l in ipairs(r1 and r1.legs or {}) do ks[#ks + 1] = l.k end
		assert(r1 and #r1.legs >= 3 and r1.legs[#r1.legs].k == "walk", "sem voo e a pé no fim: " .. table.concat(ks, ","))
		local fim, s1 = r1.legs[#r1.legs], r1.legs[#r1.legs].s
		for _ = 1, 10 do upd(ns.eventFrame, 0.06) end
		assert(desvio >= 1, "o caminho da perna seguinte não foi calculado")
		assert(#T:Context().desvios >= 1, "o desvio não voltou ao planejador")
		assert(T:Route() ~= r1 or fim.s > s1 * 2, "a rota não viu o desvio")
	end)
	ns.Destinations:Clear("manual")
	T.PlayerWorld, T.World, T.Context, TR.Path = pw, w0, ctx0, path0
	T:ResetPaths()
	assert(ok, err)
end)
-- desvio na perna atual (#125): fica guardado de onde o caminho saiu (a rota nova não volta à reta e alterna)
step("Terrain detour current leg", function()
	local T, TR = ns.Travel, ns.Terrain
	local pw, w0, path0 = T.PlayerWorld, T.World, TR.Path
	local eu = { c = 0, x = -10500, y = 1050 }
	T.PlayerWorld = function() return { c = eu.c, x = eu.x, y = eu.y } end
	T.World = function() return { c = 0, x = -10500 - 600, y = 1050 } end             -- 600 jd ao sul, a pé
	TR.Path = function(_, de, para) return { de, { c = de.c, x = de.x, y = de.y + 3000 }, para } end
	local ok, err = pcall(function()
		local upd = ns.eventFrame:GetScript("OnUpdate")
		T:ResetPaths()
		ns.Destinations:Set("manual", { zone = "Westfall", x = 50, y = 50, label = "X" })
		T:Fresh()
		local r1 = T:Route()
		assert(r1 and r1.legs[1].k == "walk", "sem rota a pé")
		for _ = 1, 10 do upd(ns.eventFrame, 0.06) end
		local achou
		for _, dv in ipairs(T:Context().desvios) do
			if math.abs(dv.a.x - eu.x) < 1 and math.abs(dv.a.y - eu.y) < 1 and dv.f > 5 then achou = true end
		end
		assert(achou, "o desvio da perna atual não ficou guardado")
	end)
	ns.Destinations:Clear("manual")
	T.PlayerWorld, T.World, TR.Path = pw, w0, path0
	T:ResetPaths()
	assert(ok, err)
end)
-- andando até o mestre de voo (#125): a rota a pé que a reta acha melhor, sem medida daqui e com desvio medido para o
-- mesmo fim, só entra depois de medir — a rota não alterna
step("Terrain detour measure first", function()
	local T, TR = ns.Travel, ns.Terrain
	local pw, w0, ctx0, path0, dados = T.PlayerWorld, T.World, T.Context, TR.Path, ns.travel
	local eu = { c = 0, x = 0, y = 0 }
	local alvo = { c = 0, x = 600, y = 0 }
	ns.travel = { nodes = { [1] = { n = "Perto", c = 0, x = 0, y = 50, f = "A" }, [2] = { n = "Lá", c = 0, x = 600, y = 50, f = "A" } },
		flights = { [1] = { [2] = { s = 80, p = { 0, 50, 600, 50 } } } }, ships = {} }
	T.PlayerWorld = function() return { c = eu.c, x = eu.x, y = eu.y } end
	T.World = function() return { c = alvo.c, x = alvo.x, y = alvo.y } end
	T.Context = function(self)
		local c = ctx0(self)
		c.known, c.hearth, c.teleports, c.speed = { [1] = true, [2] = true }, nil, {}, 7
		return c
	end
	local medidas = {}
	TR.Path = function(_, de, para)
		medidas[#medidas + 1] = de
		-- daqui até o alvo, a pé dá a volta (bem mais longo); do lado de lá (o voo pousa ali) e até o voo, reto
		if de.x > 300 or para.x < 300 then return { de, para } end
		return { de, { c = de.c, x = de.x, y = de.y + 1500 }, para }
	end
	local ok, err = pcall(function()
		local upd = ns.eventFrame:GetScript("OnUpdate")
		T:ResetPaths()
		ns.Destinations:Set("manual", { zone = "Westfall", x = 50, y = 50, label = "X" })
		T:Fresh()
		assert(T:Route() and T:Route().legs[1].k == "walk" and #T:Route().legs == 1, "começa a pé (a reta)")
		for _ = 1, 10 do upd(ns.eventFrame, 0.06) end                -- mede a perna atual: desvio, voa
		local function voa()
			for _, l in ipairs(T:Route() and T:Route().legs or {}) do if l.k == "flight" then return true end end
			return false
		end
		assert(voa(), "o desvio medido não trocou para o voo")
		for _ = 1, 4 do eu.y = eu.y - 100; upd(ns.eventFrame, 1.01) end   -- andou 400 jd: fora do raio da medida
		assert(voa(), "andar trocou a rota")
		local n0 = #medidas
		T:Replan(false)                                            -- a reta daqui acha a pé melhor (103 s contra 161)
		assert(voa(), "trocou para a pé sem medir daqui")
		for _ = 1, 10 do upd(ns.eventFrame, 0.06) end
		local daqui = false
		for i = n0 + 1, #medidas do daqui = daqui or (math.abs(medidas[i].y + 400) < 1 and medidas[i].x == 0) end
		assert(daqui, "não mediu daqui")
		T:Replan(false)
		assert(voa(), "a medida daqui (desvio) não segurou a rota")
		for _ = 1, 3 do eu.y = eu.y - 100; upd(ns.eventFrame, 1.01) end   -- mais 300 jd: sem medida de novo
		T:Replan(true)                                             -- forçado com o mesmo destino (mapa de voo aberto)
		assert(voa(), "o replanejar forçado trocou para a pé sem medir")
	end)
	ns.Destinations:Clear("manual")
	ns.travel, T.PlayerWorld, T.World, T.Context, TR.Path = dados, pw, w0, ctx0, path0
	T:ResetPaths()
	assert(ok, err)
end)
-- salto (#123): portal/teleporte refaz a rota no tique seguinte; no barco (perna de barco atual), não
step("Route after teleport", function()
	local T = ns.Travel
	local pw, w = T.PlayerWorld, T.World
	local eu = { c = 0, x = -10500, y = 1050 }
	T.PlayerWorld = function() return { c = eu.c, x = eu.x, y = eu.y } end
	T.World = function() return { c = 0, x = -10560, y = 1010 } end
	local ok, err = pcall(function()
		local upd = ns.eventFrame:GetScript("OnUpdate")
		ns.Destinations:Set("manual", { zone = "Westfall", x = 50, y = 50, label = "X" })
		upd(ns.eventFrame, 1.01)
		local r1 = T:Route()
		assert(r1, "sem rota")
		eu.x = eu.x + 600                                  -- portal: 600 jd num tique
		upd(ns.eventFrame, 1.01)
		local r2 = T:Route()
		assert(r2 and r2 ~= r1, "o salto não refez a rota")
		local l1 = r2.legs[1]
		local k0, b0 = l1.k, l1.boarded
		l1.k, l1.boarded = "ship", GetServerTime()         -- a bordo: a tela de carregamento salta, mas não refaz
		eu.c, eu.x = 1, 2000
		upd(ns.eventFrame, 1.01)
		assert(T:Route() == r2, "refez a rota no meio do barco")
		l1.k, l1.boarded = "tram", nil                     -- dentro do bonde (instância própria): não refaz
		eu.c = 369
		upd(ns.eventFrame, 1.01)
		assert(T:Route() == r2, "refez a rota dentro do bonde")
		l1.k, l1.boarded = k0, b0
		eu.c = 1
		upd(ns.eventFrame, 1.01)                           -- de volta: salto que a perna a pé não explica
		local r3 = T:Route()
		assert(r3 and r3 ~= r2, "saiu do bonde sem refazer")
		upd(ns.eventFrame, 1.01)                           -- parado: sem salto, sem refazer
		assert(T:Route() == r3, "refez sem salto")
		local semPos = T.PlayerWorld
		T.PlayerWorld = function() return nil end          -- um tique sem posição (tela de carregamento)
		upd(ns.eventFrame, 1.01)
		T.PlayerWorld = semPos
		eu.c, eu.x = 0, -10500
		upd(ns.eventFrame, 1.01)
		assert(T:Route() ~= r3, "o tique sem posição desligou o salto")
	end)
	ns.Destinations:Clear("manual")
	T.PlayerWorld, T.World = pw, w
	assert(ok, err)
end)
-- faixa de XP (#126): a XP das quests do diário entra na previsão
step("XP bar quests", function()
	local QL, rx, db, shown, gt, ux = _G.C_QuestLog, _G.GetQuestLogRewardXP, ns.db.xpHud, ns.UIShown, _G.GetTime, _G.UnitXP
	local n, get, done = QL.GetNumQuestLogEntries, QL.GetInfo, QL.IsComplete
	local add = GameTooltip.AddLine
	QL.GetNumQuestLogEntries = function() return 3 end
	QL.GetInfo = function(i) return i == 1 and { isHeader = true } or { questID = 100 + i } end
	QL.IsComplete = function(id) return id == 102 end
	ns.db.xpHud = true
	ns.UIShown = function() return true end
	local dicas = {}
	GameTooltip.AddLine = function(_, t) dicas[#dicas + 1] = t end
	local ok, err = pcall(function()
		local f
		_G.GetQuestLogRewardXP = function() return 2000 end            -- 4000 de XP no diário; faltam 3800
		ns.XPHud:Update()
		f = ns.XPHud:GetFrame()
		assert(f and f:IsShown(), "faixa escondida")
		assert(f.l2:GetText():find(ns.L.ETA_QUESTS, 1, true), "as quests bastam e a faixa não disse: " .. f.l2:GetText())
		f:GetScript("OnEnter")(f)
		assert(dicas[1] and dicas[1]:find("4k", 1, true) and dicas[1]:find("2k", 1, true), "dica sem a XP das quests: "
			.. tostring(dicas[1]))
		-- meia hora de sessão com 1000 de monstro (2000/h); quests de 1000: faltam 2800, 2000 no diário -> 800 a 2000/h
		_G.GetQuestLogRewardXP = function() return 1000 end
		_G.GetTime = function() return gt() + 1800 end
		_G.UnitXP = function() return 2200 end
		ns.fire("PLAYER_XP_UPDATE")
		assert(f.l2:GetText():find("24m", 1, true), "previsão sem descontar as quests: " .. f.l2:GetText())
		-- entrega a pronta (1000, já descontada): a previsão não encurta
		ns.fire("QUEST_TURNED_IN", 102, 1000, 0)
		_G.UnitXP = function() return 3200 end
		ns.fire("PLAYER_XP_UPDATE")
		assert(f.l2:GetText():find("24m", 1, true), "a entrega já descontada contou de novo: " .. f.l2:GetText())
		_G.GetQuestLogRewardXP = nil                                    -- sem a função: como antes
		ns.XPHud:Update()
		assert(not f.l2:GetText():find(ns.L.ETA_QUESTS, 1, true), "sem a função e a faixa disse que sobe")
	end)
	QL.GetNumQuestLogEntries, QL.GetInfo, QL.IsComplete = n, get, done
	_G.GetQuestLogRewardXP, ns.db.xpHud, ns.UIShown, _G.GetTime, _G.UnitXP = rx, db, shown, gt, ux
	GameTooltip.AddLine = add
	if ns.XPHud:GetFrame() then ns.XPHud:Update() end
	assert(ok, err)
end)
-- avisar o grupo (#127): ligado por padrão; objetivo que fecha e quest que fica pronta, uma linha cada, uma vez
step("Party tell", function()
	local QL, ig, scm, cci = _G.C_QuestLog, _G.IsInGroup, _G.SendChatMessage, _G.C_ChatInfo
	local n, get, done, objs = QL.GetNumQuestLogEntries, QL.GetInfo, QL.IsComplete, QL.GetQuestObjectives
	-- quest 77 com dois objetivos; quest 78 com quatro (para o limite de 3 linhas)
	local feito = { [77] = { false, false }, [78] = { false, false, false, false, true } }   -- o 5º de 78 já feito
	local semTexto = false
	QL.GetNumQuestLogEntries = function() return 2 end
	QL.GetInfo = function(i) return { questID = 76 + i } end
	QL.IsComplete = function(q)
		for _, f in ipairs(feito[q]) do if not f then return false end end
		return true
	end
	QL.GetQuestObjectives = function(q)
		local out = {}
		for j, f in ipairs(feito[q]) do
			-- sem os dados do servidor: linha vazia e "por fazer" (o objetivo já feito não pode parecer recém-fechado)
			local vazio = semTexto and q == 78
			out[j] = { text = vazio and "" or ((f and "8/8" or "3/8") .. " Alvo " .. q .. "." .. j), finished = f and not vazio }
		end
		return out
	end
	_G.IsInGroup = function() return true end
	local ditas = {}
	_G.SendChatMessage = function(msg, canal) ditas[#ditas + 1] = canal .. "|" .. msg end
	_G.C_ChatInfo = { SendChatMessage = _G.SendChatMessage }
	local ok, err = pcall(function()
		assert(ns.db.partyTell == true, "o save antigo com o padrão desligado não virou ligado")
		ns.fire("GROUP_JOINED")                                     -- o retrato de quando entrou no grupo
		feito[77][1] = true                                         -- fechou o primeiro objetivo
		ns.PartyTell:Check()
		assert(#ditas == 1 and ditas[1]:find("^PARTY|{rt1} Lodestar %- %[Quest 77%] 8/8 Alvo 77%.1$"),
			"objetivo: " .. table.concat(ditas, " / "))
		feito[77][1] = false; ns.PartyTell:Check()                  -- perdeu o item e recuperou: não repete
		feito[77][1] = true; ns.PartyTell:Check()
		assert(#ditas == 1, "o objetivo que voltou falou de novo: " .. table.concat(ditas, " / "))
		feito[77][2] = true                                         -- o último fecha e a quest fica pronta: só a de pronta
		ns.PartyTell:Check()
		assert(#ditas == 2 and ditas[2] == "PARTY|{rt1} Lodestar - [Quest 77] pronta para entregar!" and not ditas[2]:find("Alvo 77.2", 1, true),
			"pronta: " .. table.concat(ditas, " / "))
		feito[77] = { false, false }; ns.PartyTell:Check()           -- já avisada pronta, perdeu os itens dos dois
		feito[77][2] = true; ns.PartyTell:Check()                   -- recuperou um (nunca avisado): não fala
		feito[77][1] = true; ns.PartyTell:Check()                   -- pronta de novo: não repete
		assert(#ditas == 2, "objetivo de quest já pronta falou: " .. table.concat(ditas, " / "))
		semTexto = true; ns.PartyTell:Check()                       -- os dados do servidor somem por um instante
		semTexto = false; ns.PartyTell:Check()                      -- e voltam: nada acabou de fechar
		assert(#ditas == 2, "objetivo sem texto virou objetivo fechado: " .. table.concat(ditas, " / "))
		feito[78] = { true, true, true, true, false }               -- quatro de uma vez: só 3 linhas
		ns.PartyTell:Check()
		assert(#ditas == 5, "quatro objetivos de uma vez: " .. #ditas)
		feito[78] = { false, false, false, false, false }; ns.PartyTell:Check()
		feito[78] = { true, true, true, true, false }               -- de novo: os 3 avisados não repetem; o 4º sai
		ns.PartyTell:Check()
		assert(#ditas == 6 and ditas[6]:find("Alvo 78.4", 1, true), "repetiu ou perdeu: " .. table.concat(ditas, " / "))
	end)
	QL.GetNumQuestLogEntries, QL.GetInfo, QL.IsComplete, QL.GetQuestObjectives = n, get, done, objs
	_G.IsInGroup, _G.SendChatMessage, _G.C_ChatInfo = ig, scm, cci
	assert(ok, err)
end)
-- cartão de voo (#129): o voo marcado no mapa de voo, em voo com destino, zona, tempo e barra; pousou, some
step("Flight card", function()
	local taxi, tnn, gat, early, gt, gst = _G.UnitOnTaxi, _G.TaxiNodeName, C_TaxiMap.GetAllTaxiNodes,
		_G.TaxiRequestEarlyLanding, _G.GetTime, _G.GetServerTime
	local rota0, hsf = ns.Travel.Route, _G.hooksecurefunc
	local ucId, hfId, tmId
	for id, v in pairs(ns.travel.nodes) do
		if v.n:find("^Undercity") then ucId = id elseif v.n:find("^Hammerfall") then hfId = id
		elseif v.n:find("^Tarren Mill") and v.f:find("H", 1, true) then tmId = id end
	end
	local voando, pediu, t = false, 0, 5000
	local rota
	_G.UnitOnTaxi = function() return voando end
	_G.TaxiNodeName = function() return "Hammerfall, Arathi" end
	-- sem slotIndex (casa pelo nome) e um nó de isca depois do destino; `comSlot`: o slot clicado manda, com outro nome
	local comSlot, vazio = false, false
	C_TaxiMap.GetAllTaxiNodes = function()
		if vazio then return {} end
		if comSlot then
			return { { nodeID = ucId, name = "Undercity, Tirisfal", state = 0, slotIndex = 1 },
				{ nodeID = hfId, name = "Hammerfall, Arathi", state = 1, slotIndex = 3 },
				{ nodeID = tmId, name = "Tarren Mill, Hillsbrad", state = 1, slotIndex = 2 } }
		end
		return { { nodeID = ucId, name = "Undercity, Tirisfal", state = 0 }, { nodeID = hfId, name = "Hammerfall, Arathi", state = 1 },
			{ nodeID = tmId, name = "Tarren Mill, Hillsbrad", state = 1 } }
	end
	_G.TaxiRequestEarlyLanding = function() pediu = pediu + 1 end
	_G.GetTime = function() return t end
	_G.GetServerTime = function() return t end
	ns.Travel.Route = function() return rota end
	local function voa(v) voando = v; ns.FlightCard:Update() end
	local ok, err = pcall(function()
		local FC = ns.FlightCard
		ns.char.voo = nil
		-- o timer de voo do OneForAll (#133): some com o cartão à mostra e volta como estava
		local function falso(alfa, mouse)
			local q = { a = alfa, m = mouse, kids = {} }
			function q:SetAlpha(v) self.a = v end
			function q:GetAlpha() return self.a end
			function q:EnableMouse(v) self.m = v end
			function q:IsMouseEnabled() return self.m end
			function q:IsProtected() return false end
			function q:GetChildren() return unpack(self.kids) end
			return q
		end
		-- um hooksecurefunc que funciona (o da fumaça é noop): (tabela, método, fn) chama o original e depois fn
		_G.hooksecurefunc = function(t, k, fn)
			if type(t) ~= "table" or type(t[k]) ~= "function" then return end
			local orig = t[k]
			t[k] = function(...) local r = orig(...); fn(...); return r end
		end
		local ofa, filho, filho2, protegido = falso(0.9, true), falso(1, true), falso(1, true), falso(1, true)
		function protegido:IsProtected() return true end
		ofa.kids = { filho, filho2, protegido }
		_G.OneForAllFlightTimer = ofa
		FC:Marcou(2)                                                -- marcou Hammerfall (direto de Undercity)
		voa(true)
		assert(ofa.a == 0 and ofa.m == false and filho.m == false and filho2.m == false,
			"o timer do OneForAll (ou um filho) ficou à mostra ou com mouse")
		assert(protegido.m == true, "mexeu no mouse de um filho protegido")
		ofa:SetAlpha(1)                                             -- o OneForAll esmaece de volta: o gancho zera
		assert(ofa.a == 0, "o SetAlpha do OneForAll em voo não voltou a zero")
		ofa.a = 1; ofa.m = true; FC:Update()
		assert(ofa.a == 0 and ofa.m == false, "o OneForAll mostrou de novo e o cartão não reaplicou")
		local trocado = falso(0.8, true)                            -- o OneForAll recriou o frame no meio do voo
		_G.OneForAllFlightTimer = trocado; FC:Update()
		assert(trocado.a == 0, "o frame novo do OneForAll ficou à mostra")
		local c = _G.LodestarFlightCard
		assert(c and c:IsShown(), "o cartão não abriu em voo")
		assert(c.title:GetText() == "Hammerfall" and c.sub:GetText() == "Arathi", "destino: " .. tostring(c.title:GetText()))
		local s = ns.travel.flights[ucId][hfId].s
		assert(c.time:GetText() == "~" .. FC.Fmt(s), "tempo do direto: " .. tostring(c.time:GetText()) .. " (" .. s .. " s)")
		assert(not c.land:IsShown(), "direto não tem onde pousar antes e o botão apareceu")
		t = t + 60; FC:Update()
		assert(c.time:GetText() == "~" .. FC.Fmt(s - 60), "o tempo não andou: " .. tostring(c.time:GetText()))
		voa(false)
		assert(not c:IsShown() and ns.char.voo == nil, "pousou e o cartão (ou o voo salvo) ficou")
		assert(ofa.a == 0.9 and ofa.m == true and filho.m == true and filho2.m == true and trocado.a == 0.8,
			"pousou e o timer do OneForAll (o velho ou o novo) não voltou como estava")
		ofa.a = 0.5; trocado.a = 0.5; FC:Update()                   -- depois de devolver, o Lodestar não mexe mais
		assert(ofa.a == 0.5 and trocado.a == 0.5, "o Lodestar seguiu mexendo no timer do OneForAll depois de pousar")
		ofa:SetAlpha(0.7)
		assert(ofa.a == 0.7, "o gancho seguiu zerando o SetAlpha do OneForAll depois de pousar")
		_G.OneForAllFlightTimer = ofa; ofa.a = 0.9
		comSlot = true; FC:Marcou(2)                                -- o slot 2 é Tarren Mill, mesmo com o nome do 3
		voa(true)
		assert(c.title:GetText() == "Tarren Mill", "o slot clicado não mandou: " .. tostring(c.title:GetText()))
		voa(false); comSlot = false
		vazio = true; FC:Marcou(2); vazio = false                   -- o mapa já fechou: nada marcado
		voa(true)
		assert(c.title:GetText() == ns.L.IN_FLIGHT, "marcou sem o nó: " .. tostring(c.title:GetText()))
		voa(false)
		ns.char.voo = { nome = "Velho", s = 600, t0 = t }           -- salvo de um pouso com o addon fora
		FC:Update()
		assert(ns.char.voo == nil, "o voo salvo ficou fora de voo")
		-- /reload em voo: o voo salvo (decolou há 50 s) volta, sem marcar nem rota
		ns.char.voo = { nome = "Tarren Mill, Hillsbrad", s = 200, t0 = t - 50 }
		voa(true)
		assert(c.title:GetText() == "Tarren Mill" and c.time:GetText() == "~2:30", "voo salvo: " .. tostring(c.title:GetText())
			.. " " .. tostring(c.time:GetText()))
		voa(false)
		-- marcado há mais de 2 min não vale: a perna de voo da rota (dois trechos, 299 s com a decolagem)
		FC:Marcou(2)
		t = t + 121
		rota = { leg = 1, legs = { { k = "flight", name = "Revantusk Village, The Hinterlands", s = 299,
			via = { "Tarren Mill, Hillsbrad" } } } }
		voa(true)
		assert(c.title:GetText() == "Revantusk Village" and c.time:GetText() == "~4:49", "perna da rota: "
			.. tostring(c.title:GetText()) .. " " .. tostring(c.time:GetText()))
		assert(c.land:IsShown(), "com mestre de voo no meio e sem o botão de pousar")
		c.land:GetScript("OnClick")(c.land)
		assert(pediu == 1 and not c.land:IsShown() and c.time:GetText() == ns.L.FLIGHT_LANDING and not c.bar:IsShown(),
			"pousar antes: " .. tostring(c.time:GetText()))
		assert(ns.char.voo and ns.char.voo.pousando, "o pedido de pousar não ficou salvo para o /reload")
		local salvo = ns.char.voo
		voa(false); ns.char.voo = salvo; voa(true)                 -- /reload depois do pedido: segue pousando
		assert(c.time:GetText() == ns.L.FLIGHT_LANDING and not c.land:IsShown(), "o pedido de pousar não voltou do /reload")
		voa(false); voa(true)                                       -- pousou e voou de novo: o botão volta
		assert(c.land:IsShown(), "o botão não voltou no voo seguinte")
		voa(false)
		rota = { leg = 1, legs = { { k = "flight", name = "Hammerfall, Arathi", s = 289 } } }   -- perna direta, sem via
		voa(true)
		assert(c.time:GetText() == "~4:39" and not c.land:IsShown(), "perna direta da rota: " .. tostring(c.time:GetText()))
		rota = { leg = 1, legs = { { k = "flight", name = "Revantusk Village, The Hinterlands", s = 299,
			via = { "Tarren Mill, Hillsbrad" } } } }
		voa(false); voa(true)
		_G.TaxiRequestEarlyLanding = nil; FC:Update()
		assert(not c.land:IsShown(), "sem a função no cliente e o botão apareceu")
		ns.db.flightCard = false; FC:Update()
		assert(not c:IsShown(), "desligado e o cartão ficou")
		assert(ofa.a == 0.9 and ofa.m == true, "cartão desligado e o timer do OneForAll ficou escondido")
		ns.db.flightCard = true
		voa(false); rota = nil; ns.char.voo = nil
		voa(true)                                                   -- sem marcar, sem salvo, sem rota: conta para cima
		assert(c:IsShown() and c.title:GetText() == ns.L.IN_FLIGHT and c.time:GetText() == "+0:00", "sem dados: "
			.. tostring(c.title:GetText()) .. " " .. tostring(c.time:GetText()))
		voa(false)
	end)
	_G.UnitOnTaxi, _G.TaxiNodeName, C_TaxiMap.GetAllTaxiNodes, _G.TaxiRequestEarlyLanding = taxi, tnn, gat, early
	_G.GetTime, _G.GetServerTime, ns.Travel.Route = gt, gst, rota0
	ns.db.flightCard, ns.char.voo, _G.OneForAllFlightTimer, _G.hooksecurefunc = true, nil, nil, hsf
	assert(ok, err)
end)
-- compras do guia (#134): a lista pelo vínculo e pela bolsa, a linha na janela do guia e o painel na casa de leilões
step("Guide shopping", function()
	local SH = ns.Shopping
	local info, inst, count, icon, rl = ns.ItemInfo, ns.ItemInfoInstant, ns.ItemCount, ns.ItemIcon, C_Item.RequestLoadItemDataByID
	local guia, passo, refresh, goto0, atr = ns.currentGuide, ns.char.currentStep, ns.Viewer.Refresh, ns.Services.GoTo, _G.Auctionator
	local ahf, modo = _G.AuctionHouseFrame, _G.AuctionHouseFrameDisplayMode
	-- Linen e carne sem vínculo; a pena presa ao pegar; o 777 ainda fora do cache; 1001-1012 negociáveis (o "+N")
	local vinc = { [2589] = 0, [769] = 0, [4589] = 1 }
	for k = 1001, 1012 do vinc[k] = 0 end
	local naBolsa, pedidos, refreshes = { [2589] = 4 }, {}, 0
	ns.ItemInfoInstant = function(id) return id, nil, nil, nil, nil, 7, 0 end
	ns.ItemInfo = function(id)
		if vinc[id] == nil then return nil end
		return id == 2589 and "Tecido de Linho" or "Item " .. id, nil, 1, 1, 1, "", "", 20, "", 134400, 1, 7, 0, vinc[id]
	end
	ns.ItemCount = function(id) return naBolsa[id] or 0 end
	ns.ItemIcon = function() return 134400 end
	C_Item.RequestLoadItemDataByID = function(id) pedidos[id] = true end
	local idaLeilao
	ns.Services.GoTo = function(_, kind) idaLeilao = kind end
	ns.Viewer.Refresh = function() refreshes = refreshes + 1 end
	local muitos = {}
	for k = 1001, 1012 do muitos[#muitos + 1] = { verb = "collect", id = k, count = 1, text = "Zz " .. k, q = { id = 50 } } end
	ns.currentGuide = { key = "Teste", steps = {
		{ goals = { { verb = "collect", id = 2589, count = 10, text = "Linen Cloth", q = { id = 11 } } } },
		{ goals = { { verb = "collect", id = 4589, count = 10, text = "Long Elegant Feather", q = { id = 12 } } } },
		{ goals = { { verb = "collect", id = 769, count = 3, text = "Chunk of Boar Meat", q = { id = 13 } },
			{ verb = "collect", id = 777, count = 1, text = "Fora do cache", q = { id = 14 } } } },
		{ goals = muitos },
	} }
	ns.char.currentStep = 1
	local upd = ns.eventFrame:GetScript("OnUpdate")
	local buscou, iniciou, termos, modoPedido, convertidos
	local ok, err = pcall(function()
		SH:Dirty(); upd(ns.eventFrame, 1.01)
		local l = SH:List()
		assert(#l == 14 and l[1].id == 769 and l[1].falta == 3, "lista: " .. #l .. " itens")
		local linho
		for _, it in ipairs(l) do if it.id == 2589 then linho = it end end
		assert(linho and linho.falta == 6, "Linen: tira o que está na bolsa")
		assert(pedidos[777], "o item fora do cache não foi pedido ao servidor")
		assert(refreshes > 0, "a lista mudou e a janela do guia não foi redesenhada")
		SH:GoTo()
		assert(idaLeilao == "auction", "a linha não levou à casa de leilões")
		-- a bolsa muda: o evento refaz a lista e a janela acompanha
		local r0 = refreshes
		naBolsa[769] = 3; ns.fire("BAG_UPDATE_DELAYED"); upd(ns.eventFrame, 1.01)
		assert(#SH:List() == 13 and refreshes > r0, "a bolsa mudou e a lista não acompanhou")
		-- o passo muda (sem avisar): a lista é refeita do passo novo
		ns.char.currentStep = 4; upd(ns.eventFrame, 1.01)
		assert(#SH:List() == 12, "o passo mudou e a lista não acompanhou: " .. #SH:List())
		ns.char.currentStep = 1; upd(ns.eventFrame, 1.01)
		-- a quest da carne no diário pede 8 (o guia diz 3): vale o diário; entregue, sai da lista
		local inlog, done, gc = ns.IsQuestInLog, ns.IsQuestDone, ns.QuestState.Objectives
		ns.IsQuestInLog = function(q) return q == 13 end
		ns.QuestState.Objectives = function(q)               -- |q 13 sozinho: a quest inteira (carne 8 e lobos 5)
			if q == 13 then
				return { { type = "item", text = "Chunk of Boar Meat: 3/8", numRequired = 8, numFulfilled = 3 },
					{ type = "monster", text = "Wolf slain: 0/5", numRequired = 5 } }
			end
			return gc(q)
		end
		SH:Dirty(); upd(ns.eventFrame, 1.01)
		local carne
		for _, it in ipairs(SH:List()) do if it.id == 769 then carne = it end end
		ns.IsQuestDone = function(q) return q == 13 or done(q) end
		SH:Dirty(); upd(ns.eventFrame, 1.01)
		local carne2
		for _, it in ipairs(SH:List()) do if it.id == 769 then carne2 = it end end
		ns.IsQuestInLog, ns.IsQuestDone, ns.QuestState.Objectives = inlog, done, gc
		SH:Dirty(); upd(ns.eventFrame, 1.01)
		assert(carne and carne.falta == 5, "o pedido do diário não valeu: " .. tostring(carne and carne.falta))
		assert(not carne2, "a quest entregue seguiu na lista")
		-- a casa de leilões aberta: o painel, a busca exata pelo nome do cliente e o Auctionator
		_G.AuctionHouseFrameDisplayMode = { Buy = "buy" }
		_G.AuctionHouseFrame = CreateFrame("Frame", "AuctionHouseFrame", UIParent)
		_G.AuctionHouseFrame.SetDisplayMode = function(_, m) modoPedido = m end
		_G.AuctionHouseFrame.SearchBar = { SearchBox = { SetText = function(_, t) buscou = t end },
			StartSearch = function() iniciou = true end }
		_G.Auctionator = { API = { v1 = {
			CreateShoppingList = function(_, nome, lista) termos = { nome, lista } end,
			ConvertToSearchString = function(_, t) convertidos = (convertidos or 0) + 1; return t.searchString .. "|" .. tostring(t.isExact) .. "|" .. tostring(t.quantity) end,
		} } }
		SH:ShowPanel(true)
		local p = _G.LodestarShopping
		assert(p and p:IsShown() and p.rows[10]:IsShown() and p.more:IsShown(), "painel com 10 linhas e o +N")
		local rl2
		for _, r in ipairs(p.rows) do if r.btn._it and r.btn._it.id == 2589 then rl2 = r end end
		assert(rl2 and rl2.name:GetText() == "Tecido de Linho" and rl2.count:GetText() == ns.L.SHOP_MISSING:format("6"),
			"linha do painel do Linen")
		rl2.btn:GetScript("OnClick")(rl2.btn)
		assert(buscou == '"Tecido de Linho"' and iniciou and modoPedido == "buy", "busca: " .. tostring(buscou))
		assert(p.atr:IsShown(), "sem o botão do Auctionator")
		p.atr:GetScript("OnClick")(p.atr)
		assert(termos and termos[1] == "Lodestar" and #termos[2] == #SH:List() and convertidos == #SH:List(),
			"Auctionator sem a lista")
		local temLinho
		for _, t in ipairs(termos[2]) do temLinho = temLinho or t == "Tecido de Linho|true|6" end
		assert(temLinho, "o termo do Auctionator sem busca exata e quantidade")
		ns.fire("AUCTION_HOUSE_CLOSED")
		assert(not p:IsShown(), "o painel ficou com a casa de leilões fechada")
		-- nada a comprar: o painel não abre
		for k, _ in pairs(vinc) do naBolsa[k] = 99 end
		naBolsa[777] = 99; vinc[777] = 0
		SH:ShowPanel(true)
		assert(#SH:List() == 0 and not p:IsShown(), "sem nada a comprar e o painel abriu")
		ns.db.shopping = false; SH:Dirty(); upd(ns.eventFrame, 1.01)
		assert(#SH:List() == 0, "desligado e a lista ficou")
	end)
	ns.db.shopping = true
	ns.ItemInfo, ns.ItemInfoInstant, ns.ItemCount, ns.ItemIcon, C_Item.RequestLoadItemDataByID = info, inst, count, icon, rl
	ns.currentGuide, ns.char.currentStep, ns.Viewer.Refresh, ns.Services.GoTo, _G.Auctionator = guia, passo, refresh, goto0, atr
	_G.AuctionHouseFrame, _G.AuctionHouseFrameDisplayMode = ahf, modo
	SH:Dirty(); upd(ns.eventFrame, 1.01)
	assert(ok, err)
	-- a linha na janela do guia aparece com itens a comprar
	local list0 = SH.List
	SH.List = function() return { { id = 2589, nome = "Linen Cloth", falta = 6 } } end
	local ok2, err2 = pcall(function()
		ns.Viewer:Refresh()
		local vf = ns.Viewer:GetFrame()
		assert(vf.shop:IsShown() and vf.shop.text:GetText() == ns.L.SHOP_LINE:format(1), "linha das compras no guia")
		vf.shop:GetScript("OnEnter")(vf.shop); vf.shop:GetScript("OnLeave")(vf.shop)
	end)
	SH.List = list0
	ns.Viewer:Refresh()
	assert(not ns.Viewer:GetFrame().shop:IsShown() or #SH:List() > 0, "a linha ficou sem itens")
	assert(ok2, err2)
end)
-- cavernas (#135): o Maltorius no Slag Pit — a rota vai à entrada e desce pela caverna; "por cima" tira a caverna
step("Cave route", function()
	local T, CV = ns.Travel, ns.Cavernas
	local pw, w0, act0, indoors = T.PlayerWorld, T.World, ns.Destinations.Active, _G.IsIndoors
	local alvo = { c = 0, x = -6634.4, y = -1232.3 }
	local eu = { c = 0, x = -6640, y = -1250 }                          -- em cima, a uns 20 jd do ponto
	local dest = { zone = "Searing Gorge", x = 40.77, y = 35.89, label = "Overseer Maltorius" }
	local fechado = false
	T.PlayerWorld = function() return { c = eu.c, x = eu.x, y = eu.y } end
	T.World = function() return { c = alvo.c, x = alvo.x, y = alvo.y } end
	_G.IsIndoors = function() return fechado end
	local upd = ns.eventFrame:GetScript("OnUpdate")
	local ok, err = pcall(function()
		ns.char.caves = {}
		ns.Destinations:Set("manual", dest)
		T:Fresh()
		local r = T:Route()
		local ult, pen = r and r.legs[#r.legs], r and r.legs[#r.legs - 1]
		assert(ult and ult.cave == "The Slag Pit" and ult.path and #ult.path >= 2, "a última perna não é a caverna")
		assert(pen and math.abs(pen.b.x + 6767.7) < 10 and math.abs(pen.b.y + 1426.0) < 10, "a rota não vai à entrada")
		local txt = ns.Waypoint.LegText(r, #r.legs - 1)
		assert(txt:find("Slag Pit", 1, true), "o texto da perna até a entrada: " .. txt)
		-- com destino manual, a linha da janela do guia não fala da caverna (é do guia)
		ns.Viewer:Refresh()
		local vf = ns.Viewer:GetFrame()
		assert(not vf.cave:IsShown(), "a linha da caverna apareceu com destino manual")
		-- o guia é o destino: a linha, e o clique troca para "por cima"
		ns.Destinations.Active = function() return dest, "guide" end
		ns.Viewer:Refresh()
		assert(vf.cave:IsShown() and vf.cave.text:GetText() == ns.L.CAVE_IN:format("The Slag Pit"), "linha da caverna")
		vf.cave:GetScript("OnEnter")(vf.cave); vf.cave:GetScript("OnLeave")(vf.cave)
		vf.cave:GetScript("OnClick")(vf.cave)
		local r2 = T:Route()
		assert(r2 and not r2.legs[#r2.legs].cave, "por cima e a rota seguiu pela caverna")
		assert(vf.cave.text:GetText() == ns.L.CAVE_TOP:format("The Slag Pit"), "a linha não mostrou 'por cima'")
		vf.cave:GetScript("OnClick")(vf.cave)
		assert(T:Route().legs[#T:Route().legs].cave, "pela entrada de novo e a caverna não voltou")
		CV:Watch()                                                     -- o vigia guarda o estado de agora
		-- entrou (lugar fechado, a 30 jd do caminho): o vigia refaz e fica só o resto, de onde está
		eu = { c = 0, x = -6660, y = -1290 }
		fechado = true
		CV:Watch()
		local r3 = T:Route()
		assert(#r3.legs == 1 and r3.legs[1].cave and r3.legs[1].path[1].x == -6660, "entrou e a rota não seguiu o resto")
		-- quem entrou fica dentro numa câmara grande (55 jd do caminho), até sair para lugar aberto
		local e = CV.Of(dest, ns.caves)
		assert(CV:Inside(e, { c = 0, x = -6590, y = -1310 }) == true, "na câmara a 55 jd do caminho deixou de estar dentro")
		fechado = false; CV:Inside(e, { c = 0, x = -6590, y = -1310 }); fechado = true      -- saiu e voltou fechado
		-- para entrar: a 30 jd do caminho, em lugar fechado, é "dentro"; a 55 jd, não
		assert(CV:Inside(e, { c = 0, x = -6590, y = -1310 }) == false, "a 55 jd do caminho entrou sem passar perto")
		assert(CV:Inside(e, { c = 0, x = -6606.5, y = -1280.2 }) == true, "a 30 jd do caminho não contou como dentro")
		assert(CV:Inside(e, { c = 0, x = -6590, y = -1310 }) == true, "depois de entrar, a câmara a 55 jd não contou")
		eu = { c = 0, x = -6660, y = -1290 }; CV:Inside(e, eu)
		local seg2 = CV:Route(dest, { c = 0, x = -6660, y = -1290 }, false)
		assert(seg2 and not seg2.dentro, "trecho depois de uma parada usou o \"dentro\" do jogador")
		-- em voo ou a bordo, a troca não refaz a rota (sairia do meio do ar)
		local busy0, rantes = T.Busy, T:Route()
		T.Busy = function() return true end
		CV:Toggle()
		assert(T:Route() == rantes, "em voo e a troca refez a rota")
		T.Busy = busy0
		CV:Toggle()
		CV:Watch()
		-- o terreno não recalcula a perna da caverna, nem com o jogador a mais de 40 jd dela, nem ao gravar passagem
		assert(T:Route().legs[1].cave, "depois das trocas, a rota não voltou à caverna")
		local path0 = T:Route().legs[1].path
		eu = { c = 0, x = -6560, y = -1300 }
		for _ = 1, 5 do upd(ns.eventFrame, 0.06) end
		assert(T:Route().legs[1].path == path0, "o terreno recalculou o caminho da caverna")
		T:ResetPaths()
		assert(T:Route().legs[1].path == path0, "gravar passagem apagou o caminho da caverna")
		-- "por cima" na perna da caverna: a perna a pé nova não herda o caminho de dentro
		CV:Toggle()
		local rt = T:Route()
		assert(rt and not rt.legs[1].cave and rt.legs[1].path ~= path0, "a perna por cima herdou o caminho da caverna")
		CV:Toggle()
		CV:Watch()
		-- dentro, o alvo do guia muda para fora de caverna; sai; volta o alvo da caverna estando num prédio perto:
		-- a lembrança de "dentro" não fica velha
		local destFora = { zone = "Searing Gorge", x = 10, y = 10, label = "Fora" }
		ns.Destinations.Active = function() return destFora, "guide" end
		fechado = false; CV:Watch()
		fechado = true; eu = { c = 0, x = -6520, y = -1250 }               -- num prédio a ~110 jd do caminho
		ns.Destinations.Active = function() return dest, "guide" end
		assert(CV:Inside(e, { c = 0, x = -6520, y = -1250 }) == false, "a lembrança de dentro ficou velha")
		eu = { c = 0, x = -6560, y = -1300 }; fechado = true; CV:Inside(e, { c = 0, x = -6660, y = -1290 })
		-- saiu (lugar aberto, longe da entrada e do caminho): o vigia refaz e volta a ir até a entrada
		fechado = false
		CV:Watch(); CV:Watch()
		local r4 = T:Route()
		assert(#r4.legs >= 2 and r4.legs[#r4.legs].cave and not r4.legs[1].cave, "saiu e a rota seguiu pela caverna de longe")
	end)
	ns.Destinations:Clear("manual")
	T.PlayerWorld, T.World, ns.Destinations.Active, _G.IsIndoors = pw, w0, act0, indoors
	ns.char.caves = {}
	T:ResetPaths()
	ns.Viewer:Refresh()
	assert(ok, err)
end)
step("Report", function() ns.Report:Show() end)
-- as Configurações moram na Central (issue #93): abrem lá, passam por todas as seções, e o tema recarrega
step("Settings", function()
	ns.Settings:Toggle()
	assert(ns.Hub:IsShown() and ns.Hub:Current() == "settings", "Configurações fora da Central")
	for i = 1, 6 do ns.Settings:SelectSection(i) end
	-- clicar no outro tema recarrega e grava; clicar no mesmo, não
	local reloads, theme = 0, ns.db.theme or "light"
	local other = theme == "dark" and "light" or "dark"
	local cui, rui = _G.C_UI, _G.ReloadUI
	_G.C_UI, _G.ReloadUI = { Reload = function() reloads = reloads + 1 end }, function() reloads = reloads + 1 end
	local function click(v)
		for _, b in ipairs(ns.Settings.themeSeg.buttons) do if b.value == v then b:GetScript("OnClick")(b) end end
	end
	click(theme)
	assert(reloads == 0, "o mesmo tema recarregou")
	click(other)
	assert(reloads == 1 and ns.db.theme == other, "trocar o tema não recarrega")
	ns.db.theme = theme
	_G.C_UI, _G.ReloadUI = cui, rui
	ns.Settings:Toggle()
	assert(not ns.Hub:IsShown(), "Configurações: o atalho de novo fecha")
end)
-- quest cinza (issue #93): no 60, as do Westfall saem do guia; no 5, nenhuma
-- guia renomeado (issue #97): no empate de sobreposição, a faixa que começa mais perto da velha, sempre a mesma
step("RenamedGuide", function()
	local keys = { ["Leveling/Alliance/Alterac Mountains (34-34)"] = 1, ["Leveling/Alliance/Alterac Mountains (40-53)"] = 1,
		["Leveling/Alliance/Wetlands (30-33)"] = 1 }
	for _ = 1, 5 do
		assert(ns.RenamedGuideKey("Leveling/Alliance/Alterac Mountains (34-40)", keys)
			== "Leveling/Alliance/Alterac Mountains (34-34)", "renomeado: escolheu a faixa errada")
	end
	assert(ns.RenamedGuideKey("Leveling/Alliance/Silverpine Forest (11-20)",
		{ ["Leveling/Alliance/Silverpine Forest (11-18)"] = 1 }) == "Leveling/Alliance/Silverpine Forest (11-18)")
	assert(ns.RenamedGuideKey("Leveling/Alliance/Duskwood (20-25)", keys) == nil, "renomeado: outra zona")
end)
step("Grey", function()
	local lvl = _G.UnitLevel
	_G.UnitQuestTrivialLevelRange = function() return 3 end
	_G.UnitLevel = function() return 60 end
	ns.QuestState:RefreshGrey(60)
	assert(next(ns.greySkip) ~= nil, "cinza: nada saiu no 60")
	ns.Viewer:Refresh()
	_G.UnitLevel = function() return 5 end
	ns.QuestState:RefreshGrey(5)
	assert(next(ns.greySkip) == nil, "cinza: no 5 ainda tinha quest fora")
	_G.UnitLevel = lvl
	ns.QuestState:RefreshGrey(18)
	assert(ns:BestGuideForPlayer(), "escolha automática do guia")
end)
step("Menu", function() ns.UI.Menu(ns.Viewer:GetFrame(), { { "a", noop }, { "b", noop } }) end)
step("events", function()
	for _, ev in ipairs({ "QUEST_LOG_UPDATE", "BAG_UPDATE_DELAYED", "PLAYER_LEVEL_UP", "ZONE_CHANGED_NEW_AREA",
		"PLAYER_EQUIPMENT_CHANGED", "QUEST_ACCEPTED", "QUEST_REMOVED", "GET_ITEM_INFO_RECEIVED" }) do
		ns.fire(ev, 1)
	end
end)
-- os tickers (seta, distâncias, tempo, painel de viagem): alguns quadros
step("tickers", function()
	local upd = ns.eventFrame and ns.eventFrame:GetScript("OnUpdate")
	for _ = 1, 5 do if upd then upd(ns.eventFrame, 1.1) end end
end)
-- o menu da Central cabe acima do rodapé (Configurações e Relatório): nenhum item por baixo dele
step("menu da Central", function()
	local fr = _G.LodestarHub
	assert(fr and fr.navItems, "a Central montada")
	local fa = fr.footer._ptargs.BOTTOMLEFT
	local topoRodape = fr._h - fa[2] - fr.footer._h
	local vistos = 0
	for id, it in pairs(fr.navItems) do
		if it:IsShown() then
			local fundo = -it._ptargs.TOPLEFT[4] + it._h
			assert(fundo <= topoRodape, id .. ": o item até " .. fundo .. ", o rodapé no " .. topoRodape)
			vistos = vistos + 1
		end
	end
	assert(vistos >= 15, "os itens do menu (" .. vistos .. ")")
	-- Profissões entre Colecionáveis e Segredos (sem empate na ordem: a posição não depende do registro)
	local function y(id) return -fr.navItems[id]._ptargs.TOPLEFT[4] end
	assert(y("collections") < y("professions") and y("professions") < y("secrets"), "a ordem do menu: Profissões")
end)
io.write(("ok: interface montada no tema %s\n"):format(ns.UI.theme))
