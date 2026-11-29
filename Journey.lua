--=============================================================================
-- Journey — o caminho mais rápido até um ponto: a pé, voo, barco, zepelim, bonde,
-- pedra de lar e teleporte. Puro: recebe o contexto do personagem (voos conhecidos,
-- velocidade, pedra) e devolve as pernas; quem lê o jogo é o Travel.
--
--   local route = ns.Journey.Plan(from, to, ctx)
--   from/to: { c = continente, x = norte, y = oeste } (coordenada de mundo)
--   ctx: { data = ns.travel, fac = "A"|"H", known = {[nó]=true}, speed = jd/s,
--          hearth = { c, x, y, wait = s, spell = Retorno Astral | nil, gasto = s } | nil,
--          teleports = { { c, x, y, cast, label, spell | item, wait, gasto } },
--          now = hora do servidor, sched = { [id do transporte] = horário aprendido (Schedule) } }
--          desvios = { { a, b, f } }: a pé de a a b custa f vezes a reta (o caminho pelo terreno, #125) }
--   route: { s = total, legs = { { k, a, b, s, name, p, discover, ship } } } ou nil
--   Perna de barco/zepelim: sid, stop (parada de saída), dock (s atracado), ride (travessia)
--   e, com horário, dep = hora da saída que a rota pega.
--=============================================================================
local ADDON, ns = ...
local J = {}
ns.Journey = J

local FLIGHT_OVERHEAD = 10     -- falar com o mestre de voo e decolar
local DESVIO_RAIO = 150        -- jd: o desvio a pé medido vale para quem sai até aqui do começo dele (#125)
local HEARTH_CAST = 10
-- pedra e teleporte gastam recarga ou reagente: só valem se pouparem isto (s) a mais
local GASTO = 300

local function dist(a, b)
	local dx, dy = a.x - b.x, a.y - b.y
	return math.sqrt(dx * dx + dy * dy)
end

-- traçado do barco entre duas paradas (o laço é cíclico; vai do ponto mais perto de uma
-- ao mais perto da outra, no sentido da viagem)
local function shipSlice(p, a, b)
	local n = #p / 3
	local function nearest(q)
		local best, bi = math.huge, 1
		for i = 1, n do
			local c, x, y = p[i * 3], p[i * 3 - 2], p[i * 3 - 1]
			if c == q.c then
				local d = (x - q.x) ^ 2 + (y - q.y) ^ 2
				if d < best then best, bi = d, i end
			end
		end
		return bi
	end
	local i, j, out = nearest(a), nearest(b), {}
	local k = i
	repeat
		out[#out + 1] = p[k * 3 - 2]; out[#out + 1] = p[k * 3 - 1]; out[#out + 1] = p[k * 3]
		if k == j then break end
		k = k % n + 1
	until #out > #p
	return out
end

function J.Plan(from, to, ctx)
	local data, fac, known = ctx.data, ctx.fac, ctx.known or {}
	local speed = ctx.speed or 7
	local nodes = {}                          -- { pt = {c,x,y}, kind, id, ... }
	local function add(pt, kind, extra)
		local n = { pt = pt, kind = kind }
		for k, v in pairs(extra or {}) do n[k] = v end
		nodes[#nodes + 1] = n
		return #nodes
	end
	local START = add(from, "start")
	local GOAL = add(to, "goal")
	local fmIndex = {}
	for id, v in pairs(data.nodes or {}) do
		if v.f:find(fac, 1, true) then
			fmIndex[id] = add({ c = v.c, x = v.x, y = v.y }, "fm", { id = id, name = v.n })
		end
	end
	local special = {}                        -- arestas que não são a pé: [i] = { {j, s, leg} }
	local function link(i, j, s, leg, fn)          -- fn(chegada no nó) -> custo, saída: aresta que depende da hora
		special[i] = special[i] or {}
		table.insert(special[i], { j = j, s = s, leg = leg, fn = fn })
	end
	for a, dests in pairs(data.flights or {}) do
		local ia = fmIndex[a]
		for b, f in pairs(dests) do
			local ib = fmIndex[b]
			if ia and ib and known[b] then         -- só voa PARA voo conhecido
				link(ia, ib, f.s + FLIGHT_OVERHEAD, { k = "flight", name = nodes[ib].name, to = b, from = a, p = f.p,
					discover = not known[a] and a or nil })
			end
		end
	end
	for _, ship in ipairs(data.ships or {}) do
		local idx = {}
		for k, st in ipairs(ship.stops) do idx[k] = add({ c = st.c, x = st.x, y = st.y }, "dock") end
		-- o trajeto é um laço: parada k -> k+1 (no barco de duas paradas, ida e volta); ir
		-- "para trás" num laço de três é seguir as próximas, e a espera conta de novo
		local m = #ship.stops
		local function ok(st) return not st.f or st.f:find(fac, 1, true) end   -- cais da outra facção: guardas
		local h = ship.id and ctx.sched and ctx.sched[ship.id]
		local SC = h and ctx.now and ns.Schedule
		for k = 1, m do
			local nxt = k % m + 1
			if ok(ship.stops[k]) and ok(ship.stops[nxt]) then
				local ride = h and h.ride and h.ride[k] or ship.s[k] or 0
				local leg = { k = "ship", ship = ship.k, name = ship.stops[nxt].n, sid = ship.id, stop = k,
					dock = ship.d and ship.d[k] or 0, ride = ride,
					p = shipSlice(ship.p, ship.stops[k], ship.stops[nxt]) }
				if SC then
					-- horário conhecido: espera até a próxima saída na hora em que se chega ao cais
					-- (esperar nunca faz chegar antes: o Dijkstra segue valendo)
					link(idx[k], idx[nxt], nil, leg, function(at)
						local dep = SC.NextDeparture(ship, k, ctx.now + at, h)
						if not dep then return ship.w + ride end       -- horário vencido: como quem não tem
						return dep - (ctx.now + at) + ride, dep
					end)
				else
					link(idx[k], idx[nxt], ship.w + (ship.s[k] or 0), leg)
				end
			end
		end
	end
	if data.tram then
		local a = add(data.tram.a, "tram")
		local b = add(data.tram.b, "tram")
		link(a, b, data.tram.s, { k = "tram" })
		link(b, a, data.tram.s, { k = "tram" })
	end
	-- o gasto é por fonte (#138): a recarga ou o reagente que se perde — a pedra (1 h) custa mais que o Astral Recall
	if ctx.hearth then
		local h = add({ c = ctx.hearth.c, x = ctx.hearth.x, y = ctx.hearth.y }, "hearth")
		local g = ctx.hearth.gasto or GASTO
		link(START, h, HEARTH_CAST + (ctx.hearth.wait or 0) + g, { k = "hearth", spell = ctx.hearth.spell, gasto = g })
	end
	for _, t in ipairs(ctx.teleports or {}) do
		local h = add({ c = t.c, x = t.x, y = t.y }, "teleport")
		local g = t.gasto or GASTO
		link(START, h, (t.cast or 10) + (t.wait or 0) + g,
			{ k = "teleport", name = t.label, spell = t.spell, item = t.item, gasto = g })
	end

	-- a pé: a reta, ou f vezes ela onde o caminho pelo terreno já mostrou o desvio (penhasco, serra: #125). Vale para
	-- quem sai perto do começo medido rumo ao mesmo fim: até DESVIO_RAIO (o pouso do grifo fica uns jd ao lado do
	-- mestre de voo; o cais ao lado dele) ou 15% da reta medida, o que for maior
	local desvios = ctx.desvios or {}
	local function aPe(pa, pb)
		return dist(pa, pb) * (J.DesvioDe(desvios, pa, pb) or 1)
	end

	-- Dijkstra O(n²): ~120 nós, a pé entre todo par do mesmo continente. Cada nó tem dois estados: chegou a pé
	-- (n + i) ou não (i). A pé emendado em a pé nunca encurta pela reta (a direta é menor ou igual): só serviria para
	-- fugir de um desvio medido (#125) passando por um cais ou voo ao lado — e o caminho pelo terreno já é o melhor a
	-- pé. Quem chegou a pé só segue de transporte; o estado separado não perde o "voa até lá e anda" quando o nó também
	-- se alcança a pé mais barato.
	local n = #nodes
	local best, prev, via, done = {}, {}, {}, {}
	local gastou = {}                         -- [estado] = o `gasto` embutido em best: tempo que não passa
	for i = 1, 2 * n do best[i] = math.huge end
	best[START] = 0
	local fim
	for _ = 1, 2 * n do
		local u, bu = nil, math.huge
		for i = 1, 2 * n do
			if not done[i] and best[i] < bu then u, bu = i, best[i] end
		end
		if not u then break end
		local ui = u > n and u - n or u
		if ui == GOAL then fim = u; break end
		done[u] = true
		local pu = nodes[ui].pt
		if u <= n then
			for v = 1, n do
				local w = n + v
				if not done[w] and v ~= START and nodes[v].pt.c == pu.c then
					local s = bu + aPe(pu, nodes[v].pt) / speed
					if s < best[w] then best[w], prev[w], via[w], gastou[w] = s, u, { k = "walk" }, gastou[u] end
				end
			end
		end
		for _, e in ipairs(special[ui] or {}) do
			local es, leg = e.s, e.leg
			if e.fn then
				local dep
				es, dep = e.fn(bu - (gastou[u] or 0))
				leg = {}
				for kk, vv in pairs(e.leg) do leg[kk] = vv end
				leg.dep = dep
			end
			local s = bu + es
			if not done[e.j] and s < best[e.j] then
				best[e.j], prev[e.j], via[e.j], gastou[e.j] = s, u, leg, (gastou[u] or 0) + (leg.gasto or 0)
			end
		end
	end
	if not fim then return nil end

	local legs, v = {}, fim
	while v ~= START do
		local u = prev[v]
		local vi, ui = v > n and v - n or v, u > n and u - n or u
		local leg = {}
		for k, val in pairs(via[v]) do leg[k] = val end
		leg.a, leg.b, leg.s = nodes[ui].pt, nodes[vi].pt, best[v] - best[u] - (leg.gasto or 0)
		if leg.k == "walk" and nodes[vi].kind == "fm" then leg.name = nodes[vi].name end
		table.insert(legs, 1, leg)
		v = u
	end
	local juntas = J.JoinFlights(legs, data.flights, known, data.nodes)
	-- o total acompanha a soma das pernas (o tempo restante e a troca de rota usam as duas)
	local antes, depois = 0, 0
	for _, l in ipairs(legs) do antes = antes + l.s end
	for _, l in ipairs(juntas) do depois = depois + l.s end
	return { s = best[fim] - antes + depois, legs = juntas }
end

-- O desvio medido que vale a pé de pa a pb (#125): o primeiro com o mesmo fim e o começo perto do medido -> f | nil
function J.DesvioDe(desvios, pa, pb)
	for _, dv in ipairs(desvios or {}) do
		if dv.a.c == pa.c and math.abs(dv.b.x - pb.x) < 1 and math.abs(dv.b.y - pb.y) < 1
			and dist(dv.a, pa) <= math.max(DESVIO_RAIO, 0.15 * dist(dv.a, dv.b)) then return dv.f end
	end
end

-- A rota que o jogo voa ao marcar `z` saindo de `a` (#124): o voo direto, se existe, qualquer que seja a distância;
-- senão o mais curto pelos voos conhecidos (pela duração de cada trecho, sem pousar). -> { nós depois de a }, s | nil
function J.GameRoute(flights, known, a, z)
	local direto = flights and flights[a] and flights[a][z]
	if direto then return { z }, direto.s end
	local best, prev, done = { [a] = 0 }, {}, {}
	while true do
		local u, bu
		for nd, sv in pairs(best) do
			if not done[nd] and (not bu or sv < bu) then u, bu = nd, sv end
		end
		if not u then return nil end
		if u == z then break end
		done[u] = true
		for v, f in pairs(flights and flights[u] or {}) do
			if known[v] and not done[v] and (not best[v] or bu + f.s < best[v]) then best[v], prev[v] = bu + f.s, u end
		end
	end
	local rota, v = {}, z
	while v ~= a do table.insert(rota, 1, v); v = prev[v] end
	return rota, best[z]
end

-- Voos seguidos viram um só (#124) quando marcar o último é o que vale: o jogo voa a rota dele (J.GameRoute) sem
-- pousar. Se ela é mais lenta que pousar no do meio e marcar de novo (o direto longo de Undercity a Hammerfall, contra
-- passar por Tarren Mill), as pernas ficam separadas. Tempo, trajeto e os do meio (`via`) são os da rota do jogo. Não
-- junta através de uma parada (#117: `parada` marca o fim de um trecho).
local TOLERA_JUNTA = 10          -- s: um voo só, até isto mais lento que pousar e marcar de novo
function J.JoinFlights(legs, flights, known, nodes)
	local out = {}
	for _, leg in ipairs(legs or {}) do
		local ant = out[#out]
		local junta
		if ant and ant.k == "flight" and leg.k == "flight" and not ant.parada and flights then
			local rota, s = J.GameRoute(flights, known or {}, ant.from, leg.to)
			if rota and s + FLIGHT_OVERHEAD <= ant.s + leg.s + TOLERA_JUNTA then
				local p, via, de = {}, {}, ant.from
				for i, nd in ipairs(rota) do
					for _, x in ipairs(flights[de][nd].p or {}) do p[#p + 1] = x end
					if i < #rota then via[#via + 1] = nodes and nodes[nd] and nodes[nd].n or tostring(nd) end
					de = nd
				end
				junta = { k = "flight", name = leg.name, to = leg.to, from = ant.from, discover = ant.discover,
					a = ant.a, b = leg.b, s = s + FLIGHT_OVERHEAD, p = #p > 0 and p or nil,
					via = #via > 0 and via or nil, parada = leg.parada }
			end
		end
		if junta then out[#out] = junta else out[#out + 1] = leg end
	end
	return out
end

