--=============================================================================
-- Waypoint — alvo do passo atual: distância, proximidade, seta na tela + pin.
-- Seta própria (textura Lodestar) com sombra e cor por proximidade.
--=============================================================================
local ADDON, ns = ...
local WP = {}
ns.Waypoint = WP
local UI = ns.UI

local C_Map = C_Map
local GetWorldPos = C_Map and C_Map.GetWorldPosFromMapPos
local GetPlayerMapPos = C_Map and C_Map.GetPlayerMapPosition
local GetBestMap = C_Map and C_Map.GetBestMapForUnit
local GetMapInfo = C_Map and C_Map.GetMapInfo
local mkVec = CreateVector2D

ns.zoneMap = ns.zoneMap or {}
local function rememberZone()
	local m = GetBestMap and GetBestMap("player")
	if m and GetMapInfo then
		local info = GetMapInfo(m)
		if info and info.name then ns.zoneMap[info.name] = m end
	end
end
ns:On("ZONE_CHANGED_NEW_AREA", rememberZone)
ns:On("ZONE_CHANGED", rememberZone)
ns:On("PLAYER_ENTERING_WORLD", rememberZone)

--------------------------------------------------------------------------------
-- Destino avulso (treinador, ponto arbitrário): é o destino manual do Destinations,
-- que passa na frente do passo do guia.
function WP:SetCustom(zone, x, y, label, map)
	ns.Destinations:Set("manual", { zone = zone, map = map, x = tonumber(x), y = tonumber(y), label = label or ns.L.DEST })
	self:Update()
	if ns.Viewer then ns.Viewer:Refresh() end
end

function WP:ClearCustom()
	ns.Destinations:Clear("manual")
	self:Update()
end

