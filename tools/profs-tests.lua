-- Testes das rotas de profissão (issue #149, specs/profissoes): o núcleo puro do Professions.lua (cores e chance,
-- faixas de coleta, esfolar e pesca, o circuito, o plano de criação, o texto do guia) e a sanidade do ProfData.lua.
--
--   lua5.1 tools/profs-tests.lua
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
assert(loadfile(ROOT .. "/Professions.lua"))("Lodestar", ns)
assert(loadfile(ROOT .. "/ProfData.lua"))("Lodestar", ns)
local P = ns.Profs

local function b36(n)
	local d, a = "0123456789abcdefghijklmnopqrstuvwxyz", math.floor(n / 36)
	return d:sub(a + 1, a + 1) .. d:sub(n % 36 + 1, n % 36 + 1)
end
local function enc(pts)
	local t = {}
	for _, p in ipairs(pts) do t[#t + 1] = b36(math.floor(p[1] * 10 + 0.5)) .. b36(math.floor(p[2] * 10 + 0.5)) end
	return table.concat(t)
end

-- ── chance ──────────────────────────────────────────────────────────────────
check(P.NodeChance(65, 60) == 0 and P.NodeChance(65, 65) == 1 and P.NodeChance(65, 89) == 1, "nó: antes do skill 0, laranja 1")
check(math.abs(P.NodeChance(65, 120) - 45 / 75) < 1e-9 and P.NodeChance(65, 165) == 0, "nó: cai até o cinza em +100")
check(P.NodeChance(0, 1) == 1, "nó de skill 0 vale como 1")
local rc = { min = 1, y = 15, g = 55 }
check(P.Chance(rc, 10) == 1 and math.abs(P.Chance(rc, 35) - 0.5) < 1e-9 and P.Chance(rc, 55) == 0 and P.Chance(rc, 0) == 0,
	"receita: laranja até o amarelo, metade no meio, cinza zero")
check(P.SkinReq(5) == 1 and P.SkinReq(15) == 50 and P.SkinReq(30) == 150, "esfolar: o skill pelo nível da fera")

-- ── decodificar e circuito ──────────────────────────────────────────────────
local pts = P.Decode(enc({ { 10, 10 }, { 10.5, 10.4 }, { 50, 50 }, { 90, 12 } }))
check(#pts == 4 and pts[2][1] == 10.5 and pts[2][2] == 10.4, "os pontos voltam do texto")
local cheio = {}
for i = 0, 9 do for j = 0, 9 do cheio[#cheio + 1] = { 5 + i * 9, 5 + j * 9 } end end
local laco = P.Loop(cheio, 12)
check(#laco == 12, "o circuito tem as 12 células mais cheias")
local function comp(l)
	local t = 0
	for i = 1, #l do local a, b = l[i], l[i % #l + 1]; t = t + math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end
	return t
end
local ingenuo = {}
for i, c in ipairs(laco) do ingenuo[i] = c end
table.sort(ingenuo, function(a, b) return a.x * 7 + a.y * 3 < b.x * 7 + b.y * 3 end)
check(comp(laco) <= comp(ingenuo) + 1e-6, "o circuito não é mais longo que uma ordem qualquer")
check(#P.Loop({ { 1, 1 } }) == 1 and #P.Loop({}) == 0, "circuito de um ponto e vazio")

-- ── coleta ──────────────────────────────────────────────────────────────────
local nodes = {
	{ n = "Copper Vein", s = 0, z = { ["Durotar"] = enc({ { 10, 10 }, { 11, 11 }, { 12, 12 } }), ["Elwynn Forest"] = enc({ { 1, 1 }, { 2, 2 }, { 3, 3 }, { 4, 4 } }) } },
	{ n = "Tin Vein", s = 65, z = { ["Wetlands"] = enc({ { 10, 10 }, { 11, 11 }, { 12, 12 }, { 13, 13 }, { 14, 14 } }) } },
}
local plan = P.GatherPlan(nodes, 1, 150, { fac = "H" })
check(plan[1].zone == "Durotar" and plan[1].from == 1, "Horda: o cobre em Durotar (Elwynn é da Aliança)")
check(plan[#plan].zone == "Wetlands" and plan[#plan].to == 150, "depois do 65, o estanho em Wetlands")
local cortes = {}
for _, b in ipairs(plan) do cortes[#cortes + 1] = b.from .. "-" .. b.to end
check(table.concat(cortes, ","):find("^1%-65,65%-") ~= nil, "a faixa troca no 65 (" .. table.concat(cortes, ",") .. ")")
-- a faixa na mesma zona só junta com os mesmos nós: o nó que libera no meio entra no circuito
local nodes3 = {
	{ n = "A", s = 0, z = { ["Z"] = enc({ { 1, 1 }, { 2, 2 }, { 3, 3 } }) } },
	{ n = "B", s = 50, z = { ["Z"] = enc({ { 10, 10 }, { 11, 11 } }) } },
}
local pz = P.GatherPlan(nodes3, 1, 100, {})
check(#pz == 2 and pz[1].to == 50 and #pz[2].fontes == 2, "o nó B entra na faixa de 50 em diante")
local planA = P.GatherPlan(nodes, 1, 60, { fac = "A" })
check(planA[1].zone == "Elwynn Forest", "Aliança: Elwynn (mais nós)")
check(planA[1].fontes[1].f.n == "Copper Vein", "a faixa diz o nó")

-- ── esfolar ─────────────────────────────────────────────────────────────────
local feras = {
	{ n = "Young Wolf", lo = 2, hi = 3, z = { ["Elwynn Forest"] = enc({ { 1, 1 }, { 2, 2 }, { 3, 3 }, { 4, 4 } }) } },
	{ n = "Mottled Boar", lo = 1, hi = 3, z = { ["Durotar"] = enc({ { 1, 1 }, { 2, 2 }, { 3, 3 } }) } },
	{ n = "Ridge Stalker", lo = 36, hi = 37, z = { ["Badlands"] = enc({ { 1, 1 }, { 2, 2 }, { 3, 3 } }) } },
}
local sp = P.SkinPlan(feras, 1, 100, { fac = "H", level = 10 })
check(sp[1].zone == "Durotar", "esfolar da Horda no 1: os javalis de Durotar")
local espalhada = { { n = "Rabid Longtooth", lo = 8, hi = 48, z = { ["Feralas"] = enc({ { 1, 1 }, { 2, 2 }, { 3, 3 } }) } } }
local sp2 = P.SkinPlan(espalhada, 1, 300, { level = 10 })
check(sp2[1].none, "a fera de nível 8–48 não entra para quem é 10")
for _, b in ipairs(sp) do check(b.zone ~= "Badlands", "fera muito acima do nível do jogador fica de fora") end
-- a fera amiga de uma facção (`a`) só a outra esfola
local amigas = {
	{ n = "Gryphon", lo = 2, hi = 3, a = "A", z = { ["Wetlands"] = enc({ { 1, 1 }, { 2, 2 }, { 3, 3 }, { 4, 4 }, { 5, 5 } }) } },
	{ n = "Wolf", lo = 2, hi = 3, z = { ["Loch Modan"] = enc({ { 1, 1 }, { 2, 2 } }) } },
}
check(P.SkinPlan(amigas, 1, 50, { fac = "A", level = 10 })[1].zone == "Loch Modan"
	and P.SkinPlan(amigas, 1, 50, { fac = "H", level = 10 })[1].zone == "Wetlands", "a fera amiga da facção fica de fora")

-- ── pesca ───────────────────────────────────────────────────────────────────
local fish = { ["Durotar"] = { r = -70, p = enc({ { 50, 50 } }) }, ["The Barrens"] = { r = -20, p = enc({ { 60, 60 } }) },
	["Wetlands"] = { r = 55, p = enc({ { 10, 10 } }) }, ["Stranglethorn Vale"] = { r = 130, p = enc({ { 20, 20 } }) },
	["Feralas"] = { r = 205, p = "" } }
local fp = P.FishPlan(fish, 1, 300, { fac = "H" })
local zonas = {}
for _, b in ipairs(fp) do zonas[#zonas + 1] = (b.zone or "-") .. ":" .. b.from end
local zs = table.concat(zonas, ",")
check(zs:find("Durotar:1") and zs:find("The Barrens:75") and zs:find("Wetlands:150") and zs:find("Stranglethorn Vale:225"),
	"pesca: a zona sobe com o skill (" .. zs .. ")")
check(not zs:find("Feralas"), "zona sem cardume fica de fora")

-- ── criação ─────────────────────────────────────────────────────────────────
local receitas = {
	{ id = 1, n = "Barata", min = 1, y = 30, g = 60, src = 0, r = { 100, 1 } },
	{ id = 2, n = "Cara", min = 1, y = 40, g = 80, src = 0, r = { 101, 1 } },
	{ id = 3, n = "Depois", min = 50, y = 70, g = 110, src = 0, r = { 100, 2 } },
	{ id = 4, n = "De item", min = 1, y = 75, g = 120, src = 999, r = { 100, 1 } },
}
local preco = { [100] = 10, [101] = 30 }
local function cost(r) local c = 0; for i = 1, #r.r - 1, 2 do c = c + preco[r.r[i]] * r.r[i + 1] end; return c end
local steps, parou = P.CraftPlan(receitas, 1, 75, cost)
check(steps[1].rc.id == 1 and steps[1].from == 1 and parou == nil, "a barata primeiro")
check(steps[#steps].to == 75, "o plano chega ao fim da faixa")
local usou = {}
for _, st in ipairs(steps) do usou[st.rc.id] = true; check(st.n >= st.to - st.from, "vezes ≥ pontos (" .. st.rc.n .. ")") end
check(not usou[4], "a receita de item que o jogador não sabe fica de fora")
local st2 = P.CraftPlan(receitas, 1, 75, cost, function(id) return id == 4 end)
check(st2[1].rc.id == 1, "sabendo a de item, a barata ainda vence no começo")
local _, parou2 = P.CraftPlan({ receitas[1] }, 1, 75, cost)
check(parou2 == 60, "sem receita depois do cinza: para no 60")
-- a receita à venda: entra se `buyable`, custando BUY_FACTOR×, e o passo diz para comprá-la (uma vez)
local venda = { { id = 5, n = "Vendida", min = 1, y = 75, g = 120, src = 777, sv = 1, r = { 100, 1 } },
	{ id = 6, n = "Treinador", min = 1, y = 75, g = 120, src = 0, r = { 100, 1 } } }
local sv = P.CraftPlan(venda, 1, 75, cost, nil, function(rc) return rc.sv == 1 end)
check(sv[1].rc.id == 6, "com o mesmo custo, a do treinador vence a comprada")
local sv2 = P.CraftPlan({ venda[1] }, 1, 75, cost, nil, function(rc) return rc.sv == 1 end)
check(sv2[1].rc.id == 5 and sv2[1].buy and #sv2 == 1, "só a vendida: compra uma vez")
local _, p3 = P.CraftPlan({ venda[1] }, 1, 75, cost)
check(p3 == 1, "sem `buyable`, a vendida não entra")
local _, p4 = P.CraftPlan({ venda[2] }, 1, 75, cost, nil, nil, function() return false end)
check(p4 == 1, "a do treinador que nenhum treinador da facção ensina não entra")
-- a ferramenta (`tools`): a receita que pede a que não dá para ter fica de fora; dá para ter a partir do skill dela
local ferr = { { id = 7, n = "Com bastão", min = 1, y = 75, g = 120, src = 0, tl = { 373 }, r = { 100, 1 } },
	{ id = 8, n = "Sem", min = 1, y = 75, g = 120, src = 0, r = { 101, 1 } } }
local tf = P.CraftPlan(ferr, 1, 75, cost, nil, nil, nil, function(rc, s) return not rc.tl or s >= 30 end)
check(tf[1].rc.id == 8 and tf[1].to >= 30 and tf[2].rc.id == 7 and tf[2].from >= 30, "sem a ferramenta até o 30, a outra receita: "
	.. tf[1].rc.id .. " até " .. tf[1].to)
check(P.CraftPlan(ferr, 1, 75, cost)[1].rc.id == 7, "sem `tools`, a ferramenta não conta")
-- cada vez custa CRAFT_COST (o tempo): a receita de 1 cobre não segue até o cinza contra a de 60 que ainda é laranja
local tempo = {
	{ id = 7, n = "Pedra", min = 1, y = 1, g = 20, src = 0, r = { 102, 1 } },
	{ id = 8, n = "Cinto", min = 1, y = 50, g = 60, src = 0, r = { 103, 1 } },
}
local preco2 = { [102] = 1, [103] = 60 }
local tp = P.CraftPlan(tempo, 1, 30, function(r) return preco2[r.r[1]] end)
check(tp[1].rc.id == 7 and tp[1].to == 11 and tp[2].rc.id == 8 and tp[2].to == 30,
	"o tempo de criar: a de 1 cobre sai na metade do verde (" .. tp[1].to .. ")")
check(#tp[1].parts == 10 and tp[1].parts[1].from == 1 and tp[1].parts[10].to == 11, "as vezes de cada ponto (parts)")
-- os lotes que cabem na bolsa: 10 vezes × 4 por ponto = 2 espaços; 16 espaços = 8 pontos
local lote = { rc = { r = { 104, 4 } }, parts = {} }
for k = 1, 10 do lote.parts[k] = { from = k, to = k + 1, n = 10 } end
local lotes = P.Batches(lote, 16)
check(#lotes == 2 and lotes[1].from == 1 and lotes[1].to == 9 and lotes[1].n == 80 and lotes[2].from == 9
	and lotes[2].to == 11 and lotes[2].n == 20, "lotes: até 16 espaços, contíguos")
check(P.Slots(lote.rc, 80) == 16 and P.Slots({ r = { 2840, 10 } }, 3) == 2, "espaços: a pilha do ProfData (20)")
local grande = P.Batches({ rc = lote.rc, parts = { { from = 1, to = 2, n = 100 }, { from = 2, to = 3, n = 1 } } }, 16)
check(#grande == 2 and grande[1].n == 100, "o ponto que sozinho não cabe vai num lote só dele")
local sem = P.Batches({ rc = lote.rc, from = 1, to = 5, n = 2.5 }, 16)
check(#sem == 1 and sem[1].to == 5 and sem[1].n == 3, "passo sem parts: um lote")
-- a margem: média + MARGIN_SD desvios (a soma das geométricas) — com a média, faltava material 1 vez em 3
local mg = { rc = { r = { 104, 1 } }, parts = {} }
for k = 1, 4 do mg.parts[k] = { from = k, to = k + 1, n = 2, v = 2 } end
local mgl = P.Batches(mg, 16)
check(#mgl == 1 and mgl[1].n == 11 and mgl[1].v == 8, "a margem do lote: 8 + √8 → 11")
check(tp[1].parts[1].v == 0 and tp[1].parts[10].v > 0, "a variância de cada ponto: zero no laranja")
-- a página: uma margem só no passo (não a soma das dos lotes)
local dois = { rc = { r = { 104, 20 } }, parts = {} }
for k = 1, 4 do dois.parts[k] = { from = k, to = k + 1, n = 2, v = 2 } end
local soma = 0
for _, b in ipairs(P.Batches(dois, 4)) do soma = soma + b.n end
check(P.Total(dois) == 11 and soma > 11, "o total do passo: 8 + √8 → 11 (lotes: " .. soma .. ")")
local rg = P.Reagents({ rc = receitas[3], n = 7 })
check(rg[100] == 14, "reagentes: vezes × quantidade")
check(P.TrainNeeded(55, 75).key == "JOURNEYMAN" and P.TrainNeeded(40, 75) == nil and P.TrainNeeded(130, 225) == nil,
	"o treino que falta")

-- ── o guia ──────────────────────────────────────────────────────────────────
local body = P.Body(186, {
	{ kind = "learn", n = "Trainer", npc = 5, zone = "Orgrimmar", x = 1, y = 2 },
	{ kind = "train", n = "Trainer", npc = 5, zone = "Orgrimmar", x = 1, y = 2, cap = 150, note = "x" },
	{ kind = "loop", zone = "Durotar", to = 65, note = "Colete", pts = { { x = 10, y = 20 }, { x = 30, y = 40 } } },
	{ kind = "buy", item = 2840, n = 10, name = "Copper Bar", to = 25 },
	{ kind = "collect", item = 2770, n = 20, name = "Copper Ore", zone = "Durotar", x = 5, y = 6 },
	{ kind = "learnrc", spell = 2661, n = "Trainer", npc = 5, zone = "Orgrimmar", x = 1, y = 2, to = 40, note = "Aprenda" },
	{ kind = "craft", n = 12, name = "Rough Sharpening Stone", to = 25 },
	{ kind = "buy", item = 6716, n = 1, name = "Schematic", to = 30, spell = 3922 },
})
check(body:find("buy 1 Schematic##6716 |complete knows(3922)", 1, true), "a receita comprada conclui ao aprender (ler gasta o item)")
check(P.Body(164, { { kind = "craft", n = 30, name = "Cuffs", to = 295, note = "cheio" } }):find("note cheio\n  craft 30× Cuffs", 1, true),
	"o aviso de bolsa cheia no passo de criar")
check(P.Body(164, { { kind = "craft", n = 3, name = "Belt", to = 90, need = { { 2840, 6 }, { 2320, 2 } } } })
	:find("only skill(164)<90 hasitem(2840,6) hasitem(2320,2)\n  craft 3× Belt", 1, true),
	"o criar sai sozinho sem o material de uma vez")
check(P.Body(164, { { kind = "buy", item = 2840, n = 12, name = "Copper Bar", to = 90, ifless = true } })
	:find("only skill(164)<90 not hasitem(2840,12)\n  buy 12 Copper Bar##2840", 1, true),
	"juntar mais só com menos que o pedido na bolsa")
check(body:find("only skill(186)<40\n  note Aprenda\n  talk Trainer##5 |goto Orgrimmar 1.00,2.00 |complete knows(2661)", 1, true),
	"aprender a receita no treinador")
-- a ferramenta (#149): o passo sai com qualquer item que serve na bolsa (`sem`); criar uma acaba com ela na bolsa
local fb = P.Body(333, {
	{ kind = "buy", item = 6217, n = 1, name = "Copper Rod", sem = { 6218, 6339 } },
	{ kind = "craft", n = 1, name = "Runed Copper Rod", tool = 6218, sem = { 6218, 6339 } },
	{ kind = "buy", item = 2901, n = 1, name = "Mining Pick", zone = "Orgrimmar", x = 1, y = 2, sem = { 2901 } },
	{ kind = "learnrc", spell = 7430, n = "Trainer", npc = 5, zone = "Orgrimmar", x = 1, y = 2, note = "Aprenda", sem = { 6219 } },
})
check(fb:find("step\n  only not hasitem(6218) not hasitem(6339)\n  buy 1 Copper Rod##6217\n", 1, true),
	"o material da ferramenta some com ela na bolsa")
check(fb:find("only not hasitem(6218) not hasitem(6339)\n  craft 1× Runed Copper Rod |complete hasitem(6218)", 1, true),
	"criar a ferramenta: sem skill, acaba com ela na bolsa")
check(fb:find("only not hasitem(2901)\n  buy 1 Mining Pick##2901 |goto Orgrimmar 1.00,2.00", 1, true), "comprar a picareta")
check(fb:find("only not hasitem(6219)\n  note Aprenda\n  talk Trainer##5", 1, true), "aprender a receita da ferramenta")
check(not fb:find("skill(333)", 1, true), "os passos da ferramenta não dependem do skill")
check(body:find("talk Trainer##5 |goto Orgrimmar 1.00,2.00 |complete skill(186)>=1", 1, true), "aprender")
check(body:find("|complete skillmax(186)>=150", 1, true), "treinar até o teto")
local _, voltas = body:gsub("only skill%(186%)<65", "")
check(voltas == 2 * P.LOOP_TIMES + 1, "o circuito repete e espera (" .. voltas .. ")")
check(body:find("goto Durotar 10.00,20.00 |complete skill(186)>=65", 1, true), "o passo de espera só anda com o skill")
check(body:find("only skill(186)<25\n  buy 10 Copper Bar##2840", 1, true) and body:find("collect 20 Copper Ore##2770 |goto Durotar 5.00,6.00", 1, true),
	"comprar e coletar")
check(body:find("craft 12× Rough Sharpening Stone |complete skill(186)>=25", 1, true), "fazer N×")

-- ── os dados ────────────────────────────────────────────────────────────────
for _, id in ipairs({ 186, 182 }) do
	local nodes2 = ns.profNodes[id]
	check(nodes2 and #nodes2 >= 10, "nós da linha " .. id)
	check(nodes2[1].s <= 1, "o primeiro nó é de skill 1 (" .. nodes2[1].n .. ")")
end
check(#ns.profSkin > 50, "feras para esfolar")
-- cada facção tem onde pescar em cada nível (fora da terra inicial da outra)
for _, fc in ipairs({ "A", "H" }) do
	local tiers = {}
	for z, f in pairs(ns.profFish) do
		if #P.FishPoints(f, fc) > 0 and not P.ENEMY[fc][z] then tiers[f.r] = true end
	end
	check(tiers[-70] and tiers[-20] and tiers[55] and tiers[130], fc .. ": onde pescar em cada nível de pesca")
end
for _, l in ipairs(P.LINES) do
	if l.kind == "craft" then
		local rs = ns.profRecipes[l.id]
		check(rs and #rs > 5, "receitas de " .. l.en)
		local comeco
		for _, r in ipairs(rs) do if r.min <= 1 and r.src == 0 then comeco = true end end
		check(comeco, l.en .. ": uma receita de treinador no skill 1")
		for _, r in ipairs(rs) do
			check(r.y >= r.min and r.g > r.min, l.en .. ": cores em ordem (" .. r.n .. ")")
			for i = 1, #r.r - 1, 2 do check(ns.profReagents[r.r[i]], l.en .. ": o reagente " .. r.r[i] .. " tem nome") end
		end
		-- o plano todo, com custo igual e as receitas de vendedor, vai do 1 ao 300 (a Alfaiataria, ao 295: dali em
		-- diante só receita de drop — o Mooncloth tem recarga e fica de fora)
		local st, p = P.CraftPlan(rs, 1, 300, function() return 1 end, nil, function(rc) return rc.sv == 1 end)
		check(#st > 0 and (p == nil or (l.id == 197 and p >= 295)), l.en .. ": o plano do 1 ao 300 (parou em " .. tostring(p) .. ")")
		for _, x in ipairs(st) do
			check(x.rc.min <= x.from, l.en .. ": " .. x.rc.n .. " só depois do skill de aprender")
			check(x.rc.src == 0 or (x.rc.sv == 1 and ns.profRecipeItems[x.rc.src]), l.en .. ": " .. x.rc.n .. " se aprende")
		end
	end
end

-- com o custo pelo valor do item, nenhum lote passa da bolsa
local function valor(r)
	local c = 0
	for i = 1, #r.r - 1, 2 do c = c + math.max(1, (ns.profReagents[r.r[i]][4] or 0) * 4) * r.r[i + 1] end
	return c
end
for _, l in ipairs(P.LINES) do
	if l.kind == "craft" then
		for _, x in ipairs((P.CraftPlan(ns.profRecipes[l.id], 1, 300, valor, nil, function(rc) return rc.sv == 1 end))) do
			for _, b in ipairs(P.Batches(x, P.BAG_SLOTS)) do
				-- só o ponto sozinho pode passar (o guia avisa: PROF_CRAFT_FULL)
				check(P.Slots(x.rc, b.n) <= P.BAG_SLOTS or b.to == b.from + 1,
					l.en .. ": o lote de " .. x.rc.n .. " cabe na bolsa (" .. b.from .. ")")
			end
		end
	end
end
check(ns.profReagents[11371][3] == "smelt:11370:230:14891", "a fundição de quest (Dark Iron): o skill e o feitiço")
check(ns.profReagents[2840][3] == "smelt:2770:1", "a fundição que vem com a Mineração (cobre): só o skill")
-- a do treinador: o skill de aprender e o feitiço, que a rota ensina (quem ensina em ns.profSmelt)
check(ns.profReagents[3860][3] == "smelt:3858:175:10097" and ns.profSmelt[3860].sp == 10097
	and ns.profSmelt[3860].n == "Smelt Mithril" and #ns.profSmelt[3860].t > 0 and ns.profSmelt[11371].q == 1
	and ns.profSmelt[2840].a == 1, "a fundição do treinador: o feitiço e quem ensina; a de quest; a do cobre")
-- o que entra: o bronze, cobre e estanho (saem 2); o aço, ferro e carvão (do vendedor) — e estão nos reagentes
local br, aco = ns.profSmelt[2841], ns.profSmelt[3859]
check(br.r[1] == 2840 and br.r[3] == 3576 and br.c == 2 and aco.r[1] == 3575 and aco.r[3] == 3857
	and ns.profReagents[3857][2] == 1 and ns.profSmelt[3576].sp == 3304 and ns.profReagents[2771][3] == "m:Tin Vein:65",
	"o bronze e o aço: o que entra, o estanho e o carvão")
for b, f in pairs(ns.profSmelt) do
	for i = 1, #f.r - 1, 2 do check(ns.profReagents[f.r[i]], f.n .. ": o que entra nos reagentes") end
	if f.t then
		local fa = {}
		for _, x in ipairs(f.t) do
			for _, e in ipairs(ns.profTeachers[186]) do if e.id == x then for c in e.f:gmatch("[AH]") do fa[c] = true end end end
		end
		check(fa.A and fa.H, f.n .. ": um treinador de Mineração nas duas facções")
	end
end
check(ns.profReagents[3860][4] == 400 and ns.profReagents[3860][5] == 20, "o preço de venda e a pilha")
local capa, bala
for _, r in ipairs(ns.profRecipes[197]) do if r.n == "Woolen Cape" then capa = r end end
for _, r in ipairs(ns.profRecipes[202]) do if r.n == "Hi-Impact Mithril Slugs" then bala = r end end
check(capa.ps == 1 and P.Slots(capa, 20) == 20 + P.Slots({ r = capa.r }, 20), "a capa não empilha: cada uma, um espaço")
check(bala.ps == 200 and P.Slots(bala, 2) == 2 + 2, "a munição empilha 200: 400 balas, 2 espaços (e 2 de reagente)")
local herbas = {}
for _, n in ipairs(ns.profNodes[182]) do herbas[n.n] = n.s end
check(herbas["Khadgar's Whisker"] == 185 and herbas["Arthas' Tears"] == 220, "as ervas com apóstrofo (\\' no pfQuest)")
check(ns.profReagents[3358][3] == "h:Khadgar's Whisker:185", "Khadgar's Whisker vem da erva")

-- o skill de aprender e de onde (cmangos): o cliente dá 1 para quase tudo
local function receita(linha, nome)
	for _, r in ipairs(ns.profRecipes[linha]) do if r.n == nome then return r end end
end
check(receita(164, "Copper Chain Belt").min == 35 and receita(164, "Rough Sharpening Stone").min == 1
	and receita(129, "Wool Bandage").min == 80 and receita(129, "Heavy Linen Bandage").min == 40,
	"o skill de aprender do treinador")
check(receita(164, "Copper Chain Belt").src == 0 and receita(129, "Mageweave Bandage").src ~= 0
	and receita(129, "Mageweave Bandage").sv == 1, "do treinador, ou o manual à venda")
for _, n in ipairs({ "Goblin Rocket Fuel Recipe", "Gordok Ogre Suit", "Icebane Bracers", "Onyxia Scale Cloak" }) do
	for _, l in ipairs(P.LINES) do
		local r = l.kind == "craft" and receita(l.id, n)
		check(not r or (r.src ~= 0 and r.sv ~= 1), n .. " não é de treinador nem à venda")
	end
end
-- fora: a receita com recarga, a da especialização, a de reputação "à venda"
check(not receita(197, "Mooncloth") and not receita(171, "Transmute: Arcanite"), "receita com recarga fora")
check(not receita(202, "Inlaid Mithril Cylinder Plans") and not receita(202, "Goblin Mortar"), "receita de especialização fora")
check(receita(164, "Girdle of the Dawn") and receita(164, "Girdle of the Dawn").sv ~= 1, "receita de reputação não é à venda")
-- nem a que pede especialização (RequiredAbility: o Pattern: Storm Gauntlets, do Elemental Leatherworking)
check(receita(165, "Storm Gauntlets") and receita(165, "Storm Gauntlets").sv ~= 1 and not ns.profRecipeItems[12703],
	"receita de especialização não é à venda")
-- a receita do treinador diz quem a ensina; a que vem com a profissão, não
check(#(receita(164, "Copper Chain Belt").t or {}) > 0 and receita(164, "Rough Sharpening Stone").a == 1,
	"quem ensina a receita")
-- a fonte do reagente diz o skill de coleta
check(ns.profReagents[3860][3] == "smelt:3858:175:10097" and ns.profReagents[2319][3] == "s:Medium Leather:100",
	"o skill para fundir e esfolar")
-- o vendedor de uma facção só: o Thunder Ale e o Rhapsody Malt, só a Aliança vende; o carvão, as duas
check(ns.profReagents[2686][2] == "A" and ns.profReagents[2894][2] == "A" and ns.profReagents[3857][2] == 1,
	"o vendedor do reagente pela facção")
for it, r in pairs(ns.profReagents) do
	check(r[2] == 0 or r[2] == 1 or r[2] == "A" or r[2] == "H", it .. ": vendedor 0, 1, A ou H")
end
-- o agente do Mercado Negro (Mister Graphed) não é vendedor comum: o que só ele vende não é "de vendedor"
for _, it in ipairs({ 248820, 248822, 249399, 249427 }) do
	check(ns.profReagents[it] and ns.profReagents[it][2] == 0, it .. ": só o Mercado Negro vende")
end
-- o vendedor de evento (os do Véu de Inverno, Smokywood Pastures) não vende o ano todo: os temperos de festa e as
-- receitas dele não são "de vendedor"
check(ns.profReagents[17194][2] == 0 and ns.profReagents[17196][2] == 0, "Holiday Spices/Spirits: só no evento")
for _, r in ipairs(ns.profRecipes[185]) do
	if r.id == 21143 or r.id == 21144 then check(not r.sv, r.n .. ": a receita só no evento") end
end
-- o vendedor de estoque limitado do item (Vendor-Tron 1000, Super-Seller 680) não entra na lista de quem vende
for _, it in ipairs({ 3734, 3735, 5489, 12232, 12233 }) do
	for _, v in ipairs(ns.profRecipeItems[it].v) do
		check(v.n ~= "Vendor-Tron 1000" and v.n ~= "Super-Seller 680", ns.profRecipeItems[it].n .. ": " .. v.n .. " (estoque limitado)")
	end
end
-- o item de receita pelo nome: o da linha, com skill no ItemSparse, que dá para usar antes do amarelo — o manual do
-- Forever (Pexmit) ganha do do jogo clássico que pede mais skill; o "Formula:" de Encantamento não conta
check(receita(129, "Major Healing Potion").src == 255729 and receita(129, "Major Healing Potion").min == 275
	and receita(129, "Major Healing Potion").sv == 1, "Major Healing Potion: o manual do Pexmit, no 275")
check(receita(171, "Lesser Arcane Elixir") and receita(171, "Lesser Arcane Elixir").src == 250378,
	"Lesser Arcane Elixir: a receita da Alquimia, não a fórmula")
check(receita(164, "Radiant Gloves") and receita(197, "Radiant Gloves") and receita(197, "Radiant Gloves").src == 254106,
	"as Radiant Gloves da Ferraria e as da Alfaiataria do Forever (o molde pelo nome, na linha certa)")
-- o peixe cru: pesca (a zona e o skill de pescar sem escapar, até 300); o da estação não
check(ns.profReagents[6291][3] == "f:fish:25" and ns.profReagents[13889][3] == "f:fish:300"
	and ns.profReagents[8365][3] == "f:fish:225", "o skill de pescar o peixe")
check(ns.profReagents[13756][3] == "" and ns.profReagents[13755][3] == "" and not ns.profFishFor[13756],
	"Summer Bass e Winter Squid: da estação")
-- o nível de pesca da zona (cmangos skill_fishing_base_level): as capitais −20, Moonglade 205, Burning Steppes 330
check(ns.profFish["Stormwind City"].r == -20 and ns.profFish["Darnassus"].r == -20 and ns.profFish["Orgrimmar"].r == -20
	and ns.profFish["Teldrassil"].r == -70 and ns.profFish["Moonglade"].r == 205 and ns.profFish["Burning Steppes"].r == 330
	and not ns.profFish["Wailing Caverns"], "o nível de pesca das zonas (sem as instâncias)")
check(ns.profReagents[6308][3] == "f:fish:75", "a Catfish: o 75 (as capitais são −20)")
-- o loot como no cmangos: a subzona com loot próprio troca o da zona; o cardume tem o dele
local function onde(it, z, campo, v)
	for _, o in ipairs(ns.profFishFor[it] or {}) do
		if o.z == z and (campo == nil and not o.sub and not o.pool or campo and o[campo] == v) then return o end
	end
end
local tel = onde(6291, "Teldrassil")
local foraRut = false
for _, n in ipairs(tel and tel.fora or {}) do foraRut = foraRut or n == "Rut'theran Village" end
check(foraRut and not onde(6291, "Teldrassil", "sub", "Rut'theran Village"), "a Smallfish em Teldrassil, longe de Rut'theran Village")
check(not onde(8365, "Desolace", "sub", "Shadowprey Village") and onde(6362, "Desolace", "sub", "Shadowprey Village")
	and onde(6362, "Desolace", "sub", "Shadowprey Village").f == "H", "Shadowprey Village: a Rockscale Cod, não a truta; vila da Horda")
local cardume = onde(6358, "The Barrens", "pool", "Oily Blackmouth School")
check(cardume and cardume.p == 85 and #(cardume.pts or "") >= 4 and not onde(6358, "The Barrens", "sub", "The Forgotten Pools"),
	"o Oily Blackmouth: o cardume dele nos Barrens, não as Forgotten Pools")
check(not onde(13760, "The Hinterlands", "sub", "Revantusk Village") and onde(6303, "Durotar", "sub", "Sen'jin Village") == nil,
	"Revantusk Village (só o da estação) e Sen'jin Village (sem a Mackerel)")
check(ns.profReagents[3857][3] == "" and not ns.profFishFor[3857], "o carvão é de vendedor, não de pescar")
local elwynn = false
for _, o in ipairs(ns.profFishFor[6291]) do elwynn = elwynn or o.z == "Elwynn Forest" end
check(elwynn, "a Brilliant Smallfish sai em Elwynn")
for it, l in pairs(ns.profFishFor) do
	check((ns.profReagents[it][3]):match("^f:fish:%d+$"), it .. ": peixe com onde pescar")
	local req = 300
	for i, o in ipairs(l) do
		req = math.min(req, math.max(1, o.r + 95))
		check(ns.profFish[o.z] and o.p >= 15 and (i == 1 or l[i - 1].p >= o.p), it .. " em " .. o.z)
		check((o.sub and 1 or 0) + (o.pool and 1 or 0) + (o.fora and 1 or 0) <= 1 and (not o.pool or #(o.pts or "") >= 4)
			and (o.sub or o.r == ns.profFish[o.z].r) and (not o.f or o.sub), it .. ": o lugar em " .. o.z)
	end
	check(ns.profReagents[it][3] == "f:fish:" .. req, it .. ": o skill da fonte é o do lugar mais fácil")
end
-- o vendedor de estoque limitado (Lhara, da Feira) não faz o couro "de vendedor"
for _, r in pairs(ns.profReagents) do
	if r[1] == "Medium Leather" or r[1] == "Thick Leather" or r[1] == "Dreamfoil" then
		check(r[2] == 0, r[1] .. " não é de vendedor")
	end
end
-- esfolar: só fera que se esfola, e que se ataca (fora a amiga de todos e a imune ao jogador; a amiga de uma
-- facção marcada: os grifos Wildhammer, da Aliança)
local amigaDe = {}
for _, f in ipairs(ns.profSkin) do
	check(f.n ~= "Wildthorn Stalker" and f.n ~= "Cat", "fera que não se esfola: " .. f.n)
	check(f.n ~= "Gizelton Caravan Kodo" and f.n ~= "Khaz Modan Ram" and f.n ~= "Pygmy Cockatrice", "fera que não se ataca: " .. f.n)
	-- o caranguejo não se esfola (o Sand Crawler do Forever: o do cmangos não esfola); nem a ave de carniça e a
	-- coruja novas do Forever (a clássica que esfola, a Giant Buzzard, fica)
	check(f.n ~= "Crawler" and f.n:sub(-8) ~= " Crawler", "caranguejo não se esfola: " .. f.n)
	check(f.n ~= "Low Plains Buzzard" and f.n ~= "High Plains Buzzard" and f.n ~= "Marsh Owl" and f.n ~= "Tainted Hyjal Owl",
		"ave nova do Forever não se esfola: " .. f.n)
	check(f.a == nil or f.a == "A" or f.a == "H", f.n .. ": a facção amiga")
	amigaDe[f.n] = f.a
end
check(amigaDe["Trained Razorbeak"] == "A" and amigaDe["Razorbeak Skylord"] == "A", "os grifos Wildhammer: amigos da Aliança")
-- a nova do Forever que esfola continua (pelo fim do nome e pelo nome da fera clássica)
for _, n in ipairs({ "Coyote Prowler", "Plains Prowler", "Thunderhead Hippogryph", "Hungry Crocolisk" }) do
	local tem = false
	for _, f in ipairs(ns.profSkin) do tem = tem or f.n == n end
	check(tem, "fera do Forever que esfola: " .. n)
end
for lv = 40, 60, 4 do
	for _, b in ipairs(P.SkinPlan(ns.profSkin, 1, 300, { fac = "A", level = lv })) do
		for _, ft in ipairs(b.fontes or {}) do
			check(ft.f.n ~= "Trained Razorbeak" and ft.f.n ~= "Razorbeak Skylord", "Aliança no " .. lv .. ": esfolar " .. ft.f.n)
		end
	end
end
-- pesca: as zonas iniciais das duas facções têm onde pescar
for _, z in ipairs({ "Durotar", "Mulgore", "Tirisfal Glades", "Elwynn Forest", "Dun Morogh", "Teldrassil" }) do
	check(#P.FishPoints(ns.profFish[z], P.ENEMY.A[z] and "H" or "A") >= 4, "pesca em " .. z)
end
-- o NPC de pesca de uma facção (a vila dela) só para ela, e só onde a zona não tem cardume: Shadowprey Village
-- (Desolace) não é lugar da Aliança; Southshore (Hillsbrad, com os cardumes) fica de fora
check(P.FishPoints(ns.profFish["Desolace"], "A") == "" and #P.FishPoints(ns.profFish["Desolace"], "H") >= 4
	and not ns.profFish["Hillsbrad Foothills"].pA and #ns.profFish["Hillsbrad Foothills"].p >= 40, "os pontos de pesca da facção")
for z, f in pairs(ns.profFish) do
	check(not ((f.pA or f.pH) and #f.p > 0), z .. ": NPC da facção só sem cardume")
end
-- o NPC de evento (o Fishing Promoter da Extravaganza: Barrus na praça de Ironforge, Grinkle em Orgrimmar) não é ponto
local function temPonto(s, x, y)
	for _, q in ipairs(P.Decode(s)) do if math.abs(q[1] - x) < 0.5 and math.abs(q[2] - y) < 0.5 then return true end end
end
check(not temPonto(P.FishPoints(ns.profFish["Ironforge"], "A"), 28.2, 75.0)
	and not temPonto(P.FishPoints(ns.profFish["Orgrimmar"], "H"), 53.2, 70.6)
	and temPonto(P.FishPoints(ns.profFish["Ironforge"], "A"), 48.2, 6.7), "o Fishing Promoter não é ponto de pesca")
for _, fc in ipairs({ "A", "H" }) do
	local outra = fc == "A" and "Desolace" or "Loch Modan"
	for _, b in ipairs(P.FishPlan(ns.profFish, 1, 300, { fac = fc, sameCont = function(z) return z == outra end })) do
		check(b.zone ~= outra and (b.none or #P.FishPoints(ns.profFish[b.zone], fc) > 0), fc .. ": a pesca na vila da outra facção")
	end
end
-- a terra inicial da outra facção fica fora, mesmo com cardume neutro e no continente (o de Elwynn, para a Horda)
for _, b in ipairs(P.FishPlan(ns.profFish, 1, 75, { fac = "H", sameCont = function(z) return z == "Elwynn Forest" end })) do
	check(b.zone ~= "Elwynn Forest", "a pesca da Horda em Elwynn")
end
local fpH = P.FishPlan(ns.profFish, 1, 75, { fac = "H" })
check(fpH[1].zone and not fpH[1].none, "pesca da Horda de 1 a 75")
-- os treinadores: cada linha, cada facção, cada rank tem treinador ou treino especial
for _, l in ipairs(P.LINES) do
	for _, f in ipairs({ "A", "H" }) do
		for _, r in ipairs(P.RANKS) do
			local tem = ns.profSpecial[l.id] and ns.profSpecial[l.id][r.key] and ns.profSpecial[l.id][r.key][f]
			for _, e in ipairs(ns.profTeachers[l.id] or {}) do
				for _, c in ipairs(e.rk or {}) do if e.f:find(f, 1, true) and c == r.cap then tem = true end end
			end
			check(tem, l.en .. " " .. r.key .. " (" .. f .. "): alguém ensina")
		end
	end
end
local brikk
for _, e in ipairs(ns.profTeachers[164]) do if e.id == 2836 and e.cap == 300 then brikk = true end end
check(brikk, "Brikk Keencraft ensina o Artesão de Ferraria")
-- os ranks de cada treinador (rk): só os que ele ensina — o Drakk Stonehand só o Artesão de Couraria, o Telonis só o
-- Especialista, o Simon Tanner só o Artífice; o teto é o maior deles
local function rkDe(linha, id)
	for _, e in ipairs(ns.profTeachers[linha]) do if e.id == id then return table.concat(e.rk or {}, ",") end end
end
check(rkDe(165, 11097) == "300", "Drakk Stonehand: só o Artesão (" .. tostring(rkDe(165, 11097)) .. ")")
check(rkDe(165, 4212) == "225", "Telonis: só o Especialista")
check(rkDe(165, 5564) == "150", "Simon Tanner: só o Artífice")
check(rkDe(164, 2836) == "75,150,225,300", "Brikk Keencraft: todos")
-- o especial (livro, quest) só para a facção sem treinador do rank: o Katoom the Angler (Horda) ensina o Artesão de
-- Pesca; a Aliança faz a quest do Nat Pagle
check(rkDe(356, 14740) == "75,150,300" and not ns.profSpecial[356].ARTISAN.H and ns.profSpecial[356].ARTISAN.A,
	"Artesão de Pesca: o Katoom para a Horda, o Nat Pagle para a Aliança")
local tetoDe = { EXPERT = 225, ARTISAN = 300 }
for linha, rs in pairs(ns.profSpecial) do
	for rank, esp in pairs(rs) do
		for _, f in ipairs({ "A", "H" }) do
			if esp[f] then
				for _, e in ipairs(ns.profTeachers[linha]) do
					local ens = false
					for _, c in ipairs(e.rk or {}) do ens = ens or c == tetoDe[rank] end
					check(not (ens and e.f:find(f, 1, true)), linha .. " " .. rank .. " " .. f .. ": especial com " .. e.n .. " ensinando")
				end
			end
		end
	end
end
for linha, es in pairs(ns.profTeachers) do
	for _, e in ipairs(es) do
		local maior = 0
		for _, c in ipairs(e.rk or {}) do
			check(c == 75 or c == 150 or c == 225 or c == 300, e.n .. ": rank " .. c)
			maior = math.max(maior, c)
		end
		check(maior == e.cap, e.n .. " (" .. linha .. "): o teto é o maior rank que ensina")
	end
end
-- o nível do treino especial: o do livro (o de Pesca pede 20; o de Culinária e o de Primeiros Socorros, nenhum) e o
-- da quest de Artesão (35)
check(ns.profSpecial[185].EXPERT.lvl == 0 and ns.profSpecial[129].EXPERT.lvl == 0, "livros de Culinária e Primeiros Socorros sem nível")
check(ns.profSpecial[356].EXPERT.lvl == 20, "o livro de Pesca: nível 20")
for _, l in ipairs({ 185, 129, 356 }) do check(ns.profSpecial[l].ARTISAN.lvl == 35, l .. ": a quest de Artesão no 35") end

-- os treinos especiais: os ranks que nenhum treinador da facção ensina, com posição (a facção com treinador, sem:
-- a cobertura de cada rank está no laço dos treinadores acima)
for linha, rs in pairs(ns.profSpecial) do
	check(P.BY_ID[linha], "treino especial de linha conhecida (" .. linha .. ")")
	for rank, e in pairs(rs) do
		check(e.k == "book" or e.k == "quest", "tipo do treino " .. linha .. "/" .. rank)
		check(e.k ~= "book" or (e.b and e.item), "o livro tem nome e item")
		check(e.A or e.H, "o treino " .. linha .. "/" .. rank .. " de alguma facção")
		for _, f in ipairs({ "A", "H" }) do
			local q = e[f]
			check(not q or (q.n and q.id and q.zone and q.x and q.y), "o treino " .. linha .. "/" .. rank .. " da facção " .. f)
			check(not q or e.k ~= "quest" or (q.q and q.qn), "a quest do treino " .. linha .. "/" .. rank)
		end
	end
end
check(ns.profSpecial[185].EXPERT.k == "book" and ns.profSpecial[185].ARTISAN.A.qn == "Clamlette Surprise"
	and ns.profSpecial[129].ARTISAN.k == "quest" and ns.profSpecial[356].ARTISAN.A.id == 12919,
	"Culinária: o livro e a quest do Dirge; Primeiros Socorros: Triage; Pesca: Nat Pagle")

-- as ferramentas: a categoria que cada receita pede existe; a criada vem de uma receita da linha; a de vendedor tem
-- vendedor nas duas facções; a coleta (picareta, faca, vara)
local criaEm = {}
for linha, rs in pairs(ns.profRecipes) do for _, r in ipairs(rs) do criaEm[r.id] = linha end end
for linha, rs in pairs(ns.profRecipes) do
	for _, r in ipairs(rs) do
		for _, c in ipairs(r.tl or {}) do
			local t = ns.profTools[c]
			check(t and t.item and t.n and #t.sat > 0, "a ferramenta " .. c .. " de " .. r.n)
			check(not t or #t.v > 0 or (t.sp and criaEm[t.sp] == linha), "a ferramenta " .. c .. " sem vendedor nem receita na linha")
		end
	end
end
for c, t in pairs(ns.profTools) do
	local tem = false
	for _, x in ipairs(t.sat) do if x == t.item then tem = true end end
	check(tem, "a ferramenta " .. t.n .. " serve a si mesma")
	if #t.v > 0 then
		local fa = {}
		for _, v in ipairs(t.v) do
			check(v.n and v.zone and v.x and v.y and v.f, "o vendedor de " .. t.n)
			for f in v.f:gmatch("[AH]") do fa[f] = true end
		end
		check(fa.A and fa.H, t.n .. " à venda nas duas facções")
	end
end
check(ns.profTools[373].item == 6218 and ns.profTools[373].sp == 7421 and ns.profTools[14].sp == 7430
	and ns.profTools[162].item == 5956, "o bastão de cobre, a chave e o martelo")
check(ns.profLineTools[186] == 165 and ns.profLineTools[393] == 166 and ns.profLineTools[356] == "pole"
	and ns.profTools[165].item == 2901 and ns.profTools[166].item == 7005 and ns.profTools.pole.item == 6256,
	"a coleta: picareta, faca e vara")
-- a vara é a que pesca: fora a Goblin Fishing Pole (não se equipa), a Dwarven Fishing Pole (arma de fogo) e a
-- Primitive Fishing Pole (arma de haste do Forever)
local varas = {}
for _, x in ipairs(ns.profTools.pole.sat) do varas[x] = true end
check(not varas[4598], "a Goblin Fishing Pole não se equipa: não é vara")
check(not varas[3567] and not varas[276203], "a Dwarven e a Primitive Fishing Pole não pescam: não são vara")
check(varas[6256] and varas[6365] and varas[6367] and varas[12225] and varas[19022] and varas[19970],
	"as varas: a comum, a forte, a de ferro, a da família Blump, a do Nat Pagle e a de arcanita")
local rodPede = 0
for _, r in ipairs(ns.profRecipes[333]) do if r.tl and r.tl[1] == 373 then rodPede = rodPede + 1 end end
check(rodPede > 10 and receita(164, "Copper Chain Belt").tl[1] == 162, "o encantamento pede o bastão; a ferraria, o martelo")

print(("ok: %d checks"):format(checks))
