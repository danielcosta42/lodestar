--=============================================================================
-- Lodestar — motor de guias livre e enxuto. Core: namespace, eventos, config.
--=============================================================================
local ADDON, ns = ...
_G.Lodestar = ns              -- alias global (único ponto de "branding" a renomear)
ns.name = ADDON

local GetAddOnMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
ns.version = GetAddOnMetadata and GetAddOnMetadata(ADDON, "Version") or "dev"
-- Em dev o token @project-version@ ainda não foi substituído pelo packager.
if type(ns.version) ~= "string" or ns.version:find("@") then ns.version = "dev" end

--------------------------------------------------------------------------------
-- Log
--------------------------------------------------------------------------------
local PREFIX = "|cff66ccff Lodestar|r "
function ns:Print(...)
	print(PREFIX .. table.concat({ tostringall(...) }, " "))
end
function ns:Printf(fmt, ...)
	print(PREFIX .. fmt:format(...))
end
function ns:Debug(...)
	if self.db and self.db.debug then
		print("|cff888888[Lodestar dbg]|r", ...)
	end
end

--------------------------------------------------------------------------------
-- Sistema de eventos: módulos chamam ns:On("EVENT", fn)
--------------------------------------------------------------------------------
local eventFrame = CreateFrame("Frame")
ns.eventFrame = eventFrame
local handlers = {}           -- [event] = { fn1, fn2, ... }

function ns:On(event, fn)
	if not handlers[event] then
		handlers[event] = {}
		-- ADDON_LOADED/PLAYER_LOGIN são disparados manualmente; resto registra na API
		if event ~= "_INIT" then
			pcall(eventFrame.RegisterEvent, eventFrame, event)
		end
	end
	table.insert(handlers[event], fn)
end

local function fire(event, ...)
	local list = handlers[event]
	if not list then return end
	for i = 1, #list do
		local ok, err = pcall(list[i], event, ...)
		if not ok then ns:Print("|cffff5555" .. ns.L.ERR_EVENT:format(event) .. "|r", err) end
	end
end
ns.fire = fire

eventFrame:SetScript("OnEvent", function(_, event, ...) fire(event, ...) end)

