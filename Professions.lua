--=============================================================================
-- Professions — as rotas de up das profissões (issue #149, specs/profissoes): a página Profissões da Central e a
-- rota viva (aba de guia "Profissões/<nome>") do skill de agora até 300.
--   coleta (Mineração, Herborismo): por faixa, a zona com mais nós que ainda dão skill, e um circuito nela;
--   Esfolar: as feras do nível; Pesca: a zona sem escapar peixe;
--   criação (e Culinária, Primeiros Socorros): a receita de menor custo por ponto em cada faixa, os materiais pelo
--   mais barato (vendedor, AH pelo Auctionator, ou coleta se o jogador tem a parceira);
--   os treinos: o treinador mais perto que ensina o rank, o livro ou a quest (ProfData).
-- Dados: ProfData.lua (tools/gen_profs.py). No topo, o núcleo puro (tools/profs-tests.lua); abaixo, o jogo.
--=============================================================================
local ADDON, ns = ...
local P = {}
ns.Profs = P

P.LINES = {
	{ id = 186, key = "MINING", spell = 2575, kind = "gather", en = "Mining" },
	{ id = 182, key = "HERBALISM", spell = 2366, kind = "gather", en = "Herbalism" },
	{ id = 393, key = "SKINNING", spell = 8613, kind = "skin", en = "Skinning" },
	{ id = 356, key = "FISHING", spell = 7620, kind = "fish", en = "Fishing" },
	{ id = 171, key = "ALCHEMY", spell = 2259, kind = "craft", en = "Alchemy", partner = 182 },
	{ id = 164, key = "BLACKSMITHING", spell = 2018, kind = "craft", en = "Blacksmithing", partner = 186 },
	{ id = 333, key = "ENCHANTING", spell = 7411, kind = "craft", en = "Enchanting", partner = 197 },
	{ id = 202, key = "ENGINEERING", spell = 4036, kind = "craft", en = "Engineering", partner = 186 },
	{ id = 165, key = "LEATHERWORKING", spell = 2108, kind = "craft", en = "Leatherworking", partner = 393 },
	{ id = 197, key = "TAILORING", spell = 3908, kind = "craft", en = "Tailoring", partner = 333 },
	{ id = 185, key = "COOKING", spell = 2550, kind = "craft", en = "Cooking", partner = 356 },
	{ id = 129, key = "FIRST_AID", spell = 3273, kind = "craft", en = "First Aid" },
}
P.BY_ID = {}
for _, l in ipairs(P.LINES) do P.BY_ID[l.id] = l end

-- as combinações: as duas e o porquê (L.COMBO_*)
P.COMBOS = {
	{ 186, 164, "MINE_BS" }, { 186, 202, "MINE_ENG" }, { 182, 171, "HERB_ALCH" }, { 393, 165, "SKIN_LW" },
	{ 197, 333, "TAIL_ENCH" }, { 182, 186, "HERB_MINE" }, { 182, 393, "HERB_SKIN" }, { 186, 393, "MINE_SKIN" },
	{ 356, 185, "FISH_COOK" },
}
-- os treinos: até onde cada um vai, de que skill e de que nível
P.RANKS = {
	{ cap = 75, at = 1, lvl = 5, key = "APPRENTICE" }, { cap = 150, at = 50, lvl = 10, key = "JOURNEYMAN" },
	{ cap = 225, at = 125, lvl = 20, key = "EXPERT" }, { cap = 300, at = 200, lvl = 35, key = "ARTISAN" },
}
-- as zonas iniciais e capitais da outra facção: fora da rota de coleta
P.ENEMY = {
	H = { ["Elwynn Forest"] = true, ["Dun Morogh"] = true, ["Teldrassil"] = true, ["Stormwind City"] = true,
		["Ironforge"] = true, ["Darnassus"] = true },
	A = { ["Durotar"] = true, ["Mulgore"] = true, ["Tirisfal Glades"] = true, ["Orgrimmar"] = true,
		["Thunder Bluff"] = true, ["Undercity"] = true },
}
P.LOOP_SPOTS = 12       -- pontos do circuito de coleta
P.LOOP_TIMES = 3        -- voltas no guia (o passo some quando o skill chega)
P.CHUNK = 5             -- pontos de skill por decisão da receita

local floor, max, min, huge = math.floor, math.max, math.min, math.huge

-- "xxyy..." (2 letras base 36, x10) -> { { x, y } }
function P.Decode(s)
	local out = {}
	for i = 1, #(s or "") - 3, 4 do
		out[#out + 1] = { tonumber(s:sub(i, i + 1), 36) / 10, tonumber(s:sub(i + 2, i + 3), 36) / 10 }
	end
	return out
end

local function count(s) return floor(#(s or "") / 4) end

-- a chance de subir no nó (coleta): laranja até +25, depois cai até o cinza em +100
function P.NodeChance(req, s)
	req = max(req or 1, 1)
	if s < req then return 0 end
	if s < req + 25 then return 1 end
	if s >= req + 100 then return 0 end
	return (req + 100 - s) / 75
end

-- a chance de subir na receita: laranja até o amarelo; do amarelo ao cinza, cai em linha
function P.Chance(rc, s)
	if s < rc.min or s >= rc.g then return 0 end
	if s < rc.y then return 1 end
	return (rc.g - s) / (rc.g - rc.y)
end

-- o skill para esfolar uma fera do nível L
function P.SkinReq(L)
	if L <= 10 then return 1 end
	if L <= 20 then return (L - 10) * 10 end
	return L * 5
end

-- os pontos de corte entre `from` e `to`: os dados (`extra`) e os treinos
local function cortes(from, to, extra)
	local set, out = { [from] = true, [to] = true }, {}
	for _, r in ipairs(P.RANKS) do if r.cap > from and r.cap < to then set[r.cap] = true end end
	for _, v in ipairs(extra or {}) do if v > from and v < to then set[v] = true end end
	for v in pairs(set) do out[#out + 1] = v end
	table.sort(out)
	return out
end

-- Por faixa, a zona de maior valor: Σ (pontos na zona × chance) de cada fonte ("nó") disponível no meio da faixa.
-- `fontes` = { { n, req, z = { [zona] = pontos } } }; opts = { fac, sameCont(zona) -> bool, level }
local function porFaixa(fontes, from, to, opts, extra)
	local cs = cortes(from, to, extra)
	local out = {}
	for i = 1, #cs - 1 do
		local a, b = cs[i], cs[i + 1]
		local mid = (a + b) / 2
		local score, quem = {}, {}
		for _, f in ipairs(fontes) do
			local ch = f.req <= a and P.NodeChance(f.req, mid) or 0
			if ch > 0 then
				for z, pts in pairs(f.z) do
					if not (opts.fac and P.ENEMY[opts.fac] and P.ENEMY[opts.fac][z]) then
						local v = count(pts) * ch * ((opts.sameCont and not opts.sameCont(z)) and 0.6 or 1)
						score[z] = (score[z] or 0) + v
						quem[z] = quem[z] or {}
						quem[z][#quem[z] + 1] = { f = f, n = count(pts) }
					end
				end
			end
		end
		local best
		for z, v in pairs(score) do
			if not best or v > score[best] or (v == score[best] and z < best) then best = z end
		end
		local last = out[#out]
		local mesmos = false                         -- junta à faixa de antes só com os mesmos nós na mesma zona
		if best and last and last.zone == best and #last.fontes == #quem[best] then
			local tinha = {}
			for _, q in ipairs(last.fontes) do tinha[q.f] = true end
			mesmos = true
			for _, q in ipairs(quem[best]) do if not tinha[q.f] then mesmos = false end end
		end
		if mesmos then
			last.to = b
		elseif best then
			table.sort(quem[best], function(x, y) return x.n > y.n end)
			out[#out + 1] = { from = a, to = b, zone = best, fontes = quem[best], score = score[best] }
		else
			out[#out + 1] = { from = a, to = b, none = true }
		end
	end
	return out
end

-- Mineração/Herborismo: `nodes` = ns.profNodes[linha] ({ n, s, z })
function P.GatherPlan(nodes, from, to, opts)
	local fontes, ex = {}, {}
	for _, n in ipairs(nodes or {}) do
		fontes[#fontes + 1] = { n = n.n, req = max(n.s, 1), z = n.z }
		ex[#ex + 1] = max(n.s, 1)
	end
	return porFaixa(fontes, from, to, opts or {}, ex)
end

-- Esfolar: as feras até 3 níveis acima do jogador (`opts.level`) — a faixa toda dela
function P.SkinPlan(feras, from, to, opts)
	opts = opts or {}
	local fontes, ex = {}, {}
	for _, f in ipairs(feras or {}) do
		-- a fera amiga da facção do jogador (`a`: os grifos Wildhammer, para a Aliança) não se ataca
		if (not opts.level or f.hi <= opts.level + 3) and not (opts.fac and f.a == opts.fac) then
			local req = P.SkinReq(f.hi)
			fontes[#fontes + 1] = { n = f.n, req = req, z = f.z, lo = f.lo, hi = f.hi }
		end
	end
	for v = 25, 275, 25 do ex[#ex + 1] = v end
	return porFaixa(fontes, from, to, opts, ex)
end

-- Pesca: a zona de maior nível sem escapar peixe (nível dela + 95 até o skill; as de -70 sempre), com cardumes
-- os pontos de pesca da zona que servem à facção `fc`: os cardumes e os NPCs neutros (p) e, sem cardume, os NPCs
-- dela (pA/pH: a vila da outra facção — Shadowprey, Southshore — não)
function P.FishPoints(f, fc) return (f.p or "") .. (fc and f["p" .. fc] or "") end

function P.FishPlan(fish, from, to, opts)
	opts = opts or {}
	local out = {}
	local cs = cortes(from, to, { 25, 75, 150, 225 })
	for i = 1, #cs - 1 do
		local a, b = cs[i], cs[i + 1]
		local best, bz
		for z, f in pairs(fish or {}) do
			local pts = P.FishPoints(f, opts.fac)
			local ok = (f.r == -70 or f.r + 95 <= a) and count(pts) > 0
				and not (opts.fac and P.ENEMY[opts.fac] and P.ENEMY[opts.fac][z])
			if ok then
				local k = { f.r, (opts.sameCont and opts.sameCont(z)) and 1 or 0, count(pts) }
				if not best or k[1] > best[1] or (k[1] == best[1] and (k[2] > best[2]
					or (k[2] == best[2] and (k[3] > best[3] or (k[3] == best[3] and z < bz))))) then
					best, bz = k, z
				end
			end
		end
		local last = out[#out]
		if bz and last and last.zone == bz then last.to = b
		else out[#out + 1] = { from = a, to = b, zone = bz, none = bz == nil } end
	end
	return out
end

-- O circuito numa zona: os pontos em células de 4 unidades, as `k` mais cheias, na ordem do vizinho mais perto e
-- melhorada trocando trechos (2-opt). -> { { x, y, n } }
function P.Loop(pts, k)
	k = k or P.LOOP_SPOTS
	local cel = {}
	for _, p in ipairs(pts) do
		local key = floor(p[1] / 4) .. ":" .. floor(p[2] / 4)
		local c = cel[key]
		if not c then c = { x = 0, y = 0, n = 0, key = key }; cel[key] = c end
		c.x, c.y, c.n = c.x + p[1], c.y + p[2], c.n + 1
	end
	local lista = {}
	for _, c in pairs(cel) do lista[#lista + 1] = { x = c.x / c.n, y = c.y / c.n, n = c.n, key = c.key } end
	table.sort(lista, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.key < b.key end)
	while #lista > k do table.remove(lista) end
	if #lista <= 2 then return lista end
	local function d(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end
	local ord, usado = { lista[1] }, { [1] = true }
	for _ = 2, #lista do
		local cur, best, bd = ord[#ord], nil, huge
		for i, c in ipairs(lista) do
			if not usado[i] and d(cur, c) < bd then best, bd = i, d(cur, c) end
		end
		usado[best] = true
		ord[#ord + 1] = lista[best]
	end
	local n, melhorou = #ord, true
	local voltas = 0
	while melhorou and voltas < 20 do
		melhorou, voltas = false, voltas + 1
		for i = 1, n - 1 do
			for j = i + 1, n do
				local a, b, c, e = ord[i], ord[i + 1], ord[j], ord[j % n + 1]
				if b ~= c and d(a, c) + d(b, e) < d(a, b) + d(c, e) - 1e-9 then
					local lo, hi = i + 1, j
					while lo < hi do ord[lo], ord[hi] = ord[hi], ord[lo]; lo, hi = lo + 1, hi - 1 end
					melhorou = true
				end
			end
		end
	end
	return ord
end

-- Criação: de `from` a `to`, a cada CHUNK pontos a receita de menor custo esperado (custo ÷ chance) entre as que se
-- aprendem (a do treinador — se `taught(rc)`, um treinador da facção a ensina —, a de item que o jogador já sabe:
-- `known(id)`, ou a de item à venda: `buyable(rc)`, que custa BUY_FACTOR× — a ida ao vendedor); `cost(rc)` -> custo
-- de uma vez ou nil. Cada vez ainda custa `CRAFT_COST` (o tempo de criar e de juntar): sem ele, a receita de 2 pedras
-- seguia até 8% de chance (118 vezes para 10 pontos).
-- -> { { rc, from, to, n (vezes), parts (as vezes de cada ponto), buy (comprar a receita) } }, e o skill onde parou
-- sem receita (ou nil)
P.BUY_FACTOR = 1.5
P.CRAFT_COST = 50
function P.CraftPlan(recipes, from, to, cost, known, buyable, taught, tools)
	local steps, s = {}, from
	while s < to do
		local best, bc
		for _, rc in ipairs(recipes or {}) do
			local sabe = (rc.src == 0 and (rc.a or not taught or taught(rc))) or (known and known(rc.id))
			-- a ferramenta que a receita pede (`tl`): o jogador tem, um vendedor vende ou a linha cria nesse skill
			if rc.min <= s and rc.g > s and (sabe or (buyable and buyable(rc))) and not (tools and not tools(rc, s)) then
				local c = cost(rc)
				if c and not sabe then c = c * P.BUY_FACTOR end
				if c then
					local e, ok, pts = 0, true, 0
					for k = s, min(s + P.CHUNK - 1, to - 1, rc.g - 1) do      -- até o cinza: a faixa encurta
						local p = P.Chance(rc, k)
						if p <= 0 then ok = false; break end
						e, pts = e + (c + P.CRAFT_COST) / p, pts + 1
					end
					e = pts > 0 and e / pts or huge            -- por ponto: a faixa curta não sai mais barata
					if ok and (not bc or e < bc or (e == bc and rc.id < best.id)) then best, bc = rc, e end
				end
			end
		end
		if not best then return steps, s end
		local t = min(s + P.CHUNK, to, best.g)
		local n, parts = 0, {}
		for k = s, t - 1 do
			local p = P.Chance(best, k)
			-- vezes até subir 1 ponto: geométrica, média 1/p e variância (1-p)/p² (para a margem dos lotes)
			n, parts[#parts + 1] = n + 1 / p, { from = k, to = k + 1, n = 1 / p, v = (1 - p) / (p * p) }
		end
		local last = steps[#steps]
		if last and last.rc == best then
			last.to, last.n = t, last.n + n
			for _, p in ipairs(parts) do last.parts[#last.parts + 1] = p end
		else
			local comprou = false                      -- a receita comprada antes não se compra de novo
			for _, st in ipairs(steps) do if st.rc == best then comprou = true end end
			steps[#steps + 1] = { rc = best, from = s, to = t, n = n, parts = parts,
				buy = not comprou and best.src ~= 0 and not (known and known(best.id)) or nil }
		end
		s = t
	end
	for _, st in ipairs(steps) do st.n = math.ceil(st.n - 1e-9) end
	return steps, nil
end

-- Lotes que cabem na bolsa (#149): o material de um passo inteiro (166 receitas = 1660 barras) não cabe, e o `collect`
-- conta a bolsa. O passo se parte ponto a ponto (`parts`), juntando enquanto os reagentes e o que se cria num lote
-- ocupam até `P.BAG_SLOTS` espaços (pilha do ProfData: `ps` do item feito, a 5ª do reagente; sem ela, 20 — a capa
-- não empilha: 71 capas não cabem). Cada lote: { from, to, n, v }. As vezes do lote têm margem: média + MARGIN_SD
-- desvios (a soma das geométricas de cada ponto) — com a média, faltava material em 1 lote de cada 3; o que sobra
-- serve ao lote seguinte da mesma receita (o `collect` conta a bolsa).
P.BAG_SLOTS = 16
P.MARGIN_SD = 1
local function vezes(n, v) return math.ceil(n + math.sqrt(v or 0) * P.MARGIN_SD - 1e-9) end
function P.Slots(rc, n)
	local slots = 0
	for i = 1, #rc.r - 1, 2 do
		local d = ns.profReagents and ns.profReagents[rc.r[i]]
		slots = slots + math.ceil(rc.r[i + 1] * n / (d and d[5] or 20) - 1e-9)
	end
	if rc.item and rc.item ~= 0 then slots = slots + math.ceil((rc.c or 1) * n / (rc.ps or 20) - 1e-9) end
	return slots
end
function P.Batches(step, maxSlots)
	local out, cur = {}, nil
	for _, p in ipairs(step.parts or { step }) do
		if cur and P.Slots(step.rc, vezes(cur.n + p.n, cur.v + (p.v or 0))) <= maxSlots then
			cur.to, cur.n, cur.v = p.to, cur.n + p.n, cur.v + (p.v or 0)
		else
			cur = { from = p.from, to = p.to, n = p.n, v = p.v or 0 }
			out[#out + 1] = cur
		end
	end
	for _, b in ipairs(out) do b.n = vezes(b.n, b.v) end
	return out
end
-- as vezes do passo inteiro (a página): uma margem só — a sobra de cada lote serve ao seguinte (o `collect` conta a
-- bolsa), então a soma das margens dos lotes não se compra
function P.Total(step)
	local n, v = 0, 0
	for _, p in ipairs(step.parts or { step }) do n, v = n + p.n, v + (p.v or 0) end
	return vezes(n, v)
end

-- os reagentes de um passo: { [item] = quantidade }
function P.Reagents(step)
	local out = {}
	local r = step.rc.r
	for i = 1, #r - 1, 2 do out[r[i]] = (out[r[i]] or 0) + r[i + 1] * step.n end
	return out
end

-- o treino que falta para seguir de `s` com o máximo `maxRank` -> o rank (P.RANKS) ou nil
function P.TrainNeeded(s, maxRank)
	for _, r in ipairs(P.RANKS) do
		if s >= r.at and (maxRank or 0) < r.cap and s < r.cap then return r end
	end
	return nil
end

local function clean(s) return (tostring(s or ""):gsub("[#|\r\n]", "")) end

-- O guia: `itens` = a lista de passos { kind, ... } que P.Build monta; `id` = a linha da perícia
function P.Body(id, itens)
	-- juntar mais (`ifless`): o passo só aparece com menos que o pedido na bolsa (não fica na fila "a seguir"
	-- enquanto o material do lote dura)
	-- a ferramenta (`sem`): o passo sai com qualquer item que serve na bolsa
	local out = {}
	local function add(s) out[#out + 1] = s end
	local function so(it)
		local t = {}
		if it.to then t[#t + 1] = ("skill(%d)<%d"):format(id, it.to) end
		if it.ifless then t[#t + 1] = ("not hasitem(%d,%d)"):format(it.item, it.n) end
		for _, r in ipairs(it.need or {}) do t[#t + 1] = ("hasitem(%d,%d)"):format(r[1], r[2]) end
		for _, x in ipairs(it.sem or {}) do t[#t + 1] = ("not hasitem(%d)"):format(x) end
		if #t > 0 then add("  only " .. table.concat(t, " ")) end
	end
	for _, it in ipairs(itens) do
		if it.kind == "train" or it.kind == "learn" then
			add("step")
			if it.note then add("  note " .. clean(it.note)) end
			add(("  talk %s##%d |goto %s %.2f,%.2f |complete %s"):format(clean(it.n), it.npc, it.zone, it.x, it.y,
				it.kind == "learn" and ("skill(%d)>=1"):format(id) or ("skillmax(%d)>=%d"):format(id, it.cap)))
		elseif it.kind == "loop" then
			for _ = 1, P.LOOP_TIMES do
				for _, p in ipairs(it.pts) do
					add("step")
					add(("  only skill(%d)<%d"):format(id, it.to))
					add("  note " .. clean(it.note))
					add(("  goto %s %.2f,%.2f"):format(it.zone, p.x, p.y))
				end
			end
			-- as voltas acabaram e o skill não chegou: o passo espera aqui (só anda com o skill)
			local p = it.pts[1]
			if p then
				add("step")
				add(("  only skill(%d)<%d"):format(id, it.to))
				add("  note " .. clean(it.note))
				add(("  goto %s %.2f,%.2f |complete skill(%d)>=%d"):format(it.zone, p.x, p.y, id, it.to))
			end
		elseif it.kind == "buy" then
			add("step")
			so(it)
			if it.note then add("  note " .. clean(it.note)) end
			add(("  buy %d %s##%d%s%s"):format(it.n, clean(it.name), it.item,
				it.zone and (" |goto %s %.2f,%.2f"):format(it.zone, it.x, it.y) or "",
				it.spell and (" |complete knows(%d)"):format(it.spell) or ""))
		elseif it.kind == "collect" then
			add("step")
			so(it)
			if it.note then add("  note " .. clean(it.note)) end
			add(("  collect %d %s##%d%s"):format(it.n, clean(it.name), it.item,
				it.zone and it.x and (" |goto %s %.2f,%.2f"):format(it.zone, it.x, it.y) or ""))
		elseif it.kind == "learnrc" then              -- aprender a receita no treinador
			add("step")
			so(it)
			add("  note " .. clean(it.note))
			add(("  talk %s##%d |goto %s %.2f,%.2f |complete knows(%d)"):format(clean(it.n), it.npc, it.zone, it.x,
				it.y, it.spell))
		elseif it.kind == "craft" then
			-- sem o material de uma vez (`need`), o passo sai sozinho: o guia segue para o de juntar mais
			-- a ferramenta criada (`tool`): o passo acaba com ela na bolsa, não com o skill
			add("step")
			so(it)
			if it.note then add("  note " .. clean(it.note)) end
			add(("  craft %d× %s |complete %s"):format(it.n, clean(it.name), it.tool and ("hasitem(%d)"):format(it.tool)
				or ("skill(%d)>=%d"):format(id, it.to)))
		end
	end
	return table.concat(out, "\n")
end

--------------------------------------------------------------------------------
-- No jogo
--------------------------------------------------------------------------------
if not ns.On then return end

local L = ns.L
local UI = ns.UI

local function fac() return UnitFactionGroup("player") == "Horde" and "H" or "A" end
-- o reagente que um vendedor da facção do jogador vende (ns.profReagents[item][2]: 1 das duas; "A"/"H" de uma só —
-- o Thunder Ale, só a Aliança)
local function deVendedor(r) return r ~= nil and (r[2] == 1 or r[2] == fac()) end
-- quantos o jogador tem (bolsa e equipado), lido na hora
local function contar(item)
	local f = (C_Item and C_Item.GetItemCount) or GetItemCount
	return f and (f(item) or 0) or 0
end

-- o nome da profissão no cliente (o feitiço dela) e em inglês e no idioma do addon
local function nomes(line)
	local t = { [line.en:lower()] = true }
	local n = ns.SpellName and ns.SpellName(line.spell)
	if n then t[n:lower()] = true end
	local l = rawget(L, "PROF_" .. line.key)
	if l then t[l:lower()] = true end
	return t
end

-- o skill e o máximo da linha `id` (nil se não aprendida)
function P.Skill(id)
	local line = P.BY_ID[id]
	if not (line and ns.NumSkillLines) then return nil end
	-- pela linha direto (não depende do cabeçalho aberto na lista); sem a API, pela lista
	if ns.SkillLineByID then
		local ok, info = pcall(ns.SkillLineByID, id)
		if ok and type(info) == "table" and (info.maxRank or 0) > 0 then return info.rank or 0, info.maxRank end
	end
	local ns_ = nomes(line)
	local porNome
	for i = 1, ns.NumSkillLines() or 0 do
		local info = ns.SkillLine(i)
		if info and not info.isHeader then
			-- pelo id da linha (qualquer idioma); sem ele, pelo nome
			if info.skillID == id or info.skillLineID == id then
				return info.rank or 0, info.maxRank or info.max or info.skillMaxRank or 0
			end
			if not porNome and not (info.skillID or info.skillLineID) and info.name and ns_[info.name:lower()] then
				porNome = info
			end
		end
	end
	if porNome then return porNome.rank or 0, porNome.maxRank or porNome.max or porNome.skillMaxRank or 0 end
	return nil
end
ns.ProfSkill = P.Skill          -- as condições do guia: skill(id), skillmax(id)

local function lugarDe(lista)
	-- o NPC mais perto do jogador (no mesmo continente; senão, o primeiro; o de dentro de instância ou da terra
	-- inicial da outra facção por último)
	local T = ns.Travel
	local from = T and T.PlayerWorld()
	local best, bd
	for _, e in ipairs(lista or {}) do
		local w = T and T.World(e.zone, e.x, e.y)
		local d = (w and from and w.c == from.c) and ((w.x - from.x) ^ 2 + (w.y - from.y) ^ 2) or 1e12
		-- dentro de instância (Annora, em Uldaman, nível 37–47) ou na terra inicial da outra facção (o neutro de
		-- Mulgore, Twizwick, para a Aliança): só se ninguém mais no continente serve
		local inimiga = P.ENEMY[fac()]
		if e.inst or (inimiga and inimiga[e.zone]) then d = d + 1e11 end
		if not best or d < bd then best, bd = e, d end
	end
	return best
end

-- o treinador que ensina o rank (ns.profTeachers: os ranks que cada um ensina — o Drakk Stonehand só o de Artesão —,
-- da facção); sem nenhum nos dados, para aprender, o da lista de serviços (Trainers.lua)
local function daORank(e, cap)
	for _, c in ipairs(e.rk or {}) do if c == cap then return true end end
	return false
end
local function treinador(line, rank)
	local ok, f = {}, fac()
	for _, e in ipairs(ns.profTeachers and ns.profTeachers[line.id] or {}) do
		if e.f:find(f, 1, true) and daORank(e, rank.cap) then ok[#ok + 1] = e end
	end
	if #ok == 0 and rank.key == "APPRENTICE" then
		local t = ns.profTrainers and ns.profTrainers[line.en]
		ok = t and t[UnitFactionGroup("player")] or ok
	end
	return lugarDe(ok)
end

local function sameCont()
	local T = ns.Travel
	local from = T and T.PlayerWorld()
	return function(zone)
		local w = from and T.World(zone, 50, 50)
		return not from or not w or w.c == from.c
	end
end

-- o preço de um item: vendedor (o de venda x4), a AH (Auctionator) ou nil
local function precoAH(item)
	local A = _G.Auctionator
	local api = A and A.API and A.API.v1
	if api and api.GetAuctionPriceByItemID then
		local ok, v = pcall(api.GetAuctionPriceByItemID, ADDON, item)
		if ok and type(v) == "number" and v > 0 then return v end
	end
	return nil
end

local function sabeReceita(sp) return (IsPlayerSpell and IsPlayerSpell(sp)) or (ns.IsSpellKnown(sp) and true) end

-- De onde tirar cada reagente: "gather" (o jogador tem a coleta), "vendor", "ah" ou "?" -> fonte, custo por unidade.
-- O custo segue o valor do item (a AH; sem ela, o preço de vendedor = 4× o de venda do ProfData): colher custa
-- `GATHER_FACTOR` dele (é tempo, não ouro) — de graça, a barra de cobre deixava a receita ir até o cinza (#149).
P.GATHER_FACTOR = 0.5
function P.Source(item, skills)
	local r = ns.profReagents and ns.profReagents[item]
	local fonte = r and r[3] or ""
	local kind, req, sp = fonte:match("^(%a+):[^:]*:?(%d*):?(%d*)$")
	req, sp = tonumber(req) or 1, tonumber(sp)
	-- a parceira com skill para colher (o nó, o couro) ou fundir (e o feitiço, a fundição de quest)
	local function sabe(linha) return skills[linha] ~= nil and skills[linha].s >= req end
	local ah = precoAH(item)
	local venda = r and r[4] or 0
	if venda <= 0 then venda = select(11, ns.ItemInfo(item)) or 0 end
	if deVendedor(r) then return "vendor", venda > 0 and venda * 4 or 50 end
	local valor = ah or (venda > 0 and venda * 4) or 100
	local c
	if kind == "smelt" then
		-- a fundição (`ns.profSmelt`): a que vem com a Mineração, a do treinador (a rota a ensina) ou a de quest sabida;
		-- o custo é o do que entra — o minério colhido, a barra fundida, o carvão do vendedor — por barra que sai (o
		-- bronze pede cobre e estanho; o aço, ferro e carvão)
		local f = ns.profSmelt and ns.profSmelt[item]
		if f and sabe(186) and (f.a or f.t or sabeReceita(f.sp)) then
			c = 0
			for i = 1, #f.r - 1, 2 do
				local fe, v, colhe = P.Source(f.r[i], skills)
				if fe ~= "vendor" and not colhe then c = nil; break end
				c = c + v * f.r[i + 1]
			end
			c = c and max(1, c / (f.c or 1))
		end
	elseif (kind == "m" and sabe(186)) or (kind == "h" and sabe(182)) or (kind == "s" and sabe(393))
		or (kind == "f" and sabe(356)) then
		c = max(1, valor * P.GATHER_FACTOR)
	end
	-- o 3º valor: dá para colher (ou fundir) — até 10 prata, comprar sai melhor que ir colher (só o lugar muda; o
	-- custo é o mesmo, sem salto nos 10 prata)
	if c then
		if ah and ah <= 1000 then return "ah", c, true end
		return "gather", c, true
	end
	if ah then return "ah", ah end
	return "?", valor * 2
end

local function custo(skills)
	local cache = {}
	return function(rc)
		local c = cache[rc]
		if c then return c end
		c = 0
		for i = 1, #rc.r - 1, 2 do
			local _, v = P.Source(rc.r[i], skills)
			c = c + v * rc.r[i + 1]
		end
		cache[rc] = c
		return c
	end
end

local function minhasPericias()
	local out = {}
	for _, l in ipairs(P.LINES) do
		local s, m = P.Skill(l.id)
		if s then out[l.id] = { s = s, m = m } end
	end
	return out
end

-- o melhor lugar de coleta de um nó para o reagente (a zona com mais pontos dele no continente)
local function lugarDoNo(linha, nome)
	for _, n in ipairs(ns.profNodes and ns.profNodes[linha] or {}) do
		if n.n == nome then
			-- o mesmo continente antes (o outro só sem nenhuma zona aqui): o Leste tem muito mais pontos
			local cont, best, bc, bk = sameCont(), nil, -1, -1
			for z, pts in pairs(n.z) do
				local c, k = count(pts), cont(z) and 1 or 0
				if not (P.ENEMY[fac()] and P.ENEMY[fac()][z]) and c > 0 and (k > bk or (k == bk and c > bc)) then
					best, bc, bk = z, c, k
				end
			end
			local lp = best and P.Loop(P.Decode(n.z[best]), 1)[1]
			return best, lp
		end
	end
end

-- onde pescar o peixe (ns.profFishFor; o loot como no cmangos: a subzona com loot próprio troca o da zona, o cardume
-- tem o dele): o lugar que a Pesca do jogador pesca sem escapar (o nível + 95; o teto de 300 só sem outro) antes, o
-- continente depois, e o de mais chance por lançamento; fora a terra inicial da outra facção e a vila dela. O ponto,
-- só o do cardume (na água aberta e na subzona, o mapa não diz onde: a nota diz) -> zona, ponto, nota
local function lugarDaPesca(item, skill)
	local cont, inimiga, f = sameCont(), P.ENEMY[fac()], fac()
	local best, bk
	for _, o in ipairs(ns.profFishFor and ns.profFishFor[item] or {}) do
		if not (inimiga and inimiga[o.z]) and (not o.f or o.f == f) then
			-- o teto de 300 só como último caso: o lugar de nível 330 (+95 = 425) não pesca no 300
			local k = (skill >= o.r + 95 and 4 or 0) + (skill >= min(300, max(1, o.r + 95)) and 2 or 0)
				+ (cont(o.z) and 1 or 0)
			if not bk or k > bk or (k == bk and o.p > best.p) then best, bk = o, k end
		end
	end
	if not best then return end
	local z = ns.LocalizedZone(best.z)
	local nota = best.pool and L.PROF_FISH_POOL:format(best.pool, z) or best.sub and L.PROF_FISH_IN:format(best.sub, z)
		or best.fora and L.PROF_FISH_ZONE_BUT:format(z, table.concat(best.fora, ", ")) or L.PROF_FISH_ZONE:format(z)
	return best.z, best.pts and P.Loop(P.Decode(best.pts), 1)[1], nota
end

-- os treinadores da facção que ensinam a receita (ns.profTeachers ∩ rc.t)
local function ensina(t, rc)
	for _, e in ipairs(rc.t or {}) do if e == t.id then return true end end
	return false
end
local function ensinam(linha, rc)
	local out, f = {}, fac()
	for _, e in ipairs(ns.profTeachers and ns.profTeachers[linha] or {}) do
		if e.f:find(f, 1, true) and ensina(e, rc) then out[#out + 1] = e end
	end
	return out
end

-- a receita que o jogador sabe; a de item à venda num vendedor da facção dele
local function vendedores(rc)
	local ri = rc.sv and ns.profRecipeItems and ns.profRecipeItems[rc.src]
	local out, f = {}, fac()
	for _, v in ipairs(ri and ri.v or {}) do if v.f:find(f, 1, true) then out[#out + 1] = v end end
	return out
end
local function aVenda(rc) return #vendedores(rc) > 0 end

-- O plano inteiro da linha `id`: { itens (para o guia), linhas (para a página), stuck } — do skill de agora até 300
function P:Build(id)
	local line = P.BY_ID[id]
	local skills = minhasPericias()
	local cur = skills[id]
	local s, m = cur and cur.s or 0, cur and cur.m or 0
	local itens, linhas = {}, {}
	local lvl = UnitLevel("player") or 1
	-- o treino (ou aprender): no treinador mais perto que ensina o rank; os especiais do ProfData (ns.profSpecial):
	-- o livro de Especialista, a quest de Artesão. `treinouCom`: o treinador e o passo do último treino (o jogador
	-- está ali: a receita logo depois, se ele a ensina, é com ele)
	local treinouCom
	local function treino(rank, aprender)
		local rk = L["PROF_RANK_" .. rank.key]
		local t, nota, titulo, glifo = treinador(line, rank), nil, L.PROF_TRAIN:format(rk), "treinador"
		local esp = ns.profSpecial and ns.profSpecial[id] and ns.profSpecial[id][rank.key]
		local quem = esp and esp[fac()]
		if quem then
			t = quem
			if esp.k == "book" then
				nota, titulo, glifo = L.PROF_BOOK:format(esp.b), L.PROF_BOOK_T:format(rk, esp.b), "livro"
			else
				nota, titulo, glifo = L.PROF_QUEST:format(quem.qn), L.PROF_QUEST_T:format(rk, quem.qn), "bandeira"
			end
		end
		if not t then
			linhas[#linhas + 1] = { title = titulo, sub = L.PROF_NO_TRAINER, glyph = "relogio" }
			return
		end
		if t.inst then nota = (nota and (nota .. " ") or "") .. L.PROF_INSIDE:format(t.inst) end
		-- o nível: o do rank no treinador; o do livro ou da quest no especial (o Expert Cookbook não pede nenhum)
		local nivel = quem and (esp.lvl or 0) or rank.lvl
		if nivel > lvl then nota = (nota and (nota .. " ") or "") .. L.PROF_TRAIN_LVL:format(nivel) end
		itens[#itens + 1] = { kind = aprender and "learn" or "train", n = t.n, npc = t.id or t.npc, zone = t.zone,
			x = t.x, y = t.y, cap = rank.cap, note = nota }
		treinouCom = not quem and { t = t, it = itens[#itens] } or nil
		local sub = ("%s · %s"):format(t.n, ns.LocalizedZone(t.zone))
		if t.inst then sub = sub .. " · " .. t.inst end
		linhas[#linhas + 1] = { title = titulo, sub = sub, glyph = glifo }
	end
	if not cur then treino(P.RANKS[1], true); s = 1 end
	-- as faixas de treino: em cada uma, o treino que falta e o plano da profissão
	-- o que a rota já faz o jogador aprender ou comprar (vale para as faixas seguintes)
	local aprendeu = {}
	local function sabeAqui(sp) return aprendeu[sp] or sabeReceita(sp) end
	-- o material de `vezesN` criações de `rc`, até o skill `ate` (`pre`: o aviso antes da nota da fonte; `ifless`:
	-- o juntar mais; `sem`: o da ferramenta, que sai com ela na bolsa)
	local ferramenta                      -- (abaixo) a ferramenta: a de colher o material da parceira também
	-- A barra fundida (`ns.profSmelt`, a dela e as que entram nela — o bronze pede o estanho; o aço, o ferro): aprender
	-- no treinador de Mineração as do treinador que o jogador não sabe, comprar o que entra do vendedor (o carvão); o
	-- minério, a parceira colhe. `cadeia` anda a barra até o minério: as fundições a ensinar, o que comprar (e quanto)
	-- e os minérios (o item e o nó).
	local function cadeia(barra, q, ensinar, comprar, minas)
		local f = ns.profSmelt and ns.profSmelt[barra]
		if not f then return end
		if f.t and not sabeAqui(f.sp) then ensinar[#ensinar + 1] = f end
		local vezesF = math.ceil(q / (f.c or 1) - 1e-9)
		for i = 1, #f.r - 1, 2 do
			local it, k = f.r[i], f.r[i + 1]
			local rr = ns.profReagents and ns.profReagents[it]
			local tipo, no = ((rr and rr[3]) or ""):match("^(%a+):([^:]+)")
			if deVendedor(rr) then comprar[it] = (comprar[it] or 0) + vezesF * k
			elseif tipo == "m" then minas[#minas + 1] = { it, no }
			else cadeia(it, vezesF * k, ensinar, comprar, minas) end
		end
	end
	-- as fundições a ensinar, numa visita: o treinador de Mineração da facção que ensina todas (senão, cada uma no
	-- mais perto que a ensina)
	local function ensinarFundicoes(ensinar, ate, sem)
		local f0, falta, visto = fac(), {}, {}
		for _, f in ipairs(ensinar) do
			if not visto[f.sp] and not sabeAqui(f.sp) then visto[f.sp] = true; falta[#falta + 1] = f end
		end
		local function quem(lista)
			local out = {}
			for _, e in ipairs(ns.profTeachers[186] or {}) do
				local todas = e.f:find(f0, 1, true) ~= nil
				for _, f in ipairs(lista) do
					local ok = false
					for _, x in ipairs(f.t) do if x == e.id then ok = true end end
					todas = todas and ok
				end
				if todas then out[#out + 1] = e end
			end
			return lugarDe(out)
		end
		local todas = #falta > 0 and quem(falta)
		for _, f in ipairs(falta) do
			local e = todas or quem({ f })
			if e then
				aprendeu[f.sp] = true
				local nota, sub = L.PROF_LEARN_SMELT:format(f.n), ("%s · %s"):format(e.n, ns.LocalizedZone(e.zone))
				if e.inst then nota, sub = nota .. " " .. L.PROF_INSIDE:format(e.inst), sub .. " · " .. e.inst end
				itens[#itens + 1] = { kind = "learnrc", spell = f.sp, n = e.n, npc = e.id, zone = e.zone, x = e.x,
					y = e.y, to = ate, note = nota, sem = sem }
				linhas[#linhas + 1] = { title = L.PROF_LEARN_T:format(f.n), sub = sub, glyph = "treinador" }
			end
		end
	end
	-- a zona com todos os minérios da barra (a de maior mínimo entre eles: o bronze pede cobre e estanho — Durotar
	-- tem cobre e nenhum estanho), o mesmo continente antes; o ponto entre os nós de lá
	local function lugarDosNos(nos)
		local dados = {}
		for _, n in ipairs(ns.profNodes and ns.profNodes[186] or {}) do
			for _, x in ipairs(nos) do if n.n == x then dados[#dados + 1] = n; break end end
		end
		if #dados == 0 then return end
		local cont, best, bc, bk, f0 = sameCont(), nil, 0, -1, fac()
		for z in pairs(dados[1].z) do
			if not (P.ENEMY[f0] and P.ENEMY[f0][z]) then
				local m, k = huge, cont(z) and 1 or 0
				for _, n in ipairs(dados) do m = min(m, count(n.z[z])) end
				if m > 0 and (k > bk or (k == bk and m > bc)) then best, bc, bk = z, m, k end
			end
		end
		if not best then return lugarDoNo(186, nos[1]) end
		local pts = {}
		for _, n in ipairs(dados) do for _, p in ipairs(P.Decode(n.z[best])) do pts[#pts + 1] = p end end
		local lp = P.Loop(pts, 1)[1]
		return best, lp
	end
	-- o `collect` da barra: comprar o que entra do vendedor, e a nota (os minérios a minerar e fundir) e o lugar
	local function fundir(barra, n, ate, pre, ifless, sem)
		local ensinar, comprar, minas = {}, {}, {}
		cadeia(barra, n, ensinar, comprar, minas)
		ensinarFundicoes(ensinar, ate, sem)              -- (a de antes, em `materiais`, já ensinou: aqui, nada)
		local lista = {}
		for it, q in pairs(comprar) do lista[#lista + 1] = { it, q } end
		table.sort(lista, function(a, c) return a[1] < c[1] end)
		for _, e in ipairs(lista) do
			local rr = ns.profReagents[e[1]]
			itens[#itens + 1] = { kind = "buy", item = e[1], n = e[2], name = rr[1], to = ate,
				note = (pre and (pre .. " ") or "") .. L.PROF_MAT_VENDOR, ifless = ifless, sem = sem }
		end
		local nomes, nos, visto = {}, {}, {}
		for _, m in ipairs(minas) do
			if not visto[m[1]] then
				visto[m[1]] = true
				nomes[#nomes + 1] = ns.profReagents[m[1]][1]
				nos[#nos + 1] = m[2]
			end
		end
		if #nomes == 0 then return end
		local z, lp = lugarDosNos(nos)
		return (pre and (pre .. " ") or "") .. L.PROF_MAT_SMELT:format(table.concat(nomes, " + ")), z, lp
	end
	local function materiais(rc, ate, vezesN, pre, ifless, sem)
		local lista = {}
		for item, n in pairs(P.Reagents({ rc = rc, n = vezesN })) do lista[#lista + 1] = { item, n } end
		table.sort(lista, function(a, c) return a[1] < c[1] end)
		-- as fundições de todas as barras da receita numa visita (a Silvered Bronze Gauntlets: bronze e prata)
		local ensinar = {}
		for _, e in ipairs(lista) do
			if P.Source(e[1], skills) == "gather" then cadeia(e[1], e[2], ensinar, {}, {}) end
		end
		ensinarFundicoes(ensinar, ate, sem)
		for _, e in ipairs(lista) do
			local item, n = e[1], e[2]
			local onde = P.Source(item, skills)
			local r = ns.profReagents and ns.profReagents[item]
			local nome = r and r[1] or ("item:" .. item)
			local kind, no = (r and r[3] or ""):match("^(%a+):([^:]+)")
			local nota = onde == "gather" and (kind == "f" and L.PROF_MAT_FISH or L.PROF_MAT_GATHER)
				or onde == "vendor" and L.PROF_MAT_VENDOR or L.PROF_MAT_AH
			if pre then nota = pre .. " " .. nota end
			if onde == "gather" then
				local linha = kind == "m" and 186 or kind == "h" and 182 or nil
				-- minerar (o minério, a barra) pede a picareta; esfolar, a faca; pescar, a vara
				local parceira = (kind == "m" or kind == "smelt") and 186 or kind == "s" and 393
					or kind == "f" and 356 or nil
				local pt = parceira and ns.profLineTools and ns.profLineTools[parceira]
				if pt then ferramenta(pt) end
				local z, lp = nil, nil
				if kind == "smelt" then
					local nf
					nf, z, lp = fundir(item, n, ate, pre, ifless, sem)
					nota = nf or nota
				elseif linha then
					z, lp = lugarDoNo(linha, no)
				elseif kind == "f" then
					local nf
					z, lp, nf = lugarDaPesca(item, skills[356] and skills[356].s or 0)
					nota = nf and ((pre and (pre .. " ") or "") .. nf) or nota
				end
				itens[#itens + 1] = { kind = "collect", item = item, n = n, name = nome, zone = z, to = ate,
					x = lp and lp.x, y = lp and lp.y, note = nota, ifless = ifless, sem = sem }
			else
				itens[#itens + 1] = { kind = "buy", item = item, n = n, name = nome, to = ate, note = nota,
					ifless = ifless, sem = sem }
			end
		end
	end
	-- As ferramentas (#149): o cliente pede a ferramenta na bolsa para criar (o bastão rúnico, o martelo, a chave)
	-- e para colher (a picareta, a faca; a vara equipada). A rota compra a de vendedor; a que a linha cria, aprende,
	-- junta o material e cria uma. `tem`: o que a rota já deu ao jogador (vale para as receitas seguintes).
	local tem = {}
	local function temFerr(cat)
		local t = ns.profTools and ns.profTools[cat]
		if not t then return true end
		for _, it in ipairs(t.sat) do if tem[it] or contar(it) > 0 then return true end end
		return false
	end
	local function vendem(t)
		local out, f = {}, fac()
		for _, v in ipairs(t.v or {}) do if v.f:find(f, 1, true) then out[#out + 1] = v end end
		return out
	end
	local function receitaDe(sp)
		for _, rc in ipairs(ns.profRecipes[id] or {}) do if rc.id == sp then return rc end end
	end
	-- a receita da ferramenta que dá para ter no skill `nv`: do treinador (ou automática), à venda ou já sabida
	local function daPraCriar(tr, nv)
		return tr.min <= nv and ((tr.src == 0 and (tr.a or #ensinam(id, tr) > 0)) or sabeAqui(tr.id) or aVenda(tr))
	end
	local function obtem(cat, nv, visto)
		if temFerr(cat) then return true end
		local t = ns.profTools[cat]
		if #vendem(t) > 0 then return true end
		local tr = t.sp and receitaDe(t.sp)
		visto = visto or {}
		if not tr or visto[cat] or not daPraCriar(tr, nv) then return false end
		visto[cat] = true
		for _, c in ipairs(tr.tl or {}) do if not obtem(c, nv, visto) then return false end end
		return true
	end
	local function ferramentasOk(rc, nv)
		for _, c in ipairs(rc.tl or {}) do if not obtem(c, nv) then return false end end
		return true
	end
	-- a receita da ferramenta que o treinador `e` ensina e o skill `nv` deixa (a criada, sem vendedor), se falta
	local function receitaFerr(cat, e, nv)
		local t = ns.profTools and ns.profTools[cat]
		if not t or temFerr(cat) or #vendem(t) > 0 or not t.sp then return end
		local tr = receitaDe(t.sp)
		if tr and tr.src == 0 and not tr.a and not sabeAqui(tr.id) and tr.min <= nv and ensina(e, tr) then return tr, t end
	end
	local function aprenderFerr(tr, t, e)
		aprendeu[tr.id] = true
		local nota = L.PROF_LEARN_TOOL:format(tr.n)
		local sub = ("%s · %s"):format(e.n, ns.LocalizedZone(e.zone))
		if e.inst then nota, sub = nota .. " " .. L.PROF_INSIDE:format(e.inst), sub .. " · " .. e.inst end
		itens[#itens + 1] = { kind = "learnrc", spell = tr.id, n = e.n, npc = e.id, zone = e.zone, x = e.x, y = e.y,
			note = nota, sem = t.sat }
		linhas[#linhas + 1] = { title = L.PROF_LEARN_T:format(tr.n), sub = sub, glyph = "treinador" }
	end
	function ferramenta(cat, nv)
		if temFerr(cat) then return end
		local t = ns.profTools[cat]
		tem[t.item] = true
		local v = lugarDe(vendem(t))
		if v then
			itens[#itens + 1] = { kind = "buy", item = t.item, n = 1, name = t.n, zone = v.zone, x = v.x, y = v.y,
				note = cat == "pole" and L.PROF_TOOL_POLE or L.PROF_TOOL_BUY, sem = t.sat }
			linhas[#linhas + 1] = { title = L.PROF_TOOL_T:format(t.n),
				sub = ("%s · %s"):format(v.n, ns.LocalizedZone(v.zone)), glyph = "martelo" }
			return
		end
		local tr = t.sp and receitaDe(t.sp)
		if not tr then return end
		for _, c in ipairs(tr.tl or {}) do ferramenta(c, nv) end        -- a chave pede o martelo
		if tr.src == 0 and not tr.a and not sabeAqui(tr.id) then
			local e = lugarDe(ensinam(id, tr))
			if e then aprenderFerr(tr, t, e) end
		elseif tr.src ~= 0 and not sabeAqui(tr.id) then
			aprendeu[tr.id] = true
			local ri = ns.profRecipeItems[tr.src]
			local rv = lugarDe(vendedores(tr))
			itens[#itens + 1] = { kind = "buy", item = tr.src, n = 1, name = ri and ri.n or tr.n, spell = tr.id,
				zone = rv and rv.zone, x = rv and rv.x, y = rv and rv.y, note = L.PROF_RECIPE_BUY, sem = t.sat }
			linhas[#linhas + 1] = { title = L.PROF_RECIPE_T:format(ri and ri.n or tr.n),
				sub = rv and ("%s · %s"):format(rv.n, ns.LocalizedZone(rv.zone)) or "", glyph = "livro" }
		end
		materiais(tr, nil, 1, nil, nil, t.sat)
		itens[#itens + 1] = { kind = "craft", n = 1, name = tr.n, tool = t.item, note = L.PROF_TOOL_CRAFT, sem = t.sat,
			rc = tr }
		local mats = {}
		for item, n in pairs(P.Reagents({ rc = tr, n = 1 })) do
			local r = ns.profReagents and ns.profReagents[item]
			mats[#mats + 1] = ("%d %s"):format(n, r and r[1] or ("item:" .. item))
		end
		table.sort(mats)
		linhas[#linhas + 1] = { title = L.PROF_TOOL_T:format(t.n), sub = table.concat(mats, ", "), glyph = "martelo" }
	end
	-- a coleta: a ferramenta antes do primeiro circuito e do treino da faixa (no 300 ou sem lugar para o nível, nada a
	-- colher: sem rota só para comprar a ferramenta)
	local ferrLinha = ns.profLineTools and ns.profLineTools[id]
	local function antesDeColher()
		if ferrLinha then ferramenta(ferrLinha, s); ferrLinha = nil end
	end
	local faixas, antes = {}, 1
	for _, r in ipairs(P.RANKS) do                 -- sem sobrepor: cada faixa começa onde a anterior acaba
		if r.cap > s then faixas[#faixas + 1] = { from = max(s, antes), to = r.cap, rank = r } end
		antes = r.cap
	end
	-- a faixa sem lugar (nenhuma zona com o que dá skill para o nível do jogador): a rota para ali e a página diz
	local parado = false
	local function semLugar(de)
		linhas[#linhas + 1] = { title = L.PROF_NO_SPOT:format(de), sub = L.PROF_NO_SPOT_D, glyph = "relogio" }
		parado = true
	end
	for _, f in ipairs(faixas) do
		if parado then break end
		local precisa = cur and m < f.rank.cap or (not cur and f.rank.key ~= "APPRENTICE")
		local opts = { fac = fac(), sameCont = sameCont(), level = lvl }
		-- a coleta: o plano da faixa antes do treino — sem lugar logo no começo, nem o treino (que pode pedir um nível
		-- que o jogador não tem); com lugar, a ferramenta antes do treino (o de Artesão da Pesca é a quest de pescar)
		local plano = line.kind == "gather" and P.GatherPlan(ns.profNodes[id], f.from, f.to, opts)
			or line.kind == "skin" and P.SkinPlan(ns.profSkin, f.from, f.to, opts)
			or line.kind == "fish" and P.FishPlan(ns.profFish, f.from, f.to, opts)
		if plano and plano[1] and not plano[1].zone then semLugar(plano[1].from); break end
		if plano and plano[1] then antesDeColher() end
		if precisa then treino(f.rank) end
		if line.kind == "gather" then
			for _, b in ipairs(plano) do
				if b.zone then
					local pts = {}
					for _, q in ipairs(b.fontes) do
						for _, p in ipairs(P.Decode(q.f.z[b.zone])) do pts[#pts + 1] = p end
					end
					local nomesF = {}
					for j = 1, min(3, #b.fontes) do nomesF[j] = b.fontes[j].f.n end
					local txt = table.concat(nomesF, ", ")
					itens[#itens + 1] = { kind = "loop", zone = b.zone, to = b.to, pts = P.Loop(pts),
						note = L.PROF_GATHER_NOTE:format(txt, b.to) }
					linhas[#linhas + 1] = { title = ("%d–%d · %s"):format(b.from, b.to, ns.LocalizedZone(b.zone)),
						sub = txt, glyph = "seta-rota" }
				else
					semLugar(b.from); break
				end
			end
		elseif line.kind == "skin" then
			for _, b in ipairs(plano) do
				if b.zone then
					local pts, nomesF = {}, {}
					for j, q in ipairs(b.fontes) do
						for _, p in ipairs(P.Decode(q.f.z[b.zone])) do pts[#pts + 1] = p end
						if j <= 3 then nomesF[j] = ("%s (%d-%d)"):format(q.f.n, q.f.lo, q.f.hi) end
					end
					local txt = table.concat(nomesF, ", ")
					itens[#itens + 1] = { kind = "loop", zone = b.zone, to = b.to, pts = P.Loop(pts),
						note = L.PROF_SKIN_NOTE:format(txt, b.to) }
					linhas[#linhas + 1] = { title = ("%d–%d · %s"):format(b.from, b.to, ns.LocalizedZone(b.zone)),
						sub = txt, glyph = "seta-rota" }
				else
					semLugar(b.from); break
				end
			end
		elseif line.kind == "fish" then
			for _, b in ipairs(plano) do
				if b.zone then
					local p = P.Loop(P.Decode(P.FishPoints(ns.profFish[b.zone], fac())), 3)
					itens[#itens + 1] = { kind = "loop", zone = b.zone, to = b.to, pts = p,
						note = L.PROF_FISH_NOTE:format(b.to) }
					linhas[#linhas + 1] = { title = ("%d–%d · %s"):format(b.from, b.to, ns.LocalizedZone(b.zone)),
						sub = L.PROF_FISH_SUB, glyph = "seta-rota" }
				else
					semLugar(b.from); break
				end
			end
		else
			local steps, parou = P.CraftPlan(ns.profRecipes[id], f.from, f.to, custo(skills), sabeAqui, aVenda,
				function(rc) return #ensinam(id, rc) > 0 end, ferramentasOk)
			for i, st in ipairs(steps) do
				local mats = {}
				-- a receita do treinador que o jogador ainda não sabe: aprender no treinador mais perto que a ensina
				-- (logo depois do treino, o do treino, se a ensina), e junto as próximas da faixa que ele ensina e o
				-- skill já deixa. Logo depois do treino, mesmo a primeira já sabida (ou à venda, ou que vem com a
				-- profissão): as próximas que o do treino ensina, ali mesmo
				local aprender = st.rc.src == 0 and not st.rc.a and not sabeAqui(st.rc.id)
				local aposTreino = treinouCom and itens[#itens] == treinouCom.it
				local t
				if aprender then
					t = aposTreino and ensina(treinouCom.t, st.rc) and treinouCom.t or lugarDe(ensinam(id, st.rc))
				elseif aposTreino then
					t = treinouCom.t
				end
				if t then
					for j = i, #steps do
						local r = steps[j].rc
						if r.src == 0 and not r.a and not sabeAqui(r.id) and r.min <= st.from
							and (j == i or ensina(t, r)) then
							aprendeu[r.id] = true
							local nota, sub = L.PROF_LEARN_RECIPE:format(r.n), ("%s · %s"):format(t.n,
								ns.LocalizedZone(t.zone))
							if t.inst then nota, sub = nota .. " " .. L.PROF_INSIDE:format(t.inst), sub .. " · " .. t.inst end
							itens[#itens + 1] = { kind = "learnrc", spell = r.id, n = t.n, npc = t.id, zone = t.zone,
								x = t.x, y = t.y, to = steps[j].to, note = nota }
							linhas[#linhas + 1] = { title = L.PROF_LEARN_T:format(r.n), sub = sub, glyph = "treinador" }
						end
						-- a receita da ferramenta que as próximas pedem, se ele a ensina: na mesma visita
						for _, c in ipairs(r.tl or {}) do
							local tr, ft = receitaFerr(c, t, st.from)
							if tr then aprenderFerr(tr, ft, t) end
						end
					end
				end
				if st.buy then                              -- a receita à venda: o vendedor mais perto da facção
					aprendeu[st.rc.id] = true
					local ri = ns.profRecipeItems[st.rc.src]
					local v = lugarDe(vendedores(st.rc))
					itens[#itens + 1] = { kind = "buy", item = st.rc.src, n = 1, name = ri.n, to = st.to, spell = st.rc.id,
						zone = v and v.zone, x = v and v.x, y = v and v.y, note = L.PROF_RECIPE_BUY }
					linhas[#linhas + 1] = { title = L.PROF_RECIPE_T:format(ri.n),
						sub = v and ("%s · %s"):format(v.n, ns.LocalizedZone(v.zone)) or "", glyph = "livro" }
				end
				-- a ferramenta que a receita pede, antes de juntar o material dela (a receita da ferramenta já foi na
				-- visita ao treinador, se ele a ensina)
				for _, c in ipairs(st.rc.tl or {}) do ferramenta(c, st.from) end
				-- em lotes que cabem na bolsa: o material de cada lote, e criar até o skill do fim dele
				local total = 0
				-- o item feito que não empilha nada (a capa; a poção empilha 5): limpar a bolsa antes do lote seguinte
				-- — se o plano não o gasta depois (o fim do P:Build decide: `solto`)
				local naoEmpilha = st.rc.item and st.rc.item ~= 0 and (st.rc.ps or 20) == 1
				local limpar = naoEmpilha and L.PROF_CRAFT_CLEAR
				-- a ferramenta feita como receita de skill (a chave, o bastão): guardar uma para as receitas seguintes
				for _, ft in pairs(naoEmpilha and ns.profTools or {}) do
					for _, x in ipairs(ft.sat) do
						if x == st.rc.item then limpar = L.PROF_CRAFT_CLEAR .. " " .. L.PROF_CRAFT_KEEP end
					end
				end
				local porVez = {}                                  -- o material de uma vez (o `only` do criar)
				for i = 1, #st.rc.r - 1, 2 do porVez[#porVez + 1] = { st.rc.r[i], st.rc.r[i + 1] } end
				local lotes = P.Batches(st, P.BAG_SLOTS)
				for k, b in ipairs(lotes) do
					local ultimo = k == #lotes          -- o último lote da receita: o fim espera o skill (sem `need`)
					materiais(st.rc, b.to, b.n)
					-- o aviso do passo de criar: um ponto só que já passa da bolsa (perto do cinza, o item que não
					-- empilha); o item que não empilha (limpar antes do lote seguinte)
					local nota = P.Slots(st.rc, b.n) > P.BAG_SLOTS and L.PROF_CRAFT_FULL or nil
					itens[#itens + 1] = { kind = "craft", n = b.n, name = st.rc.n, to = b.to, note = nota, rc = st.rc,
						solto = limpar or nil, need = not (ultimo and b.v == 0) and porVez or nil }
					-- a conta é de chance: acabou o material antes do fim do lote, o passo de criar sai (`hasitem`) e
					-- o guia cai aqui — juntar mais (a margem do lote: MARGIN_SD desvios) e criar de novo. Faltou de
					-- novo: no meio da receita, o lote seguinte cobre; no último lote, o criar espera o skill (a
					-- receita seguinte pode pedir o skill que falta) e diz para juntar mais
					if b.v > 0 then
						local extra = math.max(1, math.ceil(math.sqrt(b.v) * P.MARGIN_SD - 1e-9))
						local curta = L.PROF_CRAFT_SHORT:format(b.to)
						materiais(st.rc, b.to, extra, curta, true)
						itens[#itens + 1] = { kind = "craft", n = extra, name = st.rc.n, to = b.to, rc = st.rc,
							solto = limpar or nil, need = not ultimo and porVez or nil,
							note = ultimo and (nota and (nota .. " " .. curta) or curta) or nota }
					end
				end
				total = P.Total(st)
				for item, n in pairs(P.Reagents({ rc = st.rc, n = total })) do
					local r = ns.profReagents and ns.profReagents[item]
					mats[#mats + 1] = ("%d %s"):format(n, r and r[1] or ("item:" .. item))
				end
				table.sort(mats)
				linhas[#linhas + 1] = { title = ("%d–%d · %d× %s"):format(st.from, st.to, total, st.rc.n),
					sub = table.concat(mats, ", "), glyph = "martelo" }
			end
			if parou then
				linhas[#linhas + 1] = { title = L.PROF_STUCK:format(parou), sub = L.PROF_STUCK_D, glyph = "relogio" }
				break
			end
		end
	end
	-- o que não empilha e o plano não gasta todo depois (o Fine Leather Belt: 120 feitos, nenhum usado) avisa para
	-- limpar a bolsa; o que as receitas seguintes gastam, não. De trás para a frente: o que os passos seguintes pedem
	-- do item, contra o que cada passo faz.
	local pedem = {}
	for k = #itens, 1, -1 do
		local it = itens[k]
		if it.kind == "craft" and it.rc then
			if it.solto then
				local feito = (it.rc.c or 1) * it.n
				-- (o lote que já passa da bolsa avisa isso: um ponto só, sem lote seguinte)
				if (pedem[it.rc.item] or 0) < feito and not (it.note or ""):find(L.PROF_CRAFT_FULL, 1, true) then
					it.note = it.solto .. (it.note and (" " .. it.note) or "")
				end
				pedem[it.rc.item] = max(0, (pedem[it.rc.item] or 0) - feito)
			end
			for i = 1, #it.rc.r - 1, 2 do pedem[it.rc.r[i]] = (pedem[it.rc.r[i]] or 0) + it.rc.r[i + 1] * it.n end
		end
	end
	return { itens = itens, linhas = linhas, skill = cur and s or nil, max = m }
end

-- a rota viva: a aba "Profissões/<nome>", que volta ao guia de antes no fim (como a rota do diário, LogRoute)
function P.Key(id) return "Profissoes/" .. P.BY_ID[id].en end
function P.IsRoute(key) return type(key) == "string" and key:match("^Profissoes/") ~= nil end
-- o nome da aba no idioma do jogador (Viewer, Central, toast)
function P.TitleOf(key)
	local en = type(key) == "string" and key:match("^Profissoes/(.+)$")
	if not en then return nil end
	for _, l in ipairs(P.LINES) do if l.en == en then return L["PROF_" .. l.key] end end
	return nil
end
local function registrar(id, r)
	ns:RegisterGuide(P.Key(id), { faction = r.faction, next = r.next, author = "Lodestar", dynamic = true }, r.body)
end

function P:Start(id)
	local plan = self:Build(id)
	if #plan.itens == 0 then ns:Print(L.PROF_ROUTE_NONE); return false end
	local key = P.Key(id)
	local g = ns.currentGuide
	local prev = g and g.key
	-- a volta é ao guia de antes que não é rota de profissão nem a do diário (a cadeia inteira)
	local n = 0
	while prev and n < 10 and (P.IsRoute(prev) or (ns.LogRoute and prev == ns.LogRoute.KEY)) do
		local gg = ns.guides[prev]
		prev, n = gg and gg.meta and gg.meta.next, n + 1
	end
	ns.char.profRoutes = ns.char.profRoutes or {}
	ns.char.profRoutes[id] = { body = P.Body(id, plan.itens), next = prev, faction = UnitFactionGroup("player") }
	registrar(id, ns.char.profRoutes[id])
	if g and g.key == key then ns.char.currentStep = 1 end
	ns.char.steps[key] = nil
	local pre = key .. "\0"
	for k in pairs(ns.char.completedGoals or {}) do
		if type(k) == "string" and k:sub(1, #pre) == pre then ns.char.completedGoals[k] = nil end
	end
	ns:LoadGuide(key, false, true)
	if ns.currentGuide ~= ns.guides[key] then return false end
	ns:Print(L.PROF_STARTED:format(L["PROF_" .. P.BY_ID[id].key]))
	return true
end

ns:On("_INIT", function()
	for id, r in pairs(ns.char and ns.char.profRoutes or {}) do
		if P.BY_ID[id] and r.body then registrar(id, r) end
	end
end)

--------------------------------------------------------------------------------
-- a página Profissões
--------------------------------------------------------------------------------
local PAGE = { label = L.PROF_PAGE, glyph = "martelo", order = 5.2 }
local sel = 186

function P:Select(id) sel = id end

PAGE.build = function(page, H)
	local C = UI.COL
	H.PageTitle(page, L.PROF_PAGE)
	P._page = page
	local cw = H:ContentWidth() - 8
	local left = UI.Card(page, { color = C.card })
	left:SetPoint("TOPLEFT", 0, -52); left:SetSize(250, 520)
	page.lscroll, page.list = UI.Scroll(left)
	page.lscroll:SetPoint("TOPLEFT", 6, -8); page.lscroll:SetPoint("BOTTOMRIGHT", -10, 8)
	page.lrows = {}
	local right = UI.Card(page, { color = C.card })
	right:SetPoint("TOPLEFT", left, "TOPRIGHT", 14, 0); right:SetSize(cw - 250 - 14, 520)
	page.title = UI.Text(right, 16, C.active, { bold = true, wrap = false })
	page.title:SetPoint("TOPLEFT", 16, -14); page.title:SetPoint("RIGHT", -150, 0)
	page.sub = UI.Text(right, 12, C.dim, { wrap = true })
	page.sub:SetPoint("TOPLEFT", page.title, "BOTTOMLEFT", 0, -4); page.sub:SetPoint("RIGHT", -16, 0)
	page.go = UI.Button(right, L.PROF_GO, 124, 26); page.go:SetPoint("TOPRIGHT", -14, -12)
	page.go:SetScript("OnClick", function() if P:Start(sel) then ns.Hub:Hide() end end)
	page.dscroll, page.detail = UI.Scroll(right)
	page.dscroll:SetPoint("TOPLEFT", 8, -70); page.dscroll:SetPoint("BOTTOMRIGHT", -10, 8)
	page.cLabel = H.Label(page.detail, L.PROF_COMBOS_H)
	page.pLabel = H.Label(page.detail, L.PROF_PLAN_H)
	page.crows, page.prows = {}, {}
end

PAGE.refresh = function(page, H)
	local C = UI.COL
	local skills = minhasPericias()
	local y = 0
	for i, l in ipairs(P.LINES) do
		local r = page.lrows[i] or UI.ListRow(page.list, 40); page.lrows[i] = r
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", page.list, "TOPLEFT", 0, -y); r:SetPoint("RIGHT", page.list, "RIGHT")
		local sk = skills[l.id]
		r:Set({ title = L["PROF_" .. l.key], titleColor = l.id == sel and C.accent or (sk and C.active or C.muted),
			value = sk and ("%d/%d"):format(sk.s, sk.m) or L.PROF_NOT_LEARNED, valueColor = sk and C.dim or C.faded })
		r._click = true
		r:SetScript("OnClick", function() sel = l.id; PAGE.refresh(page, H) end)
		r:Show()
		y = y + 40
	end
	page.list:SetHeight(y + 8); page.lscroll.Sync()
	local line = P.BY_ID[sel]
	local plan = P:Build(sel)
	page.title:SetText(L["PROF_" .. line.key])
	page.sub:SetText(plan.skill and L.PROF_SUB:format(plan.skill, plan.max, L["PROF_KIND_" .. line.kind:upper()])
		or L.PROF_SUB_NEW:format(L["PROF_KIND_" .. line.kind:upper()]))
	page.go:SetShown(#plan.itens > 0)
	for _, r in ipairs(page.crows) do r:Hide() end
	for _, r in ipairs(page.prows) do r:Hide() end
	y = 4
	-- as combinações (Primeiros Socorros não tem: sem o título)
	local combos = {}
	for _, c in ipairs(P.COMBOS) do if c[1] == sel or c[2] == sel then combos[#combos + 1] = c end end
	page.cLabel:SetShown(#combos > 0)
	if #combos > 0 then
		page.cLabel:ClearAllPoints(); page.cLabel:SetPoint("TOPLEFT", page.detail, "TOPLEFT", 8, -y)
		y = y + 22
	end
	for n, c in ipairs(combos) do
		local outra = P.BY_ID[c[1] == sel and c[2] or c[1]]
		local r = page.crows[n] or UI.ListRow(page.detail, 44); page.crows[n] = r
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", page.detail, "TOPLEFT", 0, -y); r:SetPoint("RIGHT", page.detail, "RIGHT")
		r:Set({ glyph = "estrela", tone = skills[outra.id] and "ok" or "gold", title = L["PROF_" .. outra.key],
			sub = L["COMBO_" .. c[3]] })
		r:Show()
		y = y + 44
	end
	if #combos > 0 then y = y + 8 end
	page.pLabel:ClearAllPoints(); page.pLabel:SetPoint("TOPLEFT", page.detail, "TOPLEFT", 8, -y)
	y = y + 22
	for i, li in ipairs(plan.linhas) do
		local r = page.prows[i] or UI.ListRow(page.detail, 48); page.prows[i] = r
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", page.detail, "TOPLEFT", 0, -y); r:SetPoint("RIGHT", page.detail, "RIGHT")
		r:Set({ glyph = li.glyph or "passo-atual", tone = "info", title = li.title, sub = li.sub })
		r:Show()
		y = y + 48
	end
	if #plan.linhas == 0 then
		local r = page.prows[1] or UI.ListRow(page.detail, 48); page.prows[1] = r
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", page.detail, "TOPLEFT", 0, -y); r:SetPoint("RIGHT", page.detail, "RIGHT")
		r:Set({ glyph = "check", tone = "ok", title = L.PROF_DONE })
		r:Show()
		y = y + 48
	end
	page.detail:SetHeight(y + 8); page.dscroll.Sync()
end

if ns.Hub then ns.Hub:RegisterPage("professions", PAGE) end
-- o skill mudou: a página e o guia (os passos da rota andam por skill(), que nenhum outro evento confere)
ns:On("SKILL_LINES_CHANGED", function()
	if ns.Hub and ns.Hub.Refresh then ns.Hub:Refresh() end
	if ns.scheduleCheck then ns.scheduleCheck() end
end)
