-- Testes dos sets no Equipamento (issue #147, specs/sets): o núcleo puro do GearSets.lua (a lista do jogador, o
-- progresso, a ordem de onde fazer, a quest da facção) e a sanidade do SetData.lua gerado.
--
--   lua5.1 tools/sets-tests.lua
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
assert(loadfile(ROOT .. "/GearSets.lua"))("Lodestar", ns)
assert(loadfile(ROOT .. "/SetData.lua"))("Lodestar", ns)
local GS = ns.GearSets

-- ── a lista do jogador ──────────────────────────────────────────────────────
local sets = {
	{ id = 3, n = "PvP Horda", cat = "pvp", c = 1, a = 4, f = "H", items = { 1 } },
	{ id = 2, n = "Guerreiro", cat = "raid", c = 1, a = 4, items = { 1 } },
	{ id = 1, n = "Mago", cat = "dungeon", c = 128, a = 1, items = { 1 } },
	{ id = 4, n = "Placa sem classe", cat = "dungeon", c = 0, a = 4, items = { 1 } },
	{ id = 5, n = "Couro sem classe", cat = "world", c = 0, a = 2, items = { 1 } },
	{ id = 6, n = "Armas", cat = "dungeon", c = 0, a = 0, items = { 1 } },
	{ id = 7, n = "Guerreiro e paladino", cat = "quest", c = 3, a = 4, items = { 1 } },
}
local function ids(list)
	local t = {}
	for _, s in ipairs(list) do t[#t + 1] = tostring(s.id) end
	return table.concat(t, ",")
end
check(ids(GS.ForPlayer(sets, "WARRIOR", "A")) == "4,6,7,2",
	"guerreiro da Aliança: a dele, a sem classe de placa e a de armas, por categoria (" ..
	ids(GS.ForPlayer(sets, "WARRIOR", "A")) .. ")")
check(ids(GS.ForPlayer(sets, "WARRIOR", "H")) == "4,6,7,2,3", "guerreiro da Horda: com o PvP da Horda")
check(ids(GS.ForPlayer(sets, "MAGE", "A")) == "1,6", "mago: o de mago e o de armas (sem as armaduras de outro peso)")
check(ids(GS.ForPlayer(sets, "ROGUE", "A")) == "6,5", "ladino: o de couro sem classe")
-- caçador: antes do 40 usa couro (o de couro sem classe aparece); depois, só malha
check(ids(GS.ForPlayer(sets, "HUNTER", "A", 30)) == "6,5" and ids(GS.ForPlayer(sets, "HUNTER", "A", 45)) == "6",
	"caçador: couro só antes do 40")
check(ids(GS.ForPlayer(sets, "WARRIOR", "A", 30)) == "4,6,7,2", "guerreiro no 30: a placa ainda aparece (vai usar)")
check(GS.Has(1024, 1024) and not GS.Has(1024, 1) and GS.Has(3, 2) and not GS.Has(0, 1), "o bit da classe")

-- ── progresso e onde fazer ──────────────────────────────────────────────────
local set = { items = { 10, 11, 12, 13, 14, 15, 16 } }
local tenho = { [10] = true }
local n, total, faltam = GS.Progress(set, function(p) return tenho[p] end)
check(n == 1 and total == 7 and #faltam == 6 and faltam[1] == 11, "progresso: 1 de 7, faltam os outros")
local fontes = {
	[11] = { "d", "Stratholme", "Baron Rivendare", 12 },
	[12] = { "d", "Scholomance", "Darkmaster Gandling", 10 },
	[13] = { "d", "Stratholme", "Balnazzar", 8 },
	[14] = { "q", 8926, 8927 },
	[15] = { "v", 500 },
	[16] = { "c" },
}
local plan = GS.Plan(faltam, fontes, function(k) return k == "Scholomance" and 0 or 5 end)
check(#plan == 5, "cinco grupos (duas masmorras, quest, vendedor, profissão)")
check(plan[1].kind == "inst" and plan[1].key == "Stratholme" and plan[1].n == 2 and plan[1].bosses["Baron Rivendare"]
	and plan[1].bosses["Balnazzar"], "a masmorra com mais peças primeiro, com os chefes")
check(plan[2].key == "Scholomance" and plan[3].kind == "quest" and plan[3].quests[2] == 8927
	and plan[4].kind == "vendor" and plan[5].kind == "craft", "depois a quest, o vendedor e a profissão")
-- empate em peças: a que cabe no nível primeiro
local p2 = GS.Plan({ 11, 12 }, fontes, function(k) return k == "Scholomance" and 0 or 5 end)
check(p2[1].key == "Scholomance", "empate: a masmorra que cabe no nível")
-- PvP: tudo num grupo só, seja qual for a fonte
local p3 = GS.Plan({ 11, 15 }, fontes, nil, true)
check(#p3 == 1 and p3[1].kind == "pvp" and p3[1].n == 2, "set de PvP: o vendedor de honra")
check(#GS.Plan({}, fontes) == 0, "nada falta: nenhum grupo")

-- ── a quest da facção ───────────────────────────────────────────────────────
local qs = { [8926] = { "Just Compensation", "A" }, [8927] = { "Just Compensation", "H" }, [9] = { "X", "AH" } }
check(GS.QuestOf({ 8926, 8927 }, qs, "H") == 8927 and GS.QuestOf({ 8926, 8927 }, qs, "A") == 8926,
	"a quest da facção do jogador")
check(GS.QuestOf({ 9 }, qs, "H") == 9, "a das duas facções")
local q1, daqui = GS.QuestOf({ 8926 }, qs, "H")
local q2, daqui2 = GS.QuestOf({ 8927 }, qs, "H")
check(q1 == 8926 and daqui == false and q2 == 8927 and daqui2 == true,
	"só a da outra facção: ela, marcada como de lá (o paladino da Horda sem o 0.5 dele no banco)")

-- ── os dados ────────────────────────────────────────────────────────────────
check(#ns.itemSets >= 100, "sets no SetData (" .. #ns.itemSets .. ")")
local cats, porId = {}, {}
for _, s in ipairs(ns.itemSets) do
	porId[s.id] = s
	cats[s.cat] = true
	check(#s.items > 0, s.n .. ": tem peças")
	for _, p in ipairs(s.items) do check(ns.setSources[p], s.n .. ": a peça " .. p .. " tem origem") end
	check(s.c >= 0 and s.c < 2048 and s.a >= 0 and s.a <= 4, s.n .. ": classe e armadura válidas")
	if s.cat == "pvp" then check(s.f == "A" or s.f == "H", s.n .. ": PvP com facção") end
	for _, p in ipairs(s.items) do check(p < 200000 or p >= 240000, s.n .. ": sem peça do Season of Discovery") end
	check(not s.n:find("^Inquisition ") and not s.n:find("^Fireleaf "), s.n .. ": Season of Discovery (acima de 239999)")
end
for _, c in ipairs(GS.CAT_ORDER) do check(cats[c], "a categoria " .. c .. " tem sets") end
-- o 0 e o 0.5 de toda classe, com a classe certa
local T0 = { [189] = 1, [188] = 2, [186] = 4, [184] = 8, [182] = 16, [187] = 64, [181] = 128, [183] = 256, [185] = 1024 }
local T05 = { [511] = 1, [516] = 2, [515] = 4, [512] = 8, [514] = 16, [519] = 64, [517] = 128, [518] = 256, [513] = 1024 }
for id, c in pairs(T0) do
	check(porId[id] and porId[id].c == c and porId[id].cat == "dungeon", "o set 0 " .. id .. " (masmorra, da classe)")
end
for id, c in pairs(T05) do
	check(porId[id] and porId[id].c == c and porId[id].cat == "quest", "o set 0.5 " .. id .. " (quest, da classe)")
end
-- os tiers de raide na raide certa: T1 todo em Molten Core; T2 com 6 em Blackwing Lair, as calças em Molten Core
-- (Ragnaros) e o elmo em Onyxia (a peça de dois chefes sem chance fica com a raide do tier)
for id = 201, 218 do
	local s = porId[id]
	local conta = {}
	for _, g in ipairs(GS.Plan(s.items, ns.setSources)) do conta[g.key] = g.n end
	if id <= 209 then
		check(conta["Molten Core"] == #s.items, s.n .. ": T1 todo em Molten Core")
	else
		check(conta["Blackwing Lair"] == 6 and conta["Molten Core"] == 1 and conta["Onyxia's Lair"] == 1,
			s.n .. ": T2 em BWL (6), MC (1) e Onyxia (1)")
	end
end
-- o AllowableClass com as nove classes é sem classe (Battlegear of Undead Slaying é de placa: não vai ao mago)
check(porId[533] and porId[533].c == 0, "Battlegear of Undead Slaying sem classe")
-- toda quest e todo NPC citados têm o lugar
for p, src in pairs(ns.setSources) do
	if src[1] == "q" then
		for i = 2, #src do check(ns.setQuests[src[i]], "a quest " .. src[i] .. " da peça " .. p) end
	elseif src[1] == "v" or src[1] == "n" then
		local info = ns.setNpcs[src[2]]
		check(info and info[2] and info[3] and info[4], "o NPC " .. src[2] .. " da peça " .. p .. " com lugar")
	elseif src[1] == "d" or src[1] == "r" then
		check(type(src[2]) == "string" and src[2] ~= "", "a instância da peça " .. p)
	end
end

print(("ok: %d checks"):format(checks))
