--=============================================================================
-- Compat: tudo que depende do cliente mora aqui. Nenhum módulo espalha guarda
-- de C_* nem testa versão por conta própria.
--
-- O Lodestar é WoW: Forever e só ("Project Camelot", 1.60.x, interface 160xx).
-- Aquele cliente roda a interface de RETAIL sobre conteúdo vanilla: tem Secret
-- Values e tooltip de retail, e reporta WOW_PROJECT_ID = 1, igual ao retail —
-- então o número de interface é a única coisa que identifica ele.
--=============================================================================
local ADDON, ns = ...

local version, build, _, interface = GetBuildInfo()
interface = tonumber(interface) or 0

ns.Client = {
	version   = version,
	build     = build,
	interface = interface,
	-- Só para diagnóstico: o .toc já restringe a carga. Se alguém forçar
	-- "carregar desatualizados" em outro cliente, o addon avisa em vez de
	-- se comportar de um jeito que ninguém previu.
	isForever = interface >= 16000 and interface < 20000,
}

-- Nível máximo: quem responde é o cliente (o beta está capado em 30).
local function askedMaxLevel(fn)
	local n = fn and tonumber(fn())
	if n and n > 0 then return n end     -- 0 é verdadeiro em Lua: mataria o ETA calado
end
ns.Client.maxLevel = askedMaxLevel(GetMaxLevelForPlayerExpansion)
	or askedMaxLevel(GetMaxPlayerLevel)
	or 60

--------------------------------------------------------------------------------
-- Secret Values
--
-- Quando a identidade de uma unidade é restrita, ou o chat entra em lockdown, o
-- valor chega "secreto": dá pra repassar, mas comparar, concatenar, formatar ou
-- fatiar ESTOURA. Quem lê, pergunta antes.
--
-- Na prática, neste cliente, o que é secreto é estado de COMBATE (vida, auras,
-- cast, ameaça). Identidade de NPC vem limpa — colhemos id e nome de quest giver
-- sem problema. Mas a doc gerada marca UnitGUID/UnitName com os predicados
-- SecretWhenUnitIdentityRestricted / SecretWhenUnitNameIdentityRestricted — e
-- já pegou: o token do tooltip de mundo vem do UnitTokenFromGUID, com o mesmo
-- predicado, e pode chegar secreto (ver HookUnitTooltip). Então perguntamos
-- antes em vez de depender de um comportamento que pode apertar.
--------------------------------------------------------------------------------
function ns.IsSecret(...)
	if not issecretvalue then return false end
	for i = 1, select("#", ...) do
		if issecretvalue((select(i, ...))) then return true end
	end
	return false
end

-- O nome do jogador como o remetente de addon-message o escreve: no Forever,
-- "Nome Sobrenome" (UnitName dá só o nome). Mesma regra da ChehulNet.
function ns.PlayerName()
	if C_PlayerInfo and C_PlayerInfo.ShouldDisplaySurname and C_PlayerInfo.ShouldDisplaySurname() then
		local first, surname = UnitFullName("player")
		if not ns.IsSecret(first, surname) and first and surname and surname ~= "" then
			return first .. " " .. surname
		end
	end
	return UnitName("player") or "?"
end

-- Nome da zona (chave em inglês dos guias) no idioma do cliente, pelo mapa.
function ns.LocalizedZone(engZone)
	if ns.zoneUiMap and ns.zoneUiMap[engZone] and C_Map and C_Map.GetMapInfo then
		local info = C_Map.GetMapInfo(ns.zoneUiMap[engZone])
		if info and info.name then return info.name end
	end
	return engZone
end

-- "Creature-0-4467-0-25-6-000019B300" -> 6. GUID de jogador, secreto ou fora do
-- formato: nil — fatiar um secreto estoura.
function ns.NpcID(guid)
	if not guid or ns.IsSecret(guid) then return nil end
	local kind, _, _, _, _, id = strsplit("-", guid)
	if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
	return nil
end

--------------------------------------------------------------------------------
-- Item, magia, perícia e dinheiro: neste cliente só nos namespaces. Os globais antigos
-- (GetItemInfo, GetItemCount, GetSpellInfo...) saíram junto com o
-- Blizzard_DeprecatedItemScript, e a guarda `GetItemCount and` só desliga o recurso calada.
-- tools/forever-guides.lua reprova quem chamar os nomes antigos.
--------------------------------------------------------------------------------
local function nada() end
local Item, Spell, Skill, Book = C_Item or {}, C_Spell or {}, C_SkillInfo or {}, C_SpellBook or {}

ns.ItemInfo        = Item.GetItemInfo or nada         -- mesmos retornos do GetItemInfo antigo
ns.ItemInfoInstant = Item.GetItemInfoInstant or nada
ns.ItemStats       = Item.GetItemStats or nada
ns.ItemIcon        = Item.GetItemIconByID or nada
ns.IsEquippable    = Item.IsEquippableItem or nada
ns.IsEquipped      = Item.IsEquippedItem or nada
ns.ItemCount       = Item.GetItemCount or function() return 0 end
ns.ItemSpell       = Item.GetItemSpell or nada        -- nome e id do feitiço que o item lança
ns.IsUsableItem    = Item.IsUsableItem or function() return true end
ns.SpellIcon       = Spell.GetSpellTexture or nada
ns.IsSpellKnown    = Book.IsSpellKnown or IsSpellKnown or nada
ns.NumSkillLines   = Skill.GetNumSkillLines or function() return 0 end
ns.SkillLine       = Skill.GetSkillLineInfo or nada   -- tabela: name, isHeader, rank, isAbandonable
ns.SkillLineByID   = Skill.GetSkillLineInfoByID       -- a linha pelo id (skillID, rank, maxRank), ou nil

function ns.SpellName(id)
	local info = Spell.GetSpellInfo and Spell.GetSpellInfo(id)
	return info and info.name
end

-- Início e duração da recarga, como o GetSpellCooldown antigo. Com as recargas restritas o
-- valor chega secreto e a conta estouraria: fica sem resposta, que é o mesmo que pronta.
function ns.SpellCooldown(id)
	local info = Spell.GetSpellCooldown and Spell.GetSpellCooldown(id)
	if not info or ns.IsSecret(info.startTime, info.duration) then return nil end
	return info.startTime, info.duration
end

-- A recarga de um item (início, duração). Secreta ou sem a API: sem resposta, que é o mesmo que pronta.
function ns.ItemCooldown(id)
	local f = (C_Container and C_Container.GetItemCooldown) or Item.GetItemCooldown
	if not f then return nil end
	local start, duration = f(id)
	if ns.IsSecret(start, duration) then return nil end
	return start, duration
end

function ns.CoinText(copper)
	local f = C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString
	return f and f(copper) or tostring(copper)
end

--------------------------------------------------------------------------------
-- Tooltip: aqui é o de retail, entrada pelo TooltipDataProcessor — um registro
-- por tipo de dado, servindo todos os tooltips de uma vez.
--------------------------------------------------------------------------------
function ns.HookUnitTooltip(fn)          -- fn(tooltip, unit)
	if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum
		and Enum.TooltipDataType and Enum.TooltipDataType.Unit
		and TooltipUtil and TooltipUtil.GetDisplayedUnit then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tt)
			-- O token do tooltip de mundo (mouseover) pode chegar secreto, e UnitGUID
			-- recusa argumento secreto vindo de addon: estoura a cada frame do mouse.
			local _, unit = TooltipUtil.GetDisplayedUnit(tt)
			if unit and not ns.IsSecret(unit) then fn(tt, unit) end
		end)
		return true
	end
	return false
end
