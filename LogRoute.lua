--=============================================================================
-- LogRoute — a rota do diário (issue #144, specs/rota-diario): as quests do diário fora da rota do guia (e as
-- concluídas que nenhum passo à frente entrega) em três listas — vale fazer, abandonar (cinza, falhou, grupo, não
-- compensa) e sem dados — e a melhor ordem para fazer as que valem, que vira um guia dinâmico (aba "Quests do
-- diário") e volta ao guia de antes no fim.
--
-- No topo, o núcleo puro (testado fora do jogo, tools/logroute-tests.lua); abaixo, o jogo.
--
--   LR.ObjSecs(kind, left)                      -> s para fazer um objetivo (o que falta dele)
--   LR.Travel(a, b, speed)                      -> s de viagem entre dois pontos de mundo { c, x, y } (estimativa)
--   LR.Cost(start, finish, order, travel)       -> s da rota: viagem + o tempo de cada ponto (+ a volta)
--   LR.Tour(start, finish, nodes, travel, passes) -> a ordem (objetivo antes da entrega da mesma quest), s
--   LR.Classify(q)                              -> "grey" | "failed" | "group" | "nodata" | nil
--   LR.Split(quests)                            -> keep, drop = { { q, why } }, nodata (só a classificação)
--   LR.Plan(quests, start, finish, travel, ref) -> { order, total, extra (o que a rota soma à ida direta), keep,
--                                                  drop = { { q, why, secs } }, nodata, noPos (sem `start`) }
--   LR.Body(order)                              -> o texto do guia dinâmico
--   LR.RefRate(level, xpMax, measured)          -> XP/s de referência
--   LR.XPGuess(level, objetivos)                -> XP estimada de quest sem a do jogo
--
-- quest = { id, title, level, xp, grey, failed, group, nodata, objs = { { obj, kind ("c"|"i"|"o"), sid, text,
-- count, left, zone, x, y, w } }, ender = { zone, x, y, w } }; nó = { q, o (objetivo) | ender = true, w, secs }.
--=============================================================================
local ADDON, ns = ...
local LR = {}
ns.LogRoute = LR

LR.KEY = "Diario/Quest Log"          -- a aba mostra L.LOGR_GUIDE
LR.MIN_FRAC = 0.6            -- a quest vale com XP/s do desvio de pelo menos isso do ritmo de referência
LR.ARRIVE = 30               -- s para chegar e achar o primeiro do objetivo
LR.PER = { c = 25, i = 35, o = 15 }   -- s por mob, item, objeto que falta
LR.UNKNOWN = 90              -- s de objetivo sem conta
LR.FLIGHT_OVER, LR.FLIGHT_SPEED = 90, 30    -- voo: s de ida e volta do mestre de voo, jd/s
LR.OTHER_CONT = 900          -- s para outro continente
LR.MIN_SECS = 30             -- o desvio mínimo de uma quest (a entrega no caminho não vale de graça infinita)
LR.PASSES = 6                -- voltas da melhora da ordem

local sqrt, floor, max, min = math.sqrt, math.floor, math.max, math.min

function LR.ObjSecs(kind, left)
	local per = LR.PER[kind]
	if not (per and left) then return LR.ARRIVE + LR.UNKNOWN end
	return LR.ARRIVE + per * max(0, left)
end

function LR.Travel(a, b, speed)
	if not (a and b) then return 0 end
	if a.c ~= b.c then return LR.OTHER_CONT end
	local dx, dy = a.x - b.x, a.y - b.y
	local d = sqrt(dx * dx + dy * dy)
	return min(d / (speed or 7), LR.FLIGHT_OVER + d / LR.FLIGHT_SPEED)
end

-- a aresta até `b` (sem `b`, a rota não tem volta: 0)
local function edge(travel, a, b)
	if not b then return 0 end
	return travel(a, b)
end

function LR.Cost(start, finish, order, travel)
	local t, cur = 0, start
	for _, n in ipairs(order) do
		t = t + travel(cur, n.w) + (n.secs or 0)
		cur = n.w
	end
	return t + edge(travel, cur, finish)
end

-- A ordem de menor tempo, gulosa pelo mais perto (a entrega só depois dos objetivos da quest), melhorada movendo um
-- ponto de cada vez para o lugar onde ele custa menos, enquanto a soma cair.
function LR.Tour(start, finish, nodes, travel, passes)
	local pend = {}
	for _, n in ipairs(nodes) do if not n.ender then pend[n.q] = (pend[n.q] or 0) + 1 end end
	local order, used, cur = {}, {}, start
	for _ = 1, #nodes do
		local best, bc
		for i, n in ipairs(nodes) do
			if not used[i] and (not n.ender or (pend[n.q] or 0) == 0) then
				local c = travel(cur, n.w)
				if not bc or c < bc then best, bc = i, c end
			end
		end
		if not best then break end
		used[best] = true
		local n = nodes[best]
		order[#order + 1] = n
		cur = n.w
		if not n.ender then pend[n.q] = pend[n.q] - 1 end
	end
	local N = #order
	local function at(list, i) return list[i] and list[i].w end
	for _ = 1, passes or LR.PASSES do
		local melhorou = false
		for i = 1, N do
			local n = order[i]
			local prev = i > 1 and order[i - 1].w or start
			local nxt = at(order, i + 1) or finish
			local ganho = travel(prev, n.w) + edge(travel, n.w, nxt) - edge(travel, prev, nxt)
			local rest = {}
			for j = 1, N do if j ~= i then rest[#rest + 1] = order[j] end end
			-- onde ele pode entrar: a entrega depois do último objetivo; o objetivo antes da entrega
			local lo, hi = 1, N
			for j, m in ipairs(rest) do
				if m.q == n.q then
					if n.ender and not m.ender then lo = max(lo, j + 1) end
					if not n.ender and m.ender then hi = min(hi, j) end
				end
			end
			local bestK, bestC
			for k = lo, hi do
				local p = k > 1 and rest[k - 1].w or start
				local q = at(rest, k) or finish
				local c = travel(p, n.w) + edge(travel, n.w, q) - edge(travel, p, q)
				if not bestC or c < bestC then bestK, bestC = k, c end
			end
			if bestK and bestC < ganho - 0.5 then
				table.insert(rest, bestK, n)
				order = rest
				melhorou = true
			end
		end
		if not melhorou then break end
	end
	return order, LR.Cost(start, finish, order, travel)
end

function LR.Classify(q)
	if q.grey then return "grey" end
	if q.failed then return "failed" end
	if q.group then return "group" end
	if q.nodata then return "nodata" end
	return nil
end

local function nodesOf(list)
	local out = {}
	for _, q in ipairs(list) do
		for _, o in ipairs(q.objs or {}) do
			out[#out + 1] = { q = q, o = o, w = o.w, secs = LR.ObjSecs(o.kind, o.left) }
		end
		out[#out + 1] = { q = q, ender = true, w = q.ender.w, secs = 0 }
	end
	return out
end

function LR.Split(quests)
	local keep, drop, nodata = {}, {}, {}
	for _, q in ipairs(quests) do
		local why = LR.Classify(q)
		if why == "nodata" then
			nodata[#nodata + 1] = q
		elseif why then
			drop[#drop + 1] = { q = q, why = why }
		else
			keep[#keep + 1] = q
		end
	end
	return keep, drop, nodata
end

-- As que valem, na melhor ordem; a de menor XP/s abaixo de `ref`·MIN_FRAC sai e a rota se refaz, até não sobrar
-- nenhuma abaixo. `ref` = XP/s de referência. O corte refaz só a gulosa (a melhora vai uma vez, no fim). Sem
-- `start` (sem a posição do jogador: masmorra, tela de carregamento), só a classificação.
function LR.Plan(quests, start, finish, travel, ref)
	local keep, drop, nodata = LR.Split(quests)
	if not start then
		return { order = {}, total = 0, extra = 0, keep = keep, drop = drop, nodata = nodata, noPos = true }
	end
	local limite = (ref or 0) * LR.MIN_FRAC
	local order, total
	while true do
		order, total = LR.Tour(start, finish, nodesOf(keep), travel, 0)
		local pior, piorR, piorS
		for i, q in ipairs(keep) do
			local sem = {}
			for _, n in ipairs(order) do if n.q ~= q then sem[#sem + 1] = n end end
			local secs = max(LR.MIN_SECS, total - LR.Cost(start, finish, sem, travel))
			q.secs = secs
			local r = (q.xp or 0) / secs
			if r < limite and (not piorR or r < piorR) then pior, piorR, piorS = i, r, secs end
		end
		if not pior then break end
		drop[#drop + 1] = { q = keep[pior], why = "low", secs = piorS }
		table.remove(keep, pior)
	end
	order, total = LR.Tour(start, finish, nodesOf(keep), travel)
	for _, q in ipairs(keep) do                  -- o tempo de cada uma na ordem final
		local sem = {}
		for _, n in ipairs(order) do if n.q ~= q then sem[#sem + 1] = n end end
		q.secs = max(LR.MIN_SECS, total - LR.Cost(start, finish, sem, travel))
	end
	-- as que valem na ordem em que a rota as entrega
	local pos = {}
	for i, n in ipairs(order) do if n.ender then pos[n.q] = i end end
	table.sort(keep, function(a, b) return (pos[a] or 0) < (pos[b] or 0) end)
	return { order = order, total = total, extra = max(0, total - LR.Cost(start, finish, {}, travel)), keep = keep,
		drop = drop, nodata = nodata }
end

local function clean(s) return (tostring(s or ""):gsub("[#|\r\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")) end
local VERB = { c = "kill", i = "collect", o = "click" }

function LR.Body(order)
	local out = {}
	for _, n in ipairs(order) do
		local q = n.q
		out[#out + 1] = "step"
		if n.ender then
			out[#out + 1] = ("  turnin %s##%d |goto %s %.2f,%.2f"):format(clean(q.title), q.id, q.ender.zone, q.ender.x,
				q.ender.y)
		else
			local o = n.o
			local verb = VERB[o.kind] or "get"
			local count = (verb == "kill" or verb == "collect") and (o.count or 0) > 1 and (o.count .. " ") or ""
			local id = o.sid and ("##" .. o.sid) or ""
			out[#out + 1] = ("  %s %s%s%s |q %d/%d |goto %s %.2f,%.2f"):format(verb, count, clean(o.text), id, q.id,
				o.obj, o.zone, o.x, o.y)
		end
	end
	return table.concat(out, "\n")
end

function LR.RefRate(level, xpMax, measured)
	if measured and measured > 0 then return measured / 3600 end
	return (xpMax or 0) / ((0.25 + 0.04 * (level or 1)) * 3600)
end

function LR.XPGuess(level, objetivos)
	local xp = floor(20 * (level or 1) ^ 1.5 + 60)
	return objetivos and xp * 2 or xp
end

--------------------------------------------------------------------------------
-- No jogo
--------------------------------------------------------------------------------
if not ns.On then return end

local L = ns.L
local QL = C_QuestLog or {}
local TAG_GRUPO = { [1] = true, [41] = true, [62] = true, [81] = true, [85] = true, [88] = true, [89] = true }

local function world(zone, x, y) return ns.Travel and ns.Travel.World(zone, x, y) end

-- quest de grupo: grupo sugerido acima de 1, elite, masmorra, raide, PvP
local function grupo(e)
	if (tonumber(e.group) or 0) > 1 then return true end
	if QL.GetQuestTagInfo then
		local ok, t = pcall(QL.GetQuestTagInfo, e.id)
		if ok and type(t) == "table" and (t.isElite or TAG_GRUPO[t.tagID]) then return true end
	end
	return false
end

-- a XP do jogo (0 no nível máximo, ou cinza demais); a estimativa só sem a função
local function xpOf(e, objetivos)
	if type(GetQuestLogRewardXP) == "function" then
		local ok, xp = pcall(GetQuestLogRewardXP, e.id)
		if ok and type(xp) == "number" then return xp end
	end
	local lvl = e.level or (ns.questLevel and ns.questLevel[e.id])
	return LR.XPGuess(lvl or UnitLevel("player"), objetivos)
end

-- a área do objetivo: no continente do jogador, se houver; dela, a de mais pontos
local function melhorArea(o, from)
	local best, bw, bc
	for _, a in ipairs(o.areas or {}) do
		local w = a.zone and world(a.zone, a.x, a.y)
		if w then
			local c = from and w.c == from.c
			if not best or (c and not bc) or (c == bc and (a.n or 0) > (best.n or 0)) then best, bw, bc = a, w, c end
		end
	end
	return best, bw
end

-- a entrega mais perto dos objetivos (do jogador, sem eles)
local function entrega(id, perto)
	local raw = ns.questEnd and ns.questEnd[id]
	if not raw then return nil end
	local best, bd
	for i = 1, #raw - 2, 3 do
		local zone = ns.questEndZones and ns.questEndZones[raw[i]]
		local w = zone and world(zone, raw[i + 1], raw[i + 2])
		if w then
			local d = perto and perto.c == w.c and ((w.x - perto.x) ^ 2 + (w.y - perto.y) ^ 2) or math.huge
			if not best or d < bd then best, bd = { zone = zone, x = raw[i + 1], y = raw[i + 2], w = w }, d end
		end
	end
	return best
end

-- uma candidata do Arrumar o diário -> a quest do núcleo
local function questOf(e, complete, plvl, from)
	local QS, SA, AG = ns.QuestState, ns.SpawnAreas, ns.AreaGoals
	local q = { id = e.id, title = e.title or (QS and QS.Title(e.id)) or tostring(e.id), level = e.level, objs = {} }
	-- a concluída só falta entregar: cinza ou de grupo, o difícil já foi; quem decide é o valor
	q.grey = not complete and QS and QS.IsGreyQuest(e.id, plvl) or false
	q.failed = QS and QS.IsFailed(e.id) or false
	q.group = not complete and grupo(e) or false
	local objs = not complete and QS and QS.Objectives(e.id) or nil
	q.xp = xpOf(e, objs and #objs > 0)
	if objs then
		local entry = SA and SA.For(e.id)
		local inv = {}
		if entry and AG then
			for k, j in pairs(AG.LogIndex(entry, objs, AG.NameOf)) do inv[j] = k end
		end
		local affix = AG and AG.Affix and AG.Affix()
		for j, o in ipairs(objs) do
			if not o.finished then
				local d = inv[j] and entry[inv[j]]
				local a, w
				if d then a, w = melhorArea(d, from) end
				if not a then
					q.nodata = true
				else
					local need = tonumber(o.numRequired)
					q.objs[#q.objs + 1] = { obj = j, kind = d.kind, sid = d.id,
						text = AG.Name(o.text, o.type == "monster", affix), count = need,
						left = need and math.max(0, need - (tonumber(o.numFulfilled) or 0)) or nil,
						zone = a.zone, x = a.x, y = a.y, w = w }
				end
			end
		end
	end
	local perto = q.objs[1] and q.objs[1].w or from
	q.ender = entrega(e.id, perto)
	if not q.ender then q.nodata = true end
	return q
end

-- o ponto do passo de agora do guia (o do guia de antes, com a aba do diário aberta): a volta da rota
local function volta()
	local g = ns.currentGuide
	local step
	if g and g.key == LR.KEY then
		local prev = g.meta and g.meta.next and ns.guides[g.meta.next]
		local steps = prev and ns.ensureParsed(prev)
		step = steps and steps[ns.char.steps[prev.key] or 1]
	else
		step = ns:GetStep()
	end
	for _, goal in ipairs(step and step.goals or {}) do
		local gt = goal.goto_
		if gt and gt.zone and gt.x and gt.x >= 0 then
			local w = world(gt.zone, gt.x, gt.y)
			if w then return w end
		end
	end
	return nil
end

-- As três listas e a rota (LR.Plan); sem a posição do jogador, só as listas (noPos)
function LR:Analyze()
	local T = ns.Travel
	local from = T and T.PlayerWorld()
	if not ns.QuestLogTidy then return nil end
	local unused, finished = ns.QuestLogTidy:Lists()
	local plvl = UnitLevel("player")
	local quests = {}
	for _, e in ipairs(unused) do quests[#quests + 1] = questOf(e, false, plvl, from) end
	for _, e in ipairs(finished) do quests[#quests + 1] = questOf(e, true, plvl, from) end
	local speed = T.Speed and T:Speed() or 7
	local ref = 0                                -- no nível máximo, XP não decide
	if plvl < (ns.Client and ns.Client.maxLevel or 60) then
		ref = LR.RefRate(plvl, UnitXPMax("player"), ns.XPHud and ns.XPHud.SessionRate and ns.XPHud.SessionRate())
	end
	return LR.Plan(quests, from, from and volta(), function(a, b) return LR.Travel(a, b, speed) end, ref)
end

-- o guia dinâmico (de novo no /reload: o texto fica no personagem)
local function registrar(r)
	ns:RegisterGuide(LR.KEY, { faction = r.faction, next = r.next, author = "Lodestar", dynamic = true }, r.body)
end

-- Fazer a rota: a aba "Quests do diário" com a ordem de agora; no fim, volta ao guia de antes
function LR:Start()
	local plan = self:Analyze()
	if plan and plan.noPos then
		ns:Print(L.LOGR_NOPOS)
		return false
	end
	if not (plan and #plan.order > 0) then
		ns:Print(L.LOGR_NONE)
		return false
	end
	local g = ns.currentGuide
	local prev = g and g.key
	if prev == LR.KEY then prev = g.meta and g.meta.next end
	ns.char.logRoute = { body = LR.Body(plan.order), next = prev, faction = UnitFactionGroup("player") }
	registrar(ns.char.logRoute)
	-- rota nova: sem o passo e as marcas da de antes (o LoadGuide guarda o passo da aba que sai: a do diário, no 1)
	if g and g.key == LR.KEY then ns.char.currentStep = 1 end
	ns.char.steps[LR.KEY] = nil
	local pre = LR.KEY .. "\0"
	for k in pairs(ns.char.completedGoals or {}) do
		if type(k) == "string" and k:sub(1, #pre) == pre then ns.char.completedGoals[k] = nil end
	end
	ns:LoadGuide(LR.KEY, false, true)
	if not (ns.currentGuide and ns.currentGuide.key == LR.KEY) then return false end    -- o guia não abriu
	ns:Print(L.LOGR_STARTED:format(#plan.keep, math.max(1, math.floor(plan.extra / 60 + 0.5))))
	return true
end

ns:On("_INIT", function()
	local r = ns.char and ns.char.logRoute
	if r and r.body then registrar(r) end
end)

-- O aviso: quests para abandonar, quando a lista muda (no login e ao subir de nível)
local function avisar()
	if not (ns.db and ns.db.logAdvice ~= false and ns.char) then return end
	local plan = LR:Analyze()
	if not plan or plan.noPos or #plan.drop == 0 then return end      -- sem posição, a lista não tem o "não compensa"
	local ids = {}
	for _, d in ipairs(plan.drop) do ids[#ids + 1] = d.q.id end
	table.sort(ids)
	local sig = table.concat(ids, ",")
	if sig == ns.char.logAdviceSig then return end
	ns.char.logAdviceSig = sig
	if ns.Toast then
		ns.Toast:Show({ title = L.LOGR_TOAST_T, text = L.LOGR_TOAST:format(#plan.drop), color = ns.UI.COL.tip,
			hold = 8, onClick = function() if ns.QuestLogTidy then ns.QuestLogTidy:Show() end end })
	end
end
LR.Advise = avisar
ns:On("_READY", function() C_Timer.After(20, avisar) end)
ns:On("PLAYER_LEVEL_UP", function() C_Timer.After(3, avisar) end)