--------------------------------------------------------------------------------
-- Ticker leve (para atualizar a seta/waypoint sem custo)
--------------------------------------------------------------------------------
local tickers = {}            -- { {fn=, interval=, acc=}, ... }
function ns:Every(interval, fn)
	tickers[#tickers + 1] = { fn = fn, interval = interval, acc = 0 }
end
eventFrame:SetScript("OnUpdate", function(_, elapsed)
	for i = 1, #tickers do
		local t = tickers[i]
		t.acc = t.acc + elapsed
		if t.acc >= t.interval then
			t.acc = 0
			local ok, err = pcall(t.fn, t.interval)
			if not ok then ns:Debug("ticker erro:", err) end
		end
	end
end)

--------------------------------------------------------------------------------
-- Visibilidade global da UI: um guia carregado E o Viewer não-fechado. Fonte
-- única para TODOS os elementos (seta, XP, talentos, item, trilha, marcadores).
-- Fechar o guia (X) -> UI limpa; reabrir (minimapa/ /ls) restaura tudo.
--------------------------------------------------------------------------------
-- Dentro de masmorra/raide/campo de batalha a UI do guia sai sozinha (Instance.lua, ns.instanceHidden).
function ns:UIShown()
	return ns.currentGuide ~= nil and not ns.instanceHidden
		and not (ns.db and ns.db.viewer and ns.db.viewer.hidden)
end

-- Re-aplica a visibilidade de todos os HUDs de imediato (ao fechar/abrir).
function ns:RefreshHUDs()
	if ns.Waypoint then ns.Waypoint:Update() end
	if ns.XPHud then ns.XPHud:Update() end
	if ns.QuestItem then ns.QuestItem.Update() end
	if ns.TargetMarker then ns.TargetMarker:Rebuild() end
	-- trilha e pin do mapa se atualizam por ticker (somem em <0.3s)
end

--------------------------------------------------------------------------------
-- Saved variables + defaults
--------------------------------------------------------------------------------
local DB_DEFAULTS = {
	debug = false,
	arrow = { enabled = true, scale = 1, point = "CENTER", x = 0, y = 150, offset = 0 },
	viewer = { point = "RIGHT", x = -24, y = 0, width = 340, collapsed = false, hidden = false, scale = 1, alpha = 1 },
	toast = { point = "TOP", x = 0, y = -160 },
	toastsEnabled = true,
	minimap = { angle = 208, hide = false, rangeMult = 1 },
	autoAccept = true,
	autoTurnin = true,
	autoReward = false,   -- OPT-IN: auto-pega recompensa em quest de múltipla escolha
	                      -- (risco de item errado; guias curados com |reward já acertam)
	autoGossip = true,    -- seleciona a opção/quest certa no diálogo (gossip)
	autoSkip = true,      -- pula passo cujo NPC não oferece a quest (nunca trava)
	skipGrey = true,      -- quest cinza fora do diário sai do guia (issue #93)
	logAdvice = true,     -- aviso das quests do diário para abandonar (issue #144)
	repairGuild = true,   -- o reparo automático usa o dinheiro da guilda primeiro (issue #93)
	autoRepair = true,    -- repara tudo ao abrir o vendedor
	autoSell = true,      -- vende itens cinza (lixo) ao abrir o vendedor
	gearAdvisor = true,   -- avisa quando acha um upgrade de equipamento na bolsa
	xpHud = true,         -- painel de ritmo (XP/h, ETA, adiantado/atrasado)
	xpHudPos = {},        -- posição destacada do HUD (se arrastado)
	reportCard = true,    -- boletim de leveling (nota + card compartilhável)
	cardEvery = false,    -- boletim a cada nível (desligado: só nos marcos)
	cardAskGuild = true,  -- o boletim pergunta se manda no chat da guilda
	raceChat = false,     -- OPT-IN: marcos e liderança no chat da guilda (os próprios)
	raceToasts = true,    -- corrida: toast de ultrapassagem no placar da guilda
	race = {},            -- corrida: registros por realm (specs/corrida)
	raceOnlyLs = false,   -- corrida: Mais alto só com quem usa o Lodestar (filtro do painel)
	splits = { enabled = false, cmp = "pb", scale = 1 },   -- painel de splits (specs/splits)
	bestSeg = {},         -- splits: melhor tempo de cada nível, por classe
	ghost = {},           -- run de referência por classe (Ghost Racing)
	coords = true,        -- coordenadas do player no minimapa/mapa
	guideMap = true,      -- marca os pontos dos próximos passos no mapa-múndi
	spawnAreas = true,    -- áreas de nascimento do passo no mapa-múndi; o clique na seta vai à próxima (#121)
	mobWarning = true,    -- avisa ao mirar mob muito acima do nível
	eliteBuddy = false,   -- OPT-IN: parceiro de quest elite, avisa e é avisado na mesma quest de grupo (specs/parceiro)
	autoShareQuest = false,-- OPT-IN: compartilha a quest no grupo ao aceitar (evita spam)
	shareQuests = false,  -- OPT-IN: repassa o que colheu (só giver/ender/waypoint) a
	                      -- quem da família tem companion. Colher local não depende disto.
	customGuides = {},    -- guias importados (key -> {body, faction})
	seenIntro = false,    -- já viu a tela de boas-vindas?
	markTargets = true,   -- destacar NPCs/mobs-alvo (tooltip + nameplate)
	trail = true,         -- caminho de formiga (minimapa + mapa-múndi)
	questItem = true,     -- botão pra usar o item da missão do passo
	corpseRoute = true,   -- fantasma: rota (vermelha) até o corpo
	dangerWarn = true,    -- mapa de perigo: avisa ao entrar onde muitos morreram (specs/perigo)
	dangerShare = false,  -- OPT-IN: mapa de perigo, manda as próprias mortes (mapa e célula) pela família
	compass = { enabled = true, scale = 1, point = "TOP", x = 0, y = -14, locked = true },
	-- specs/revamp-polestar (issue #89)
	hideInInstance = true,-- a UI do guia sai em masmorra/raide/campo de batalha/arena e volta ao sair
	timerAlerts = true,   -- quest com tempo: aviso aos 5 min e a 1 min
	gearTips = true,      -- melhoria no tooltip do item e seta na escolha de recompensa
	autoFlight = false,   -- OPT-IN: no mestre de voo, voa para o destino da rota (Shift escolhe à mão)
	shopping = true,      -- as compras do guia na casa de leilões (#134)
	flightCard = true,    -- o cartão de voo do Lodestar em voo (#129)
	partyTell = true,     -- "[Quest] pronta para entregar" e cada objetivo no chat do grupo (#127: ligado; desliga se quiser)
	tomtomShim = false,   -- OPT-IN: sem o TomTom, /way e TomTom:AddWaypoint apontam a seta do Lodestar
	-- specs/lodestar-3 (issue #90)
	theme = "light",      -- "light" (padrão) | "dark"; trocar vale depois do /reload
	gear = { spec = {}, weights = {} },   -- Equipamento: spec escolhida e pesos editados, por classe
	dungeonDoors = {},    -- Masmorras: a entrada de cada uma, aprendida ao entrar (por instância)
	alts = {},            -- Legado: classe, nível e profissões de cada personagem da conta
	rewards = {},         -- recompensas de quest vistas no jogo (Equipamento)
	-- issue #92
	nearby = true,        -- Enquanto está aqui: objetivos dos próximos passos quando perto
	areaGoals = true,     -- Nesta área: objetivos do diário cuja área de nascimento tem o jogador dentro (#122)
	targetButton = true,  -- botão de alvo do passo
	markTarget = true,    -- o botão de alvo marca com ícone de raide
	npcNames = {},        -- nome de cada NPC do guia no idioma do cliente (aprendido ao ver)
	transitShare = true,  -- horário de barco e zepelim com a guilda e o grupo (mensagem escondida; #116)
	partySync = true,     -- contagem dos membros do grupo que usam o Lodestar (só o grupo, mensagem escondida)
	rareAlerts = true,    -- aviso de raro perto
	collectPins = true,   -- livros e pets raros que faltam no mapa e no minimapa, com aviso perto (issue #94)
}
local CHAR_DEFAULTS = {
	currentGuide = nil,        -- chave do guia ativo (aba em foco)
	currentStep = 1,           -- índice do step atual (espelho do guia ativo)
	openGuides = {},           -- guias abertos como abas (lista ordenada de chaves)
	steps = {},                -- [guideKey] = índice do step (progresso por guia)
	completedGoals = {},       -- ["guide\0step\0goal"] = true (progresso manual)
	deaths = 0,                -- mortes deste personagem
}

local function applyDefaults(target, defaults)
	for k, v in pairs(defaults) do
		if type(v) == "table" then
			if type(target[k]) ~= "table" then target[k] = {} end
			applyDefaults(target[k], v)
		elseif target[k] == nil then
			target[k] = v
		end
	end
	return target
end

ns:On("ADDON_LOADED", function(_, name)
	if name ~= ADDON then return end
	_G.LodestarDB = applyDefaults(_G.LodestarDB or {}, DB_DEFAULTS)
	_G.LodestarCharDB = applyDefaults(_G.LodestarCharDB or {}, CHAR_DEFAULTS)
	ns.db = _G.LodestarDB
	ns.char = _G.LodestarCharDB
	-- o tema vale antes de qualquer janela nascer (UI.lua muda a paleta no lugar)
	if ns.UI and ns.UI.ApplyTheme then ns.UI.ApplyTheme(ns.db.theme) end
	-- o raceChat nasceu ligado e o padrão ficou gravado em todo save: vira opt-in uma vez só
	if not ns.db.raceChatOptIn then ns.db.raceChat, ns.db.raceChatOptIn = false, true end
	-- o partyTell nasceu desligado e o padrão ficou gravado em todo save: vira ligado uma vez só (#127); desligar depois
	-- fica
	if not ns.db.partyTellOn then ns.db.partyTell, ns.db.partyTellOn = true, true end
	fire("_INIT")               -- módulos que dependem da config inicializam aqui
end)

ns:On("PLAYER_LOGIN", function()
	ns:Printf(ns.L.LOADED, ns.version)
	fire("_READY")              -- tudo pronto: guias registrados, player no mundo
end)

--------------------------------------------------------------------------------
-- Slash command
--------------------------------------------------------------------------------
-- Onde cada comando mora na interface: o /ls é só atalho. A checagem em
-- tools/travel-tests.lua falha se um `cmd == "..."` abaixo não estiver aqui.
ns.COMMAND_UI = {
	menu = "guia: livro", guides = "guia: livro", list = "guia: livro", load = "guia: livro",
	next = "guia: seta >", prev = "guia: seta <",
	config = "guia: engrenagem", options = "guia: engrenagem", settings = "guia: engrenagem",
	travel = "guia: bússola", viagem = "guia: bússola", way = "Viagem: coordenada / Limpar",
	near = "Viagem: Mais perto", train = "Viagem: Treinador da classe", prof = "Viagem: Treinador de profissão",
	reset = "guia: ⋯", rescan = "guia: ⋯", export = "guia: ⋯", import = "guia: ⋯",
	record = "guia: ⋯", scan = "guia: ⋯",
	party = "guia: estrela", squad = "guia: estrela", corrida = "guia: estrela", race = "guia: estrela",
	splits = "Config. Aparência", jornada = "Config. Painéis", retro = "Config. Painéis",
	gather = "Config. Painéis", coleta = "Config. Painéis",
	check = "Config. Painéis", consume = "Config. Painéis", raidprep = "Config. Painéis",
	card = "Config. Painéis", intro = "Config. Painéis", item = "Config. Geral",
	mark = "Config. Aparência", trail = "Config. Aparência", xp = "Config. Aparência",
	coords = "Config. Aparência",
	debug = "Config. Avançado", tdebug = "Config. Avançado",
	passagem = "Config. Ferramentas: Gravar passagem", passage = "Config. Ferramentas: Gravar passagem",
	calibrate = "Config. Avançado",
	diario = "guia: ⋯", tidy = "guia: ⋯", questlog = "guia: ⋯",
	report = "guia: ⋯", bug = "guia: ⋯",
}

SLASH_LODESTAR1 = "/lodestar"
SLASH_LODESTAR2 = "/ls"
SlashCmdList.LODESTAR = function(msg)
	msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local cmd, rest = msg:match("^(%S+)%s*(.*)$")
	cmd = cmd and cmd:lower() or ""

	if cmd == "debug" then
		ns.db.debug = not ns.db.debug
		ns:Print("debug:", ns.db.debug and "ON" or "OFF")
	elseif cmd == "list" then
		ns:Print(ns.L.LIST_HEADER)
		local keys = {}
		for key in pairs(ns.guides or {}) do keys[#keys + 1] = key end
		table.sort(keys)
		for _, key in ipairs(keys) do print("  " .. key) end
	elseif cmd == "load" and rest ~= "" then
		local key = ns:ResolveGuideKey(rest)
		if key then ns.char.manualPick = key; ns:LoadGuide(key) else ns:Printf(ns.L.NO_MATCH, rest) end
	elseif cmd == "next" then
		ns:AdvanceStep()
	elseif cmd == "prev" then
		ns:AdvanceStep(-1)
	elseif cmd == "rescan" then          -- "check" é o checklist de consumíveis (abaixo)
		if ns.currentGuide then
			ns:CheckProgress()
			ns:Printf(ns.L.RESCAN_AT, ns.char.currentStep, #ns.currentGuide.steps)
		end
	elseif cmd == "scan" then
		local S = ns.Scan
		if not S then return end
		if rest == "stop" then S:Stop()
		elseif rest == "status" then S:Status()
		elseif rest == "clear" then S:Clear()
		else S:Start() end
	elseif cmd == "reset" then
		ns.char.currentStep = 1
		if ns.currentGuide then ns.char.steps[ns.currentGuide.key] = 1 end
		wipe(ns.char.completedGoals)
		ns.char.dropped, ns.char.hold = nil, nil
		ns.char.skipped, ns.char.lastSkip, ns.char.abandoned = nil, nil, nil
		ns:Print(ns.L.PROGRESS_RESET)
		if ns.Viewer then ns.Viewer:Refresh() end
	elseif cmd == "menu" or cmd == "guides" then
		if ns.GuideMenu then ns.GuideMenu:Toggle() end
	elseif cmd == "config" or cmd == "options" or cmd == "settings" then
		if ns.Settings then ns.Settings:Toggle() end
	elseif cmd == "jornada" or cmd == "retro" then
		if ns.Retro then ns.Retro:Show() end
	elseif cmd == "splits" then
		if ns.Splits then ns.Splits:Toggle() end
	elseif cmd == "party" or cmd == "squad" or cmd == "corrida" or cmd == "race" then
		if ns.RacePanel then ns.RacePanel:Toggle() end
	elseif cmd == "gather" or cmd == "coleta" then
		if ns.Gather then ns.Gather:Open(rest) end
	elseif cmd == "check" or cmd == "consume" or cmd == "raidprep" then
		if ns.Consumables then ns.Consumables:Toggle() end
	elseif cmd == "mark" then
		ns.db.markTargets = not ns.db.markTargets
		ns:Print(ns.L.MARK_TARGETS, ns.db.markTargets and ns.L.ON or ns.L.OFF)
		if not ns.db.markTargets and ns.TargetMarker then ns.TargetMarker:RefreshPlates() end
	elseif cmd == "trail" then
		ns.db.trail = not ns.db.trail
		ns:Print(ns.L.ANT_TRAIL, ns.db.trail and ns.L.ON or ns.L.OFF)
	elseif cmd == "item" then
		ns.db.questItem = not ns.db.questItem
		ns:Print(ns.L.QUEST_ITEM, ns.db.questItem and ns.L.ON or ns.L.OFF)
		if ns.QuestItem then ns.QuestItem.Update() end
	elseif cmd == "xp" then
		ns.db.xpHud = not ns.db.xpHud
		ns:Print(ns.L.XP_HUD, ns.db.xpHud and ns.L.ON or ns.L.OFF)
		if ns.XPHud then ns.XPHud:Update() end
	elseif cmd == "coords" then
		ns.db.coords = not ns.db.coords
		ns:Print(ns.L.COORDS, ns.db.coords and ns.L.ON or ns.L.OFF)
		if ns.Coords then ns.Coords.Update() end
	elseif cmd == "card" then
		if ns.ReportCard then ns.ReportCard:Show(UnitLevel("player") or 1) end
	elseif cmd == "way" and (rest == "off" or rest == "clear") then
		if ns.Waypoint then ns.Waypoint:ClearAll() end             -- o destino manual e as paradas (#117)
		ns:Print(ns.L.DEST_CLEARED)
	elseif cmd == "way" then
		local ok, said
		if ns.Waypoint then ok, said = ns.Waypoint:Way(rest) end
		if not (ok or said) then ns:Print(ns.L.WAY_USAGE) end         -- zona que não se conhece: o Way já disse
	elseif cmd == "travel" or cmd == "viagem" then
		if ns.TravelPanel then ns.TravelPanel:Toggle() end
	elseif cmd == "export" then
		if ns.Share then ns.Share:ShowExport(rest ~= "" and rest or nil) end
	elseif cmd == "import" then
		if ns.Share then ns.Share:ShowImport() end
	elseif cmd == "record" then
		if ns.Recorder then ns.Recorder:Toggle() end
	elseif cmd == "intro" then
		if ns.Intro then ns.Intro:Show() end
	elseif cmd == "diario" or cmd == "tidy" or cmd == "questlog" then
		if ns.QuestLogTidy then ns.QuestLogTidy:Toggle() end
	elseif cmd == "report" or cmd == "bug" then
		if ns.Report then ns.Report:Show() end
	elseif cmd == "passagem" or cmd == "passage" then
		if ns.Passages then ns.Passages:Command(rest) end
	elseif cmd == "tdebug" then
		if ns.Trail and ns.Trail.Debug then ns.Trail.Debug() end
	elseif cmd == "train" then
		if rest == "off" then
			if ns.Waypoint then ns.Waypoint:ClearCustom() end
			if ns.Destinations then ns.Destinations:ClearStops("classtrainer") end   -- a parada do treinador (#117)
			ns:Print(ns.L.TRAIN_CANCEL)
		elseif ns.Services then
			ns.Services:GoTo("classtrainer")
		end
	elseif cmd == "near" then
		local word, arg = rest:match("^(%S*)%s*(.*)$")
		local kind = ns.Services and ns.Services.KindFromText(word)
		if kind == "proftrainer" then               -- "near prof mining"
			if ns.Milestones then ns.Milestones:GotoProfTrainer(arg) end
		elseif kind then
			ns.Services:GoTo(kind)
		elseif rest ~= "" and ns.Milestones then   -- só o nome: "near mining"
			ns.Milestones:GotoProfTrainer(rest)
		else
			ns:Print(ns.L.NEAR_USAGE)
		end
	elseif cmd == "prof" then
		if ns.Milestones then ns.Milestones:GotoProfTrainer(rest) end
	elseif cmd == "calibrate" and rest ~= "" then
		local v = tonumber(rest)
		if v then ns.db.minimap.rangeMult = v; ns:Printf(ns.L.MM_RANGE, v) end
	else
		-- sem guia carregado abre o navegador; com guia, alterna a janela
		if not ns.currentGuide and ns.GuideMenu then
			ns.GuideMenu:Toggle()
		elseif ns.Viewer then
			ns.Viewer:Toggle()
		end
	end
end

-- Registra os eventos base logo de cara.
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
