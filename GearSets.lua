--=============================================================================
-- GearSets — os sets no Equipamento (issue #147, specs/sets): os sets da classe do jogador (e os sem classe da
-- armadura dele), o progresso (peças na bolsa, no banco ou vestidas), de onde vem cada peça que falta e onde fazer —
-- as masmorras e raides na ordem de mais peças, as quests (o 0.5), os vendedores. Os dados são do SetData.lua
-- (tools/gen_sets.py).
--
-- No topo, o núcleo puro (testado fora do jogo, tools/sets-tests.lua); abaixo, a tela (o modo "Sets" da página
-- Equipamento, GearPlan.lua).
--
--   GS.ForPlayer(sets, classe, facção, nível)  -> os sets do jogador, na ordem das categorias e do id
--   GS.Progress(set, tem)                      -> tem, total, { faltam }
--   GS.Plan(faltam, fontes, fit)               -> os grupos de onde fazer: instância (mais peças primeiro, depois a
--                                                que cabe no nível), quest, vendedor, NPC, mundo, PvP, profissão
--   GS.QuestOf(qids, quests, facção)           -> a quest da facção do jogador (ou a outra, e false)
--=============================================================================
local ADDON, ns = ...
local GS = {}
ns.GearSets = GS

GS.CLASS_BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128,
	WARLOCK = 256, DRUID = 1024 }
-- a armadura mais pesada de cada classe no 60, e a de antes do 40 (caçador e xamã de couro, guerreiro e paladino de
-- malha): o set sem classe aparece para quem a usa agora ou vai usar
GS.ARMOR = { WARRIOR = 4, PALADIN = 4, HUNTER = 3, SHAMAN = 3, ROGUE = 2, DRUID = 2, PRIEST = 1, MAGE = 1, WARLOCK = 1 }
GS.ARMOR_40 = { WARRIOR = 3, PALADIN = 3, HUNTER = 2, SHAMAN = 2 }
GS.CAT_ORDER = { "dungeon", "quest", "raid", "pvp", "vendor", "craft", "world" }
local CAT_RANK = {}
for i, c in ipairs(GS.CAT_ORDER) do CAT_RANK[c] = i end

function GS.Has(mask, b)
	return math.floor((mask or 0) / b) % 2 == 1
end