-- Parada antes do destino (#117): serviço ou coordenada entra no caminho em vez de trocar o destino.
-- `extra` vai junto na parada (short, service, npc). Ponto que não cai no mapa (zona que não se conhece) não entra:
-- diz no chat e devolve false, "place". A repetida também não: false, "dup" (calada).
function WP:AddStop(zone, x, y, label, map, extra)
	local s = { zone = zone, map = map, x = tonumber(x), y = tonumber(y), label = label or ns.L.STOP }
	if not (s.x and s.y and ns.Travel and ns.Travel.World(zone, s.x, s.y, map)) then
		local info = map and C_Map and C_Map.GetMapInfo(map)
		if zone then ns:Printf(ns.L.WAY_NOZONE, zone) else ns:Printf(ns.L.STOP_NOPLACE, info and info.name or "?") end
		return false, "place"
	end
	for k, v in pairs(extra or {}) do s[k] = v end
	local added = ns.Destinations:AddStop(s)
	self:Update()
	if ns.Viewer then ns.Viewer:Refresh() end
	return added, not added and "dup" or nil
end

-- parada numa coordenada: na lista, "Ponto 45.2, 30.1"; na seta, só "Ponto"
local function pointStop(self, zone, x, y, map)
	return self:AddStop(zone, x, y, ("%s %.1f, %.1f"):format(ns.L.WAYPOINT, x, y), map, { short = ns.L.WAYPOINT })
end

-- Zona digitada (em inglês ou no idioma do cliente, em qualquer caixa: "westfall") -> o nome que o mapa conhece;
-- a que não se acha volta como veio (e a parada recusa).
function WP.ZoneKey(zone)
	if not zone or ns.zoneMap[zone] or (ns.zoneUiMap and ns.zoneUiMap[zone]) then return zone end
	local low = zone:lower()
	for name in pairs(ns.zoneMap) do if name:lower() == low then return name end end
	for eng in pairs(ns.zoneUiMap or {}) do
		if eng:lower() == low or (ns.LocalizedZone and ns.LocalizedZone(eng):lower() == low) then return eng end
	end
	return zone
end

-- Limpar (painel Viagem, /ls way off): o destino manual e as paradas
function WP:ClearAll()
	ns.Destinations:ClearStops()
	self:ClearCustom()
end

-- /ls way e o campo do painel Viagem: sem zona, vale o mapa onde o jogador está. Vira parada; `direct`
-- (Shift no Ir) troca o destino, como antes do #117. Devolve false se o texto não é coordenada; false, true se a
-- parada não entrou e o chat já disse por quê (zona que não se conhece); true se entrou (ou já estava na fila).
function WP:Way(text, direct)
	local x, y, zone = WP.ParseWay(text)
	if not x then return false end
	zone = WP.ZoneKey(zone)
	local map = not zone and C_Map.GetBestMapForUnit("player") or nil
	if direct then self:SetCustom(zone, x, y, ns.L.WAYPOINT, map)
	else
		local added, why = pointStop(self, zone, x, y, map)
		if why == "place" then return false, true end
		if not added then return true end                    -- já estava na fila: nada a dizer
	end
	local info = map and C_Map.GetMapInfo(map)
	ns:Printf("%s: %s %.1f, %.1f", direct and ns.L.WAYPOINT or ns.L.STOP, zone or info and info.name or "?", x, y)
	return true
end

-- O destino manual e as paradas, para o Shift+clique saber se caiu em cima de um: { { dest, kind }, ... }
function WP.Marked()
	local D, out = ns.Destinations, {}
	local m = D:Get("manual")
	if m then out[1] = { dest = m, kind = "manual" } end
	for _, s in ipairs(D:Stops()) do out[#out + 1] = { dest = s, kind = "stop" } end
	return out
end

-- Shift+clique (mapa ou minimapa) em (uiMapID, x, y 0-100): em cima do destino manual ou de uma parada (`hit`,
-- de WP.Marked), tira; senão, parada nova ali (#117).
function WP:ClickDest(map, x, y, hit)
	if hit then
		if hit.kind == "manual" then
			self:ClearCustom()
			return ns:Print(ns.L.DEST_CLEARED)
		end
		ns.Destinations:RemoveStop(hit.dest)
		self:Update()
		return ns:Print(ns.L.STOP_REMOVED)
	end
	if not pointStop(self, nil, x, y, map) then return end    -- fora do mapa (já disse) ou já na fila
	local info = C_Map.GetMapInfo(map)
	ns:Printf("%s: %s %.1f, %.1f", ns.L.STOP, info and info.name or "?", x, y)
end

-- há destino que não é o guia (manual, parada ou corpo): a seta aparece mesmo com o guia fechado
local function explicitDest()
	local D = ns.Destinations
	return D and (D:Get("corpse") or D:Get("manual") or (D.Stops and D:Stops()[1])) and true or false
end

--------------------------------------------------------------------------------
-- Texto da perna: o que fazer e quanto tempo leva
--------------------------------------------------------------------------------
function WP.FmtTime(s)
	s = math.max(0, math.floor(s + 0.5))
	if s >= 3600 then return ("%dh%02dm"):format(math.floor(s / 3600), math.floor(s % 3600 / 60)) end
	if s >= 60 then return ("%dm%02ds"):format(math.floor(s / 60), s % 60) end
	return ("%ds"):format(s)
end

-- "x y [zona]" (vírgula também separa) -> x, y (0-100), zona ou nil
function WP.ParseWay(text)
	local x, y, zone = (text or ""):match("^%s*([%d%.]+)[%s,]+([%d%.]+)%s*(.-)%s*$")
	x, y = tonumber(x), tonumber(y)
	if not (x and y and x <= 100 and y <= 100) then return nil end
	return x, y, zone ~= "" and zone or nil
end

-- A parada em que a perna `i` termina e o que vem depois dela (#117): "Reparo · depois Silvermane Stalker". O
-- depois é a próxima parada da rota, senão o destino; a parada que fecha a rota não tem depois.
function WP.StopText(route, i)
	local L = ns.L
	local p = route.legs[i].parada
	local name = p.short or p.label or L.STOP
	local after
	for k = i + 1, #route.legs do
		local q = route.legs[k].parada
		if q then after = q.short or q.label; break end
	end
	if not after and i < #route.legs then after = route.dest and route.dest.label end
	return after and L.STOP_THEN:format(name, after) or name
end

-- `now` (hora do servidor): com horário de barco/zepelim, diz quando ele sai, chega ou se
-- é hora de embarcar.
-- voo que passa por outros sem pousar (#124): "passando por X, Y", os do meio pelo nome curto (antes da vírgula) | nil
function WP.ViaText(leg)
	if not (leg and leg.k == "flight" and leg.via and #leg.via > 0) then return nil end
	local curtos = {}
	for _, n in ipairs(leg.via) do curtos[#curtos + 1] = (tostring(n):match("^([^,]+)") or n) end
	return ns.L.LEG_VIA:format(table.concat(curtos, ", "))
end

function WP.LegText(route, i, secs, now)
	local L = ns.L
	local leg, nxt = route.legs[i], route.legs[i + 1]
	local text
	if leg.k == "walk" then
		if leg.parada then                -- termina numa parada: ela, não o transporte do trecho seguinte
			text = WP.StopText(route, i)
		elseif nxt and nxt.cave then      -- o alvo está numa caverna (#135): primeiro a entrada
			text = L.LEG_TO_CAVE:format(type(nxt.cave) == "string" and nxt.cave or L.CAVE_GENERIC)
		elseif nxt and nxt.k == "flight" then
			text = (nxt.discover and L.LEG_TO_NEW_FLIGHT or L.LEG_TO_FLIGHT):format(leg.name or "?")
		elseif nxt and nxt.k == "ship" then
			local ship = L["SHIP_" .. (nxt.ship or "boat")]
			text = nxt.name and L.LEG_TO_DOCK_TO:format(ship, nxt.name) or L.LEG_TO_DOCK:format(ship)
		elseif nxt and nxt.k == "tram" then
			text = L.LEG_TO_TRAM
		else
			text = route.dest and route.dest.label or L.DEST
		end
	elseif leg.k == "flight" then
		text = L.LEG_FLY:format(leg.name or "?")
		local via = WP.ViaText(leg)
		if via then text = text .. " · " .. via end
	elseif leg.k == "ship" then
		local ship = L["SHIP_" .. (leg.ship or "boat")]
		text = leg.name and L.LEG_SHIP_TO:format(ship, leg.name) or L.LEG_SHIP:format(ship)
	elseif leg.k == "tram" then
		text = L.LEG_TRAM
	elseif leg.k == "hearth" then
		text = leg.spell and L.LEG_RECALL or L.LEG_HEARTH
	else
		text = L.LEG_TELEPORT:format(leg.name or "")
	end
	local t = WP.FmtTime(secs or leg.s or 0)
	local sl = leg.k == "ship" and leg or (leg.k == "walk" and nxt and nxt.k == "ship" and nxt)
	if now and sl and sl.dep then
		local arrT = sl.dep - (sl.dock or 0)
		if sl ~= leg then
			t = t .. " · " .. L.SHIP_LEAVES:format(WP.FmtTime(math.max(0, sl.dep - now)))
		elseif now < arrT then
			t = L.SHIP_ARRIVES:format(WP.FmtTime(arrT - now))
		elseif now < sl.dep then
			t = L.SHIP_BOARD:format(WP.FmtTime(sl.dep - now))
		end
	end
	return ("%s · %s"):format(text, t)
end

-- ícone da perna de pedra ou teleporte (o que lançar)
local function legIcon(leg)
	if leg.k == "hearth" and leg.spell then return ns.SpellIcon(leg.spell) end
	if leg.k == "hearth" then return ns.ItemIcon(6948) end
	if leg.k == "teleport" and leg.item then return ns.ItemIcon(leg.item) end      -- transportador de engenharia
	if leg.k == "teleport" and leg.spell then return ns.SpellIcon(leg.spell) end
end

-- O alvo da seta: o fim da perna atual da rota. Na última perna até um passo do guia,
-- é o próprio objetivo (é ele que conclui o `goto` do passo). Sem rota: o destino ativo.
local legGoal = {}
function WP:PickTarget()
	local T = ns.Travel
	local route = T and T:Route()
	local leg = route and route.legs[route.leg]
	if leg then
		if route.leg == #route.legs and route.kind == "guide" and route.dest and route.dest.goal then
			return route.dest.goal
		end
		local secs = leg.s
		local p = leg.k == "walk" and T.PlayerWorld()
		if p and p.c == leg.b.c then
			local dx, dy = leg.b.x - p.x, leg.b.y - p.y
			local falta = leg.path and ns.Terrain and select(3, ns.Terrain.Ahead(leg.path, p, 0))
			secs = (falta or math.sqrt(dx * dx + dy * dy)) / T:Speed()
		end
		legGoal.verb, legGoal._leg, legGoal.world, legGoal.legKind = "goto_", true, leg.b, leg.k
		legGoal.boarded = leg.boarded and true or nil
		legGoal.text, legGoal.icon = WP.LegText(route, route.leg, secs, GetServerTime and GetServerTime()), legIcon(leg)
		legGoal.goto_ = nil
		return legGoal
	end
	local D = ns.Destinations
	local dest, kind
	if D then dest, kind = D:Active() end   -- `and` cortaria o kind
	-- a primeira parada vem antes do destino (#117); fantasma, o corpo antes de tudo
	local stop = kind ~= "corpse" and D and D.Stops and D:Stops()[1]
	if stop then
		local after = D:Stops()[2]
		after = after and (after.short or after.label) or dest and dest.label
		local name = stop.short or stop.label or ns.L.STOP
		return { verb = "goto_", text = after and ns.L.STOP_THEN:format(name, after) or name, _stop = stop,
			goto_ = { zone = stop.zone, map = stop.map, x = stop.x, y = stop.y, radius = 6 } }
	end
	if not dest then return nil end
	if kind == "guide" then return dest.goal end
	return { verb = "goto_", text = dest.label, _custom = kind == "manual", _corpse = kind == "corpse",
		goto_ = { zone = dest.zone, map = dest.map, x = dest.x, y = dest.y, radius = 6 } }
end

local function targetMapID(goal)
	if not goal.goto_ then return nil end        -- alvo de perna: ponto de mundo, sem mapa
	if goal.goto_.map then return goal.goto_.map end
	local z = goal.goto_.zone
	if z then
		if ns.zoneMap[z] then return ns.zoneMap[z] end                 -- visitada
		if ns.zoneUiMap and ns.zoneUiMap[z] then return ns.zoneUiMap[z] end  -- tabela shippada
	end
	return GetBestMap and GetBestMap("player")
end
ns.TargetMapID = targetMapID

-- Ponto (zona, x, y em 0-100) no mapa `shown`, em 0-1 — pode cair fora de 0-1. Mapa
-- de outra zona ou de continente: pela coordenada de mundo. Sem isso, com o mapa
-- aberto em Tirisfal e o alvo em Silverpine, nada se desenhava.
local GetMapPosFromWorld = C_Map and C_Map.GetMapPosFromWorldPos
function WP:MapPos(zone, x, y, shown)
	local tmap = targetMapID({ goto_ = { zone = zone } })
	if not (tmap and shown) then return nil end
	if tmap == shown then return x / 100, y / 100 end
	if not (GetWorldPos and GetMapPosFromWorld and mkVec) then return nil end
	local cont, wpos = GetWorldPos(tmap, mkVec(x / 100, y / 100))
	if not (cont and wpos) then return nil end
	local _, pos = GetMapPosFromWorld(cont, wpos, shown)
	if pos then return pos.x, pos.y end
end

-- O jogador no mapa `shown`, em 0-1 (pode cair fora: mapa de outra zona).
function WP:PlayerMapPos(shown)
	local pm = GetBestMap and GetBestMap("player")
	local p = pm and GetPlayerMapPos and GetPlayerMapPos(pm, "player")
	if not (p and shown) then return nil end
	if pm == shown then return p.x, p.y end
	if not (GetWorldPos and GetMapPosFromWorld) then return nil end
	local cont, wpos = GetWorldPos(pm, p)
	if not (cont and wpos) then return nil end
	local _, pos = GetMapPosFromWorld(cont, wpos, shown)
	if pos then return pos.x, pos.y end
end

-- Recorta o segmento (x0,y0)-(x1,y1) ao quadrado 0-1 do mapa (Liang-Barsky): a
-- linha até um alvo fora do mapa para na borda, na direção certa. nil se não cruza.
local t0, t1                          -- do recorte em curso (sem tabela por chamada: o mapa
local function lado(p, q)              -- recorta milhares de segmentos por segundo andando)
	if p == 0 then return q >= 0 end
	local r = q / p
	if p < 0 then
		if r > t1 then return false end
		if r > t0 then t0 = r end
	else
		if r < t0 then return false end
		if r < t1 then t1 = r end
	end
	return true
end
function WP.ClipSegment(x0, y0, x1, y1)
	local dx, dy = x1 - x0, y1 - y0
	t0, t1 = 0, 1
	if not (lado(-dx, x0) and lado(dx, 1 - x0) and lado(-dy, y0) and lado(dy, 1 - y0)) then return nil end
	return x0 + t0 * dx, y0 + t0 * dy, x0 + t1 * dx, y0 + t1 * dy
end

-- Ponto de mundo { c, x, y } no mapa `shown`, em 0-1 (pode cair fora).
function WP:WorldMapPos(w, shown)
	if not (w and shown and GetMapPosFromWorld and mkVec) then return nil end
	local _, pos = GetMapPosFromWorld(w.c, mkVec(w.x, w.y), shown)
	if pos then return pos.x, pos.y end
end

-- Perna a pé com caminho pelo terreno: a seta mira o ponto do caminho ~25 jd à frente e a
-- distância é a que falta por ele mais o afastamento (vale para o fim de perna e para o objetivo
-- do guia na última).
local function steer(goal)
	local T = ns.Travel
	local route = T and T:Route()
	local leg = route and route.legs[route.leg]
	if not (leg and leg.k == "walk" and leg.path and ns.Terrain) then return nil end
	if not (goal._leg or (route.dest and goal == route.dest.goal)) then return nil end
	local p = T.PlayerWorld()
	if not (p and p.c == leg.b.c) then return nil end
	-- o afastamento do caminho entra: a soma nunca é menor que a reta (o `goto` não conclui antes)
	local ax, ay, falta, fora = ns.Terrain.Ahead(leg.path, p, 25)
	return falta + fora, ax - p.x, ay - p.y
end

function WP:DistanceTo(goal)
	local sd, sx, sy = steer(goal)
	if sd then return sd, sx, sy end
	if goal.world then                        -- fim de perna da rota: já em coordenada de mundo
		local p = ns.Travel and ns.Travel.PlayerWorld()
		local w = goal.world
		if not p or p.c ~= w.c then return nil end
		local dx, dy = w.x - p.x, w.y - p.y
		return math.sqrt(dx * dx + dy * dy), dx, dy
	end
	if not (GetWorldPos and GetPlayerMapPos and mkVec) then return nil end
	local pmap = GetBestMap("player")
	local tmap = targetMapID(goal)
	if not (pmap and tmap) then return nil end
	local ppos = GetPlayerMapPos(pmap, "player")
	if not ppos then return nil end
	-- world-pos é global do continente: comparar por continente (pc==tc),
	-- não por mapa exato — assim funciona entre sub-zonas (ex: Stormwind City).
	local pc, pw = GetWorldPos(pmap, ppos)
	local tc, tw = GetWorldPos(tmap, mkVec(goal.goto_.x / 100, goal.goto_.y / 100))
	if not (pw and tw) or pc ~= tc then return nil end
	local dx, dy = tw.x - pw.x, tw.y - pw.y
	return math.sqrt(dx * dx + dy * dy), dx, dy
end

--------------------------------------------------------------------------------
-- Seta própria (issues #93 e #94): contorno, miolo e sombra (Media/nav-arrow*, tools/gen_media.py) girando juntos
-- sobre um brilho suave; embaixo, o texto solto no mundo, com sombra (como nos passos de viagem): a distância em
-- dourado e o destino em claro, até duas linhas. Cores do HUD: leem sobre qualquer chão, nos dois temas.
--------------------------------------------------------------------------------
local arrow

local function ensureArrow()
	if arrow then return arrow end
	local C = UI.HUD
	arrow = CreateFrame("Frame", "LodestarArrow", UIParent)
	arrow:SetSize(56, 56)
	local dbp = ns.db.arrow
	arrow:SetPoint(dbp.point or "CENTER", UIParent, dbp.point or "CENTER",
		dbp.x or 0, dbp.y or 150)
	arrow:SetMovable(true); arrow:EnableMouse(true)
	arrow:RegisterForDrag("LeftButton")
	-- arrastar move; clicar sem arrastar leva à próxima área de nascimento do objetivo (#121, SpawnMap.lua). O
	-- arrasto vale até o próximo apertar: o soltar dele, antes ou depois do OnDragStop, não conta como clique.
	arrow:SetScript("OnMouseDown", function(self) self._dragged = nil end)
	arrow:SetScript("OnDragStart", function(self) self._dragged = true; self:StartMoving() end)
	arrow:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, _, x, y = self:GetPoint()
		dbp.point, dbp.x, dbp.y = p, x, y
	end)
	local function tip(self)
		if not GameTooltip then return end
		local hint = ns.SpawnAreas and ns.SpawnAreas.ArrowHint and ns.SpawnAreas.ArrowHint()
		if not hint then
			if GameTooltip:GetOwner() == self then GameTooltip:Hide() end
			return
		end
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(hint, 1, 1, 1, true)
		GameTooltip:Show()
	end
	arrow:SetScript("OnMouseUp", function(self, button)
		if button ~= "LeftButton" or self._dragged then return end
		if not (ns.SpawnAreas and ns.SpawnAreas.Click and ns.SpawnAreas.Click()) then return end
		-- o tooltip aberto segue a área nova ("área 2 de 5"), não fica na de antes
		if GameTooltip and GameTooltip:GetOwner() == self then tip(self) end
	end)
	arrow:SetScript("OnEnter", tip)
	arrow:SetScript("OnLeave", function(self)
		if GameTooltip and GameTooltip:GetOwner() == self then GameTooltip:Hide() end
	end)

	-- o brilho atrás (da cor da seta, bem fraco)
	arrow.glow = UI.Media(arrow, "glow", "BACKGROUND")
	arrow.glow:SetSize(96, 96); arrow.glow:SetPoint("CENTER")
	arrow.glow:SetVertexColor(C.accentBright[1], C.accentBright[2], C.accentBright[3], 0.28)

	local function layer(file, lvl, sub)
		local t = arrow:CreateTexture(nil, lvl, nil, sub)
		t:SetTexture(UI.MEDIA .. file); t:SetSize(50, 50); t:SetPoint("CENTER")
		return t
	end
	arrow.shadow = layer("nav-arrow-shadow", "BORDER")
	arrow.shadow:ClearAllPoints(); arrow.shadow:SetPoint("CENTER", 0, -3)
	arrow.shadow:SetVertexColor(0, 0, 0, 0.55)
	arrow.edge = layer("nav-arrow", "ARTWORK", 1)
	arrow.edge:SetVertexColor(0.10, 0.08, 0.05, 0.95)
	arrow.tex = layer("nav-arrow-fill", "ARTWORK", 2)
	arrow.tex:SetVertexColor(UI.unpackc(C.accentBright))

	-- o rótulo: texto solto, centrado, com sombra
	local plate = CreateFrame("Frame", nil, arrow)
	plate:SetPoint("TOP", arrow, "BOTTOM", 0, -2)
	plate:SetSize(240, 48)
	arrow.plate = plate
	arrow.dist = plate:CreateFontString(nil, "OVERLAY")
	-- contorno escuro e sombra: o texto solto lê sobre chão claro (pedra, neve, areia)
	UI.SetFont(arrow.dist, 16, { num = true, hud = true, color = C.accentBright, outline = "OUTLINE" })
	arrow.dist:SetPoint("TOP", 0, 0)
	arrow.name = plate:CreateFontString(nil, "OVERLAY")
	UI.SetFont(arrow.name, 12.5, { bold = true, hud = true, color = C.active, outline = "OUTLINE" })
	arrow.name:SetPoint("TOP", arrow.dist, "BOTTOM", 0, -3)
	arrow.name:SetWidth(240)
	arrow.name:SetJustifyH("CENTER"); arrow.name:SetWordWrap(true)
	if arrow.name.SetMaxLines then arrow.name:SetMaxLines(4) end
	-- ícone do que lançar (pedra de lar, teleporte, barco), no lugar da seta
	arrow.icon = arrow:CreateTexture(nil, "OVERLAY")
	arrow.icon:SetSize(34, 34); arrow.icon:SetPoint("CENTER"); arrow.icon:Hide()
	return arrow
end

-- a seta (as três camadas juntas)
-- o brilho fica com o ícone (barco, pedra de lar) quando a seta some, como nos passos de viagem
-- `espera`: a perna parada vai mostrar a espera (showWait) — não esconde e mostra de novo a cada tique (piscaria)
local function needle(a, on, espera)
	a.tex:SetShown(on); a.edge:SetShown(on); a.shadow:SetShown(on)
	a.glow:SetShown(on or a.icon:IsShown())
	if a.wait and not espera then a.wait:Hide() end
end

-- Espera de barco, zepelim e bonde (issue #110): no lugar da seta, um anel com pontos girando (rastro que some) e o
-- relógio no meio; a bordo, mais devagar e com a bandeira. O brilho pulsa. Só textura e um OnUpdate, que para
-- junto quando o quadro some.
local WAIT_N, WAIT_R = 8, 20
local function ensureWait(a)
	if a.wait then return a.wait end
	local C = UI.HUD
	local w = CreateFrame("Frame", nil, a)
	w:SetAllPoints()
	w.ring = UI.Media(w, "ring", "BORDER"); w.ring:SetSize(50, 50); w.ring:SetPoint("CENTER")
	w.ring:SetVertexColor(C.amber[1], C.amber[2], C.amber[3], 0.22)
	w.dots = {}
	for i = 1, WAIT_N do
		local d = UI.Media(w, "dot", "ARTWORK"); d:SetSize(7, 7)
		local ang = (i - 1) / WAIT_N * 2 * math.pi       -- no sentido do relógio, a partir do topo
		d:SetPoint("CENTER", w, "CENTER", math.sin(ang) * WAIT_R, math.cos(ang) * WAIT_R)
		d:SetVertexColor(UI.unpackc(C.amber))
		w.dots[i] = d
	end
	w.glyph = UI.Glyph(w, "relogio", "OVERLAY", 64); w.glyph:SetSize(18, 18); w.glyph:SetPoint("CENTER")
	w.glyph:SetVertexColor(UI.unpackc(C.active))
	w.t, w.g, w.period = 0, 0, 1.2
	local function pulso(self) return 0.75 + 0.25 * math.sin(self.g * 2 * math.pi) end
	w.Pulso = pulso
	w:SetScript("OnUpdate", function(self, el)
		self.t = (self.t + el / self.period) % 1
		self.g = (self.g + el / 3) % 1                       -- o brilho pulsa devagar (3 s), no seu próprio passo
		local head = self.t * WAIT_N
		for i, d in ipairs(self.dots) do
			local atras = (head - (i - 1)) % WAIT_N           -- o quanto este ponto ficou para trás da cabeça
			d:SetAlpha(math.max(0.15, 1 - atras / WAIT_N * 1.5))
		end
		a.glow:SetAlpha(pulso(self))
	end)
	w:SetScript("OnHide", function() a.glow:SetAlpha(1) end)
	w:Hide()
	a.wait = w
	return w
end
local function showWait(a, boarded)
	local w = ensureWait(a)
	w.period = boarded and 2.4 or 1.2
	w.glyph:SetTexture(UI.GLYPH .. (boarded and "bandeira" or "relogio") .. "-64")
	local c = UI.HUD.amber
	a.glow:SetVertexColor(c[1], c[2], c[3], 0.28); a.glow:Show()
	a.glow:SetAlpha(w:Pulso())
	w:Show()
end
local function turn(a, rel) a.tex:SetRotation(rel); a.edge:SetRotation(rel); a.shadow:SetRotation(rel) end
local function tint(a, c)
	c = c or UI.HUD.accentBright
	a.tex:SetVertexColor(UI.unpackc(c))
	a.glow:SetVertexColor(c[1], c[2], c[3], 0.28)
end

local function verbWord(goal)
	if goal.verb == "note" then return "" end
	return ns.L["VERB_" .. (goal.verb == "goto_" and "goto" or goal.verb)] or ns.L.VERB_goto
end

-- nome localizado (quest usa nome do client)
local function goalName(goal)
	if (goal.verb == "accept" or goal.verb == "turnin") and goal.id
		and C_QuestLog and C_QuestLog.GetTitleForQuestID then
		local n = C_QuestLog.GetTitleForQuestID(goal.id)
		if n and n ~= "" then return n end
	end
	return goal.text or ""
end

-- nome localizado da zona (para casar com GetZoneText do client)
local localizedZone = ns.LocalizedZone

--------------------------------------------------------------------------------
-- Em VIAGEM (voo/táxi): a direção não importa — mostra ETA (distância restante ÷
-- velocidade real medida por delta de posição). Detecta via UnitOnTaxi.
--------------------------------------------------------------------------------
local taxi = { lastPW = nil, lastT = nil, speed = 0 }
local function fmtETA(s)
	s = math.max(0, math.floor(s + 0.5))
	if s >= 60 then return ("~%dm%02ds"):format(math.floor(s / 60), s % 60) end
	return ("~%ds"):format(s)
end
local function transitETA(goal)
	local pmap = GetBestMap and GetBestMap("player")
	local ppos = pmap and GetPlayerMapPos and GetPlayerMapPos(pmap, "player")
	if not (ppos and GetWorldPos) then return nil end
	local _, pw = GetWorldPos(pmap, ppos)
	if not pw then return nil end
	local now = GetTime and GetTime() or 0
	if taxi.lastPW and taxi.lastT and now > taxi.lastT then
		local dx, dy = pw.x - taxi.lastPW.x, pw.y - taxi.lastPW.y
		local inst = math.sqrt(dx * dx + dy * dy) / (now - taxi.lastT)   -- jardas/seg
		taxi.speed = (taxi.speed > 0) and (taxi.speed * 0.7 + inst * 0.3) or inst
	end
	taxi.lastPW, taxi.lastT = pw, now
	local d = WP:DistanceTo(goal)
	if d and taxi.speed > 1 then return d / taxi.speed end
	return nil
end
local function showTransit(a, goal)
	local C = UI.HUD          -- sobre o mundo: a paleta fixa (UI.lua)
	a:Show(); needle(a, true)
	turn(a, 0)          -- estático: em voo a direção não guia
	tint(a, C.amber)
	local eta = transitETA(goal)
	a.dist:SetTextColor(UI.unpackc(C.amber))
	a.dist:SetText(eta and fmtETA(eta) or "…")
	a.name:SetTextColor(UI.unpackc(C.active))
	local zone = goal.goto_ and goal.goto_.zone
	a.name:SetText(ns.L.IN_FLIGHT .. (zone and (": " .. localizedZone(zone)) or ""))
end

-- Seta de uma perna da rota: a pé aponta para o fim dela; barco e bonde não têm direção —
-- dizem o que fazer. Pedra e teleporte dizem e seguem apontando (com o ícone do que lançar):
-- são opcionais, e quem prefere ir a pé não fica sem seta.
local STILL = { ship = true, tram = true }
local function legArrow(a, goal)
	local C = UI.HUD          -- sobre o mundo: a paleta fixa (UI.lua)
	a:Show()
	if goal.icon then a.icon:SetTexture(goal.icon); a.icon:Show() else a.icon:Hide() end
	local dist, dx, dy
	if not STILL[goal.legKind] then dist, dx, dy = WP:DistanceTo(goal) end
	if not dist then
		local espera = STILL[goal.legKind] and not goal.icon
		needle(a, false, espera)
		if espera then showWait(a, goal.boarded) end
		a.dist:SetText("")
		a.name:SetTextColor(UI.unpackc(C.amber))
		a.name:SetText(goal.text or "")
		return
	end
	needle(a, true)
	local rel = math.atan2(dy, dx) - (GetPlayerFacing and GetPlayerFacing() or 0) + (ns.db.arrow.offset or 0)
	turn(a, rel)
	local near = dist <= 14
	tint(a, near and C.done or nil)
	a.dist:SetTextColor(UI.unpackc(near and C.done or C.amber))
	a.dist:SetText(ns.L.YARDS:format(dist))
	a.name:SetTextColor(UI.unpackc(C.active))
	a.name:SetText(goal.text or "")
end

local function updateArrow(goal)
	local a = ensureArrow()
	local C = UI.HUD          -- sobre o mundo: a paleta fixa (UI.lua)

	if UnitOnTaxi and UnitOnTaxi("player") then a.icon:Hide(); showTransit(a, goal); return end
	taxi.lastPW, taxi.lastT, taxi.speed = nil, nil, 0      -- fora do voo: reseta o tracking
	if goal._leg then return legArrow(a, goal) end
	a.icon:Hide()

	-- sem rota (outro continente sem ligação, instância): "Vá para <zona>"
	local dist, dx, dy = WP:DistanceTo(goal)
	if not dist then
		-- destino em outro continente: sem direção, mas mostra p/ onde viajar
		if goal.goto_ and goal.goto_.zone then
			needle(a, false)
			a.dist:SetText("")
			a.name:SetTextColor(UI.unpackc(C.amber))
			a.name:SetText(ns.L.OUT_OF_ZONE:format(localizedZone(goal.goto_.zone)))
			a:Show()
		else
			a:Hide()
		end
		return
	end
	needle(a, true); a:Show()
	local bearing = math.atan2(dy, dx)
	local facing = GetPlayerFacing and GetPlayerFacing() or 0
	local rel = bearing - facing + (ns.db.arrow.offset or 0)
	turn(a, rel)

	-- Fora da zona-alvo? Modo GLOBAL: aponta pra zona, não finge apontar o objetivo.
	local tzone = goal.goto_ and goal.goto_.zone
	local outOfZone = tzone and ns.TravelPlanner and not ns.TravelPlanner:InZone(tzone)

	a.dist:SetText(ns.L.YARDS:format(dist))
	if outOfZone then
		tint(a, C.amber)          -- âmbar = viagem
		a.name:SetTextColor(UI.unpackc(C.active))
		a.dist:SetTextColor(UI.unpackc(C.amber))           -- "Vá para X": distância ajuda (andar/voar)
		a.name:SetText(ns.L.OUT_OF_ZONE:format(localizedZone(tzone)))
	else
		local near = dist <= 14                             -- modo local/preciso
		tint(a, near and C.done or nil)
		a.dist:SetTextColor(UI.unpackc(near and C.done or C.accentBright))
		a.name:SetTextColor(UI.unpackc(C.active))
		local text = ("%s: %s"):format(verbWord(goal), ns:LocalizeText(goalName(goal)))
		-- na área de nascimento (#121): qual delas, de quantas (o clique leva à próxima)
		if goal._spawn then text = ("%s · %s"):format(text, goal._spawn) end
		a.name:SetText(text)
	end
end

--------------------------------------------------------------------------------
function WP:Update()
	local goal = self:PickTarget()
	-- waypoint avulso (/way, treinador) aparece mesmo sem guia / com guia fechado
	if not goal or not (ns.db and ns.db.arrow.enabled) or not (explicitDest() or ns:UIShown()) then
		if arrow then arrow:Hide() end
		return
	end
	updateArrow(goal)
end

-- ticker: rotação/distância e proximidade -> conclui `goto`
ns:Every(0.1, function()
	if not (explicitDest() or ns:UIShown()) then if arrow then arrow:Hide() end return end
	local goal = WP:PickTarget()
	if not goal then if arrow then arrow:Hide() end return end
	updateArrow(goal)
	if UnitOnTaxi and UnitOnTaxi("player") then return end   -- em voo: não "chega" sobrevoando
	if goal._leg then return end                              -- perna da rota: o Travel acompanha
	local dist = WP:DistanceTo(goal)
	if dist then
		local radius = (goal.goto_.radius or 0) > 0 and goal.goto_.radius or 12
		if goal.verb == "goto_" and dist <= radius then
			if goal._custom then
				WP:ClearCustom()          -- chegou ao destino avulso: volta ao guia
			elseif goal._stop then
				ns.Destinations:DoneStop(goal._stop)     -- chegou à parada (sem rota): a seta segue para a próxima
				WP:Update()
			elseif not goal._reached then
				goal._reached = true
				ns:CheckProgress()
			end
		end
	end
end)

ns:On("_GUIDE_LOADED", function() WP:Update() end)
