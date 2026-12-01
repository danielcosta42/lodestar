-- Testes da rota do diário (issue #144, specs/rota-diario): o núcleo puro do LogRoute.lua — tempo do objetivo,
-- viagem, ordem com precedência e a melhora dela, o corte por valor, a classificação e o texto do guia.
--
--   lua5.1 tools/logroute-tests.lua
--
-- Sai com 1 no primeiro check que falha.
local ROOT = (arg and arg[0] or ""):gsub("[^/\\]*$", "") .. ".."

local checks = 0
local function check(cond, what)
	checks = checks + 1
	if not cond then
		io.stderr:write("FAIL: " .. what .. "\n")
		os.exit(1)
	end
end

local ns = {}
assert(loadfile(ROOT .. "/LogRoute.lua"))("Lodestar", ns)
local LR = ns.LogRoute
local function P(c, x, y) return { c = c, x = x, y = y } end
local function travel(a, b) return LR.Travel(a, b, 7) end

-- ── tempo ───────────────────────────────────────────────────────────────────
check(LR.ObjSecs("c", 4) == LR.ARRIVE + 4 * LR.PER.c, "4 mobs: chegada + 4 x 25 s")
check(LR.ObjSecs("i", 0) == LR.ARRIVE, "nada falta: só a chegada")
check(LR.ObjSecs("x", 3) == LR.ARRIVE + LR.UNKNOWN and LR.ObjSecs("c", nil) == LR.ARRIVE + LR.UNKNOWN,
	"tipo ou conta desconhecidos: o padrão")
check(LR.Travel(P(0, 0, 0), P(0, 70, 0), 7) == 10, "perto: a pé (70 jd a 7 jd/s)")
check(math.abs(LR.Travel(P(0, 0, 0), P(0, 3000, 0), 7) - (LR.FLIGHT_OVER + 100)) < 1e-6, "longe: de voo")
check(LR.Travel(P(0, 0, 0), P(1, 0, 0), 7) == LR.OTHER_CONT, "outro continente: o custo fixo")
check(LR.Travel(nil, P(0, 1, 1), 7) == 0, "sem ponto: 0")

-- ── ordem ───────────────────────────────────────────────────────────────────
local function quest(id, xp, objs, ender, extra)
	local q = { id = id, title = "Q" .. id, xp = xp, objs = {}, ender = { zone = "Z", x = ender[2], y = ender[3],
		w = P(0, ender[2], ender[3]) } }
	for i, o in ipairs(objs) do
		q.objs[i] = { obj = i, kind = o.kind or "c", sid = o.sid or 100 + i, text = o.text or ("Mob " .. i),
			count = o.count or 5, left = o.left or 2, zone = "Z", x = o[1], y = o[2], w = P(0, o[1], o[2]) }
	end
	for k, v in pairs(extra or {}) do q[k] = v end
	return q
end
local function pos(order, pred)
	for i, n in ipairs(order) do if pred(n) then return i end end
end

-- A: objetivo longe, entrega perto do jogador; a gulosa iria à entrega primeiro se pudesse
local A = quest(1, 9000, { { 1000, 0 } }, { 0, 10, 0 })
local B = quest(2, 9000, { { 50, 0 } }, { 0, 60, 0 })
local function nodes(list)
	local out = {}
	for _, q in ipairs(list) do
		for _, o in ipairs(q.objs) do out[#out + 1] = { q = q, o = o, w = o.w, secs = LR.ObjSecs(o.kind, o.left) } end
		out[#out + 1] = { q = q, ender = true, w = q.ender.w, secs = 0 }
	end
	return out
end
local order, total = LR.Tour(P(0, 0, 0), nil, nodes({ A, B }), travel)
check(#order == 4, "todos os pontos na rota")
for _, q in ipairs({ A, B }) do
	local oi = pos(order, function(n) return n.q == q and not n.ender end)
	local ei = pos(order, function(n) return n.q == q and n.ender end)
	check(oi and ei and oi < ei, "a entrega da quest " .. q.id .. " depois do objetivo")
end
check(math.abs(total - LR.Cost(P(0, 0, 0), nil, order, travel)) < 1e-6, "o total é o custo da ordem")

-- a melhora: um ponto no caminho de volta entra no meio, não no fim
local C = quest(3, 9000, { { 500, 0 } }, { 0, 520, 0 })
local D = quest(4, 9000, { { 2000, 0 } }, { 0, 2000, 10 })
local o2, t2 = LR.Tour(P(0, 0, 0), P(0, 0, 0), nodes({ C, D }), travel)
local ingenua = LR.Cost(P(0, 0, 0), P(0, 0, 0), nodes({ C, D }), travel)
check(t2 <= ingenua + 1e-6, "a ordem achada não é pior que a da lista")
for _, q in ipairs({ C, D }) do
	check(pos(o2, function(n) return n.q == q and not n.ender end) < pos(o2, function(n) return n.q == q and n.ender end),
		"com volta: entrega depois do objetivo (" .. q.id .. ")")
end
-- a melhora acha o que a gulosa não acha: três entregas numa linha (70, 210, -77 jd), a gulosa vai à de 70, à de 210 e
-- volta à de -77 (10 + 20 + 41 s); movendo a de -77 para a frente, 11 + 21 + 20 s
local function pronta(id, x) return quest(id, 1000, {}, { 0, x, 0 }) end
local linha = nodes({ pronta(40, 70), pronta(41, 210), pronta(42, -77) })
local _, guloso = LR.Tour(P(0, 0, 0), nil, linha, travel, 0)
local o4, melhor = LR.Tour(P(0, 0, 0), nil, linha, travel)
check(math.abs(guloso - 71) < 1e-6 and math.abs(melhor - 52) < 1e-6 and o4[1].q.id == 42,
	("a melhora mudou a ordem da gulosa (%.0f -> %.0f s)"):format(guloso, melhor))
-- a gulosa vai ao mais perto, sem somar o tempo do ponto (que é o mesmo em qualquer ordem)
local lento = { q = quest(43, 1, {}, { 0, 7, 0 }), ender = true, w = P(0, 7, 0), secs = 500 }
local rapido = { q = quest(44, 1, {}, { 0, 70, 0 }), ender = true, w = P(0, 70, 0), secs = 0 }
local o5 = LR.Tour(P(0, 0, 0), nil, { rapido, lento }, travel, 0)
check(o5[1] == lento, "a gulosa pelo mais perto, não pelo tempo do ponto")
-- precedência sob a melhora: muitos objetivos e entrega no começo do caminho
local E = quest(5, 9000, { { 900, 0 }, { 950, 0 }, { 1000, 0 } }, { 0, 5, 0 })
local o3 = LR.Tour(P(0, 0, 0), P(0, 0, 0), nodes({ E }), travel)
check(o3[#o3].ender, "três objetivos longe: a entrega por último")

-- ── classificação e corte ────────────────────────────────────────────────────
check(LR.Classify({ grey = true, failed = true }) == "grey" and LR.Classify({ failed = true }) == "failed"
	and LR.Classify({ group = true }) == "group" and LR.Classify({ nodata = true }) == "nodata"
	and LR.Classify({}) == nil, "classificação: cinza > falhou > grupo > sem dados")
local perto = quest(10, 3000, { { 100, 0 } }, { 0, 120, 0 })
local longe = quest(11, 300, { { 0, 9000 } }, { 0, 0, 9100 })
local cinza = quest(12, 3000, { { 100, 10 } }, { 0, 110, 10 }, { grey = true })
local falhou = quest(13, 3000, {}, { 0, 50, 0 }, { failed = true })
local grupo = quest(14, 3000, {}, { 0, 50, 0 }, { group = true })
local semdado = quest(15, 3000, {}, { 0, 50, 0 }, { nodata = true })
local pronta = quest(16, 800, {}, { 0, 130, 0 })        -- concluída: só a entrega, no caminho
local ref = 10                                           -- XP/s
local plan = LR.Plan({ perto, longe, cinza, falhou, grupo, semdado, pronta }, P(0, 0, 0), P(0, 0, 0), travel, ref)
local function ids(list, f)
	local s = {}
	for _, x in ipairs(list) do s[#s + 1] = tostring((f and f(x)) or x.id) end
	table.sort(s)
	return table.concat(s, ",")
end
check(ids(plan.keep) == "10,16", "valem: a perto e a pronta no caminho (" .. ids(plan.keep) .. ")")
check(ids(plan.nodata) == "15", "sem dados à parte")
local porMotivo = {}
for _, d in ipairs(plan.drop) do porMotivo[d.q.id] = d.why end
check(porMotivo[11] == "low" and porMotivo[12] == "grey" and porMotivo[13] == "failed" and porMotivo[14] == "group",
	"abandonar: longe com pouca XP, cinza, falhou, grupo")
local low
for _, d in ipairs(plan.drop) do if d.why == "low" then low = d end end
check(low.secs and low.secs > 300 / (ref * LR.MIN_FRAC), "a que não compensa leva o tempo do desvio")
check(perto.secs and perto.secs >= LR.MIN_SECS and pronta.secs >= LR.MIN_SECS, "as que valem levam o tempo delas")
check(#plan.order == 3 and plan.order[#plan.order].ender, "a rota: objetivo e as duas entregas")
-- sem referência (0): tudo que não é abandono por motivo fica
local p0 = LR.Plan({ quest(20, 10, { { 0, 9000 } }, { 0, 0, 9000 }) }, P(0, 0, 0), nil, travel, 0)
check(#p0.keep == 1 and #p0.drop == 0, "sem ritmo de referência: não corta por valor")
-- sem a posição do jogador: só a classificação, sem rota (a janela ainda lista as cinzas)
local sp = LR.Plan({ quest(21, 10, {}, { 0, 5, 0 }), quest(22, 10, {}, { 0, 5, 0 }, { grey = true }),
	quest(23, 10, {}, { 0, 5, 0 }, { nodata = true }) }, nil, nil, travel, ref)
check(sp.noPos and #sp.order == 0 and #sp.keep == 1 and #sp.drop == 1 and sp.drop[1].why == "grey" and #sp.nodata == 1
	and sp.keep[1].secs == nil, "sem posição: as listas sem a rota")
check(plan.extra and plan.extra <= plan.total, "o desvio não passa do total")
-- vazio
local pv = LR.Plan({}, P(0, 0, 0), P(0, 10, 0), travel, ref)
check(#pv.order == 0 and #pv.keep == 0, "diário sem candidatas: rota vazia")

-- ── texto do guia ───────────────────────────────────────────────────────────
local Q = quest(30, 1000, { { 40.5, 50.25, kind = "c", sid = 6, count = 8, text = "Kobold Vermin" },
	{ 41, 52, kind = "i", sid = 1001, count = 1, text = "Gold #Dust|" }, { 42, 53, kind = "o", sid = 77, count = 3,
	text = "Crate" } }, { 0, 48.2, 42.9 })
Q.ender.zone, Q.title = "Elwynn Forest", "Kobold Camp|Cleanup"
for _, o in ipairs(Q.objs) do o.zone = "Elwynn Forest" end
local body = LR.Body({ { q = Q, o = Q.objs[1] }, { q = Q, o = Q.objs[2] }, { q = Q, o = Q.objs[3] },
	{ q = Q, ender = true } })
check(body:find("step\n  kill 8 Kobold Vermin##6 |q 30/1 |goto Elwynn Forest 40.50,50.25", 1, true),
	"objetivo de mob: kill com a conta, o id, o |q e o |goto")
check(body:find("  collect Gold Dust##1001 |q 30/2 |goto", 1, true), "item de 1: sem conta; # e | saem do nome")
check(body:find("  click Crate##77 |q 30/3 |goto", 1, true), "objeto: click sem conta")
check(body:find("  turnin Kobold CampCleanup##30 |goto Elwynn Forest 48.20,42.90", 1, true), "a entrega")
local _, steps = body:gsub("step\n", "")
check(steps == 4, "um passo por ponto")

-- ── referência e XP ─────────────────────────────────────────────────────────
check(LR.RefRate(52, 0, 36000) == 10, "com a sessão medida: a XP/h dela")
check(math.abs(LR.RefRate(52, 150000) - 150000 / ((0.25 + 0.04 * 52) * 3600)) < 1e-9, "sem sessão: pelo nível")
check(LR.XPGuess(10, true) == 2 * math.floor(20 * 10 ^ 1.5 + 60) and LR.XPGuess(10) == math.floor(20 * 10 ^ 1.5 + 60),
	"XP estimada")

print(("ok: %d checks"):format(checks))