-- `classe` = o token (WARRIOR...), `fac` = "A" | "H", `nivel` (até o 40, também a armadura de antes)
function GS.ForPlayer(sets, classe, fac, nivel)
	local out, b, armor = {}, GS.CLASS_BIT[classe], GS.ARMOR[classe]
	local antes = (nivel or 60) < 40 and GS.ARMOR_40[classe] or nil
	for _, s in ipairs(sets or {}) do
		local da = (s.c or 0) > 0 and b and GS.Has(s.c, b)
			or (s.c or 0) == 0 and ((s.a or 0) == 0 or s.a == armor or s.a == antes)
		if da and (not s.f or s.f == "" or s.f == fac) then out[#out + 1] = s end
	end
	table.sort(out, function(x, y)
		local rx, ry = CAT_RANK[x.cat] or 99, CAT_RANK[y.cat] or 99
		if rx ~= ry then return rx < ry end
		return x.id < y.id
	end)
	return out
end

-- `tem(item)` -> bool
function GS.Progress(set, tem)
	local n, faltam = 0, {}
	for _, p in ipairs(set.items) do
		if tem(p) then n = n + 1 else faltam[#faltam + 1] = p end
	end
	return n, #set.items, faltam
end

local KIND_RANK = { inst = 1, quest = 2, vendor = 3, npc = 4, world = 5, pvp = 6, craft = 7 }

-- `fontes[item]` = a origem do SetData; `fit(nome da instância)` -> número (menor = cabe melhor; nil = 0). Grupos:
-- { kind, key, items = {}, n, raid, bosses = { [chefe] = true }, quests = { ids } }
function GS.Plan(faltam, fontes, fit, pvp)
	local by, out = {}, {}
	local function grupo(kind, key)
		local k = kind .. ":" .. tostring(key)
		local g = by[k]
		if not g then
			g = { kind = kind, key = key, items = {}, n = 0, bosses = {} }
			by[k] = g
			out[#out + 1] = g
		end
		return g
	end
	for _, p in ipairs(faltam) do
		local src = fontes[p] or { "?" }
		local t = src[1]
		local g
		if pvp then
			g = grupo("pvp", "pvp")
		elseif t == "d" or t == "r" then
			g = grupo("inst", src[2]); g.raid = t == "r"
			if src[3] then g.bosses[src[3]] = true end
		elseif t == "q" then
			local qs = {}
			for i = 2, #src do qs[#qs + 1] = src[i] end
			g = grupo("quest", table.concat(qs, ",")); g.quests = qs
		elseif t == "v" then
			g = grupo("vendor", src[2])
		elseif t == "n" then
			g = grupo("npc", src[2])
		elseif t == "w" then
			g = grupo("world", src[2])
		else
			g = grupo("craft", "craft")
		end
		g.items[#g.items + 1] = p
		g.n = g.n + 1
	end
	table.sort(out, function(a, b)
		local ka, kb = KIND_RANK[a.kind] or 99, KIND_RANK[b.kind] or 99
		if ka ~= kb then return ka < kb end
		if a.n ~= b.n then return a.n > b.n end
		if a.kind == "inst" then
			local fa, fb = fit and fit(a.key) or 0, fit and fit(b.key) or 0
			if fa ~= fb then return fa < fb end
		end
		return tostring(a.key) < tostring(b.key)
	end)
	return out
end

-- a quest da fonte "q" que é da facção do jogador (o 0.5 tem uma por facção) -> q, true; só a da outra facção (o
-- paladino da Horda do Forever não tem a dele no banco) -> q, false
function GS.QuestOf(qids, quests, fac)
	local outra
	for _, q in ipairs(qids or {}) do
		local info = quests and quests[q]
		local f = info and info[2] or ""
		if f == "" or f == "AH" or f:find(fac or "", 1, true) then return q, true end
		outra = outra or q
	end
	return outra, false
end

--------------------------------------------------------------------------------
-- No jogo: o modo "Sets" da página Equipamento
--------------------------------------------------------------------------------
if not ns.On then return end

local UI = ns.UI
local L = ns.L
local unpackc = UI.unpackc
local selected                    -- o id do set do detalhe

local function fac() return UnitFactionGroup("player") == "Horde" and "H" or "A" end

local function tem(id)
	return (ns.ItemCount(id, true) or 0) > 0 or (ns.IsEquipped(id) and true or false)
end

local pedidos = {}
local function nome(id)
	local n, link = ns.ItemInfo(id)
	if not n and not pedidos[id] and C_Item and C_Item.RequestLoadItemDataByID then
		pedidos[id] = true
		pcall(C_Item.RequestLoadItemDataByID, id)
	end
	return link or n or ("item:" .. id), link
end

local CAT_LABEL = { dungeon = "SETS_CAT_DUNGEON", quest = "SETS_CAT_QUEST", raid = "SETS_CAT_RAID", pvp = "SETS_CAT_PVP",
	vendor = "SETS_CAT_VENDOR", craft = "SETS_CAT_CRAFT", world = "SETS_CAT_WORLD" }
function GS.CatLabel(cat) return L[CAT_LABEL[cat] or "SETS_CAT_WORLD"] end

-- a origem de uma peça, em texto
function GS.SourceText(src)
	src = src or { "?" }
	local t = src[1]
	if t == "d" or t == "r" then
		local parts = { src[2] }
		if src[3] then parts[#parts + 1] = src[3] end
		if src[4] then parts[#parts + 1] = ("%s%%"):format(src[4]) end
		return table.concat(parts, " · ")
	elseif t == "q" then
		local q, daqui = GS.QuestOf({ select(2, unpack(src)) }, ns.setQuests, fac())
		local info = q and ns.setQuests[q]
		local texto = L.SETS_SRC_QUEST:format(info and info[1] or "?")
		return daqui and texto or ("%s · %s"):format(texto, L.SETS_OTHER_FACTION)
	elseif t == "v" or t == "n" then
		local info = ns.setNpcs and ns.setNpcs[src[2]]
		return (t == "v" and L.SETS_SRC_VENDOR or L.SETS_SRC_NPC):format(info and info[1] or "?",
			info and ns.LocalizedZone(info[2]) or "?")
	elseif t == "w" then
		return L.SETS_SRC_WORLD:format(L.SETS_WORLD_EX:format(ns.LocalizedZone(src[2])))
	elseif t == "c" then
		return L.SETS_SRC_CRAFT
	end
	return L.SETS_SRC_UNKNOWN
end

local function dungeonByKey(key)
	for _, d in ipairs(ns.dungeonData or {}) do if d.key == key then return d end end
end

local function fit(key)
	local d = dungeonByKey(key)
	if not (d and ns.Dungeons) then return 50 end
	return ns.Dungeons.Fit(UnitLevel("player") or 1, d.lo, d.hi, d.raid)
end

-- o guia que aceita a quest (o 0.5 está na sintonia "Dungeon Set 2"), da facção; a sintonia primeiro, depois pela
-- chave. Só a linha de `accept` conta (o `##id` de NPC, item ou mob com o mesmo número não). Guardado: os guias
-- não mudam depois de carregar.
local achados = {}
local function guideWithQuest(q)
	local f = UnitFactionGroup("player")
	local k = q .. ":" .. tostring(f)
	if achados[k] ~= nil then return achados[k] or nil end
	local pat, inicio = "\n%s*accept [^\n]-##" .. q .. "%f[^%d]", "^%s*accept [^\n]-##" .. q .. "%f[^%d]"
	local keys = {}
	for key in pairs(ns.guides) do keys[#keys + 1] = key end
	table.sort(keys)
	local best
	for _, key in ipairs(keys) do
		local g = ns.guides[key]
		if g.body and (not g.meta.faction or g.meta.faction == f) and (g.body:find(pat) or g.body:find(inicio)) then
			if key:match("^Attunements/") then best = g; break end
			best = best or g
		end
	end
	achados[k] = best or false
	return best
end
GS.GuideWithQuest = guideWithQuest

function GS:Sets()
	return GS.ForPlayer(ns.itemSets, select(2, UnitClass("player")), fac(), UnitLevel("player"))
end

function GS:Select(id) selected = id end

-- as linhas de onde fazer, prontas para a tela: { title, sub, action, onAction }
function GS:Where(set)
	local _, _, faltam = GS.Progress(set, tem)
	local out = {}
	for _, g in ipairs(GS.Plan(faltam, ns.setSources or {}, fit, set.cat == "pvp")) do
		local row = { n = g.n }
		local pecas = L.SETS_PIECES:format(g.n)
		if g.kind == "inst" then
			local chefes = {}
			for b in pairs(g.bosses) do chefes[#chefes + 1] = b end
			table.sort(chefes)
			row.title = g.key
			row.sub = #chefes > 0 and ("%s · %s"):format(pecas, table.concat(chefes, ", ")) or pecas
			local d = dungeonByKey(g.key)
			local guia = d and ns.Dungeons and ns.Dungeons:Guide(d)
			if guia then
				row.action = L.SETS_GUIDE
				row.onAction = function()
					ns.char.manualPick = guia.key; ns:LoadGuide(guia.key, true)
					if ns.Viewer then ns.Viewer:Show() end
				end
			elseif d and ns.Dungeons then
				row.action = L.V3_GO
				row.onAction = function() ns.Dungeons:GoToDoor(d) end
			end
		elseif g.kind == "quest" then
			local q, daqui = GS.QuestOf(g.quests, ns.setQuests, fac())
			local info = q and ns.setQuests[q]
			row.title = info and info[1] or "?"
			row.sub = info and info[3] and ("%s · %s"):format(pecas, ns.LocalizedZone(info[3])) or pecas
			local guia = daqui and q and guideWithQuest(q)
			if not daqui then
				row.sub = ("%s · %s"):format(pecas, L.SETS_OTHER_FACTION)
			elseif guia then
				row.action = L.SETS_GUIDE
				row.onAction = function()
					ns.char.manualPick = guia.key; ns:LoadGuide(guia.key, true)
					if ns.Viewer then ns.Viewer:Show() end
				end
			elseif info and info[3] then
				row.action = L.V3_GO
				row.onAction = function() ns.Waypoint:SetCustom(info[3], info[4], info[5], info[1]) end
			end
		elseif g.kind == "vendor" or g.kind == "npc" then
			local info = ns.setNpcs and ns.setNpcs[g.key]
			row.title = info and info[1] or "?"
			row.sub = info and ("%s · %s"):format(pecas, ns.LocalizedZone(info[2])) or pecas
			if info then
				row.action = L.V3_GO
				row.onAction = function() ns.Waypoint:SetCustom(info[2], info[3], info[4], info[1]) end
			end
		elseif g.kind == "world" then
			row.title = L.SETS_WORLD_T
			row.sub = ("%s · %s"):format(pecas, L.SETS_WORLD_EX:format(ns.LocalizedZone(g.key)))
		elseif g.kind == "pvp" then
			row.title, row.sub = L.SETS_PVP_T, ("%s · %s"):format(pecas, L.SETS_PVP_D)
		else
			row.title, row.sub = L.SETS_CRAFT_T, ("%s · %s"):format(pecas, L.SETS_CRAFT_D)
		end
		out[#out + 1] = row
	end
	return out
end

--------------------------------------------------------------------------------
-- a tela
--------------------------------------------------------------------------------
function GS.Build(page, H, cw)
	local C = UI.COL
	local box = CreateFrame("Frame", nil, page)
	box:SetPoint("TOPLEFT", 0, -52); box:SetSize(cw, 520)
	page.sets = box
	GS._page = page                 -- o teste de fumaça abre o modo
	local left = UI.Card(box, { color = C.card })
	left:SetPoint("TOPLEFT"); left:SetSize(280, 520)
	box.lscroll, box.list = UI.Scroll(left)
	box.lscroll:SetPoint("TOPLEFT", 6, -8); box.lscroll:SetPoint("BOTTOMRIGHT", -10, 8)
	box.lrows, box.heads = {}, {}
	local right = UI.Card(box, { color = C.card })
	right:SetPoint("TOPLEFT", left, "TOPRIGHT", 14, 0); right:SetSize(cw - 280 - 14, 520)
	box.title = UI.Text(right, 16, C.active, { bold = true, wrap = false })
	box.title:SetPoint("TOPLEFT", 16, -14); box.title:SetPoint("RIGHT", -16, 0)
	box.sub = UI.Text(right, 12, C.dim, { wrap = false })
	box.sub:SetPoint("TOPLEFT", box.title, "BOTTOMLEFT", 0, -4); box.sub:SetPoint("RIGHT", -16, 0)
	box.dscroll, box.detail = UI.Scroll(right)
	box.dscroll:SetPoint("TOPLEFT", 8, -56); box.dscroll:SetPoint("BOTTOMRIGHT", -10, 8)
	box.pLabel = H.Label(box.detail, L.SETS_PIECES_H)
	box.wLabel = H.Label(box.detail, L.SETS_WHERE_H)
	box.prows, box.wrows = {}, {}
	box.empty = UI.Text(right, 13, C.dim, { wrap = true })
	box.empty:SetPoint("TOPLEFT", 16, -60); box.empty:SetPoint("RIGHT", -16, 0)
	box:Hide()
end

local function head(box, i)
	local h = box.heads[i]
	if not h then
		h = UI.Text(box.list, 10.5, UI.COL.accent, { num = true, wrap = false })
		box.heads[i] = h
	end
	return h
end

function GS.Refresh(page, H)
	local box = page.sets
	if not box then return end
	local C = UI.COL
	local sets = GS:Sets()
	for _, r in ipairs(box.lrows) do r:Hide() end
	for _, h in ipairs(box.heads) do h:Hide() end
	local sel
	for _, s in ipairs(sets) do if s.id == selected then sel = s end end
	sel = sel or sets[1]
	selected = sel and sel.id
	-- a lista, por categoria
	local y, n, nh, cat = 0, 0, 0, nil
	for _, s in ipairs(sets) do
		if s.cat ~= cat then
			cat = s.cat
			nh = nh + 1
			local h = head(box, nh)
			h:ClearAllPoints(); h:SetPoint("TOPLEFT", box.list, "TOPLEFT", 10, -y - 8)
			h:SetText(GS.CatLabel(cat):upper()); h:Show()
			y = y + 26
		end
		n = n + 1
		local r = box.lrows[n] or UI.ListRow(box.list, 34); box.lrows[n] = r
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", box.list, "TOPLEFT", 0, -y); r:SetPoint("RIGHT", box.list, "RIGHT")
		local have, total = GS.Progress(s, tem)
		r:Set({ title = s.n, titleColor = s == sel and C.accent or (have > 0 and C.active or C.muted),
			value = ("%d/%d"):format(have, total), valueColor = have == total and C.done or C.dim })
		r._click = true
		r:SetScript("OnClick", function() selected = s.id; GS.Refresh(page, H) end)
		r:Show()
		y = y + 34
	end
	box.list:SetHeight(y + 8); box.lscroll.Sync()
	-- o detalhe
	for _, r in ipairs(box.prows) do r:Hide() end
	for _, r in ipairs(box.wrows) do r:Hide() end
	if not sel then
		box.title:SetText(L.SETS_NONE_T); box.sub:SetText("")
		box.empty:SetText(L.SETS_NONE); box.empty:Show()
		box.pLabel:Hide(); box.wLabel:Hide()
		return
	end
	box.empty:Hide()
	local have, total = GS.Progress(sel, tem)
	box.title:SetText(sel.n)
	box.sub:SetText(L.SETS_SUB:format(GS.CatLabel(sel.cat), have, total))
	y = 4
	box.pLabel:ClearAllPoints(); box.pLabel:SetPoint("TOPLEFT", box.detail, "TOPLEFT", 8, -y); box.pLabel:Show()
	y = y + 22
	for i, p in ipairs(sel.items) do
		local r = box.prows[i] or UI.ListRow(box.detail, 44); box.prows[i] = r
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", box.detail, "TOPLEFT", 0, -y); r:SetPoint("RIGHT", box.detail, "RIGHT")
		local ok = tem(p)
		local texto, link = nome(p)
		local simples = ns.ItemInfo(p)            -- a que já tem: o nome sem a cor do link, apagado
		r:Set({ glyph = ok and "check" or "escudo", tone = ok and "ok" or "gold", title = ok and simples or texto,
			titleColor = ok and C.faded or C.active, sub = ok and L.SETS_HAVE or GS.SourceText(ns.setSources[p]) })
		r._link, r._item = link, p
		r:SetScript("OnEnter", function(self)        -- a peça não se clica: sem o realce, só o tooltip
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			if self._link then GameTooltip:SetHyperlink(self._link) else GameTooltip:SetItemByID(self._item) end
			GameTooltip:Show()
		end)
		r:SetScript("OnLeave", function() GameTooltip:Hide() end)
		r:Show()
		y = y + 44
	end
	y = y + 10
	box.wLabel:ClearAllPoints(); box.wLabel:SetPoint("TOPLEFT", box.detail, "TOPLEFT", 8, -y); box.wLabel:Show()
	y = y + 22
	local where = GS:Where(sel)
	if #where == 0 then
		local r = box.wrows[1] or UI.ListRow(box.detail, 48); box.wrows[1] = r
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", box.detail, "TOPLEFT", 0, -y); r:SetPoint("RIGHT", box.detail, "RIGHT")
		r:Set({ glyph = "check", tone = "ok", title = L.SETS_DONE })
		r:Show()
		y = y + 48
	end
	for i, w in ipairs(where) do
		local r = box.wrows[i] or UI.ListRow(box.detail, 48); box.wrows[i] = r
		r:ClearAllPoints(); r:SetPoint("TOPLEFT", box.detail, "TOPLEFT", 0, -y); r:SetPoint("RIGHT", box.detail, "RIGHT")
		r:Set({ glyph = "bandeira", tone = "info", title = w.title, sub = w.sub, action = w.action,
			onAction = w.onAction })
		r:Show()
		y = y + 48
	end
	box.detail:SetHeight(y + 8); box.dscroll.Sync()
end

-- os nomes chegam do servidor aos poucos: redesenha com a página aberta
local esperando
ns:On("GET_ITEM_INFO_RECEIVED", function(_, id)
	if not pedidos[id] or esperando then return end
	esperando = true
	C_Timer.After(0.5, function()
		esperando = nil
		if ns.Hub and ns.Hub.Refresh then ns.Hub:Refresh() end
	end)
end)
