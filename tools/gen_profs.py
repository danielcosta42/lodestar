"""Gera ProfData.lua (#149, specs/profissoes): os dados das rotas de profissão.

Fontes:
- coleta: o skill de cada nó de minério e erva e os cardumes de pesca do pfQuest (MIT, db/meta.lua: "mines",
  "herbs", "fish"; os nomes de db/enUS/objects.lua); onde eles nascem, do banco do Forever
  (tools/build/forever/objects.json, coordenada do Forever) — pelo nome, então o nó novo do Forever com o nome de
  um conhecido entra também;
- esfolar: as feras do banco do Forever (npcs.json) pelo nome (`FERAS`), comuns, com nível e onde nascem;
- pesca: o nível de pesca de cada zona (cmangos `skill_fishing_base_level`) e os cardumes de lá;
- criação: SkillLineAbility, SpellReagents, SpellEffect e SpellName do cliente 1.60.1.71139 (wago.tools, em
  tools/build/): a receita, as cores (amarelo e cinza; o verde é o meio), os reagentes e o item feito;
- de onde se aprende cada receita e com que skill (o cliente não traz: MinSkillLineRank vem 1): o treinador do
  cmangos classic-db (GPL-2.0, o jogo clássico 1.12; npc_trainer + o feitiço de ensinar do spell_template), a
  aprendida junto com a profissão (AcquireMethod 1 do cliente — as novas do Forever também), ou o item de receita do
  banco ("Plans: X"...) pelo nome, com o skill do ItemSparse; a que não sai de nenhum desses fica de fora;
- os treinadores de cada profissão e até que rank cada um ensina (cmangos), onde ficam (banco do Forever);
- de onde vem cada reagente: vendedor (banco; o de estoque limitado no cmangos — Lhara, da Feira — não conta), o nó
  de coleta ou a fera (pelo nome), o pano (drop); esfolar: só a fera (Beast) com esfola no cmangos;
- pesca: os cardumes e os NPCs de pesca da zona (pescador, fornecedor: à beira d'água); o peixe dos reagentes, a
  chance por zona, subzona com loot próprio e cardume (fishing_loot_template e gameobject_loot_template do cmangos,
  sem o da estação).

    python3 tools/gen_profs.py <pasta do QuestieDB> <pasta do pfQuest> <ClassicDB_*.sql.gz do cmangos>
"""
import csv
import json
import os
import re
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from questiedb import entidades_fonte  # noqa: E402
from cmangos import tabelas  # noqa: E402

BUILD = os.path.join(HERE, "build")
FOREVER = os.path.join(BUILD, "forever")
CLIENTE = "1.60.1.71139"
OUT = os.path.join(HERE, "..", "ProfData.lua")

MINING, HERB, SKIN, FISH = 186, 182, 393, 356
CRIACAO = {171: "Alchemy", 164: "Blacksmithing", 333: "Enchanting", 202: "Engineering", 165: "Leatherworking",
           197: "Tailoring", 185: "Cooking", 129: "First Aid"}
SOD = range(400000, 1000000)  # feitiços do Season of Discovery: fora (os novos do Forever passam de 1000000)
# a fera nova do Forever (fora do cmangos): pelo fim do nome. Fora os tipos que o cmangos não esfola: a aranha (dá
# seda), o caranguejo (Crawler: 0 de 26 da família 8), a ave de carniça (Buzzard, Vulture, Condor, Swoop,
# Fleshripper: 3 de 36 da família 7) e a coruja (Owl: 0 de 10 da família 26)
FERAS = ("Wolf", "Worg", "Boar", "Bear", "Grizzly", "Panther", "Tiger", "Lion", "Lioness", "Lynx", "Cougar",
         "Leopard", "Jaguar", "Raptor", "Crocolisk", "Plainstrider", "Kodo", "Hyena", "Stag", "Ram", "Gorilla",
         "Silverback", "Thunder Lizard", "Thunderhead", "Basilisk", "Scorpid", "Turtle", "Tortoise", "Snapjaw",
         "Bat", "Wind Serpent", "Devilsaur", "Stegodon", "Diemetradon", "Ravasaur", "Pterrordax", "Threshadon",
         "Prowler", "Mountain Lion", "Zhevra", "Thunderhawk", "Mastiff", "Hound", "Chimaera", "Ironfur",
         "Shardtooth", "Frostsaber", "Nightsaber", "Shadowcat", "Hippogryph", "Gryphon", "Strider")
# a zona e o skill de pesca dela (o jogo clássico: o mínimo para não escapar é este + 95)
# a subzona de pesca que é vila de uma facção (o loot dela é o do mar ou o próprio): a outra facção não vai pescar lá
CIDADE = {"Southshore": "A", "Theramore Isle": "A", "Menethil Harbor": "A", "Feathermoon Stronghold": "A",
          "Rut'theran Village": "A", "Shadowprey Village": "H", "Grom'gol Base Camp": "H", "Sen'jin Village": "H",
          "Revantusk Village": "H", "Tor'kren Farm": "H"}
# o que o nó dá (o minério e a pedra; a erva tem o nome do nó)
MINERIO = {"Copper Vein": ["Copper Ore", "Rough Stone"], "Tin Vein": ["Tin Ore", "Coarse Stone"],
           "Silver Vein": ["Silver Ore"], "Iron Deposit": ["Iron Ore", "Heavy Stone"], "Gold Vein": ["Gold Ore"],
           "Mithril Deposit": ["Mithril Ore", "Solid Stone"], "Truesilver Deposit": ["Truesilver Ore"],
           "Dark Iron Deposit": ["Dark Iron Ore"], "Small Thorium Vein": ["Thorium Ore", "Dense Stone"],
           "Rich Thorium Vein": ["Thorium Ore", "Dense Stone"], "Incendicite Mineral Vein": ["Incendicite Ore"],
           "Indurium Mineral Vein": ["Indurium Ore"], "Lesser Bloodstone Deposit": ["Lesser Bloodstone Ore"]}
# o couro pelo nível da fera (o que ela mais dá)
COURO = [(20, "Light Leather"), (30, "Medium Leather"), (40, "Heavy Leather"), (50, "Thick Leather"),
         (99, "Rugged Leather")]
PANO = {"Linen Cloth", "Wool Cloth", "Silk Cloth", "Mageweave Cloth", "Runecloth", "Felcloth"}
# os ranks que nenhum treinador ensina (o jogo clássico): o Especialista é um livro (os vendedores do banco) e o
# Artesão, uma quest (o cmangos confere: a quest dá o feitiço do rank). rank -> ("book", item) | ("quest", {facção: q})
ESPECIAIS = {
    185: {"EXPERT": ("book", 16072), "ARTISAN": ("quest", {"A": 6610, "H": 6610})},   # Clamlette Surprise
    129: {"EXPERT": ("book", 16084), "ARTISAN": ("quest", {"A": 6624, "H": 6622})},   # Triage
    356: {"EXPERT": ("book", 16083), "ARTISAN": ("quest", {"A": 6607, "H": 6607})},   # Nat Pagle
}
LINHAS = {MINING: "Mining", HERB: "Herbalism", SKIN: "Skinning", FISH: "Fishing", **CRIACAO}
# o feitiço de rank pelo skill pedido no treinador -> o teto que ele dá
RANK_TETO = {0: 75, 1: 75, 50: 150, 125: 225, 200: 300}
# o agente do Mercado Negro (Mister Graphed, em Riverglades) não é vendedor comum: o Pristine Leather só ele vende
MERCADO_NEGRO = re.compile(r"Black Market")
# o treinador de especialização (Goblin, Gnomo, Dragonscale, Elemental, Tribal, Armorsmith, Weaponsmith...): só ensina
# quem escolheu a especialização — fora
ESPECIALIZACAO = re.compile(r"Dragonscale|Elemental|Tribal|Goblin|Gnome|Crafter|Weaponsmith|Armorsmith")
# o couro e o skill de esfolar das feras que o dão (o nível de baixo da faixa do COURO)
COURO_SKILL = {"Light Leather": 1, "Medium Leather": 100, "Heavy Leather": 150, "Thick Leather": 200,
               "Rugged Leather": 250}
# o NPC dentro de instância (o banco não tem a posição): a entrada dela
DENTRO = {11073: ("Badlands", 42.9, 13.6, "Uldaman")}
PEIXE_MIN = 0.15                     # a chance mínima por lançamento para a zona contar como lugar do peixe
LINHA_DO_ITEM = {129: {129, 2942}}   # a linha que o item de receita pede (o Forever dá 2942 aos Primeiros Socorros)
RECEITA = re.compile(r"^(?:Plans|Recipe|Pattern|Formula|Schematic|Manual|Design): (.+)$")


def csv_db2(nome):
    path = os.path.join(BUILD, "%s-%s.csv" % (nome, CLIENTE))
    if not os.path.exists(path):
        sys.exit("falta %s (baixe de https://wago.tools/db2/%s/csv?build=%s)" % (path, nome, CLIENTE))
    with open(path, encoding="utf-8") as fh:
        return list(csv.DictReader(fh))


def b36(n):
    n = max(0, min(1295, int(round(n))))
    d = "0123456789abcdefghijklmnopqrstuvwxyz"
    return d[n // 36] + d[n % 36]


def pontos(lista):
    """[(x, y)] em 0-100 -> "xxyy..." (2 letras base 36 cada, x10); sem os pontos fora do mapa e repetidos."""
    vistos, out = set(), []
    for x, y in lista:
        if x < 0 or y < 0:
            continue
        k = (round(x * 10), round(y * 10))
        if k in vistos:
            continue
        vistos.add(k)
        out.append(b36(k[0]) + b36(k[1]))
    return "".join(out)


def lua_str(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def meta_pfquest(pfquest):
    texto = open(os.path.join(pfquest, "db", "meta.lua"), encoding="utf-8").read()
    out = {}
    for cat in ("mines", "herbs", "fish"):
        m = re.search(r'\["%s"\] = \{(.*?)\n  \},' % cat, texto, re.S)
        out[cat] = {-int(k): v for k, v in re.findall(r'\[(-?\d+)\] = ("?[\w]+"?)', m.group(1))}
    nomes = {}
    for k, v in re.findall(r'^\s*\[(\d+)\] = "((?:[^"\\]|\\.)*)",', open(
            os.path.join(pfquest, "db", "enUS", "objects.lua"), encoding="utf-8").read(), re.M):
        nomes[int(k)] = re.sub(r"\\(.)", r"\1", v)    # \" e \' (Khadgar\'s Whisker, Arthas\' Tears)
    return out, nomes


def main(argv):
    if len(argv) < 3:
        sys.exit(__doc__)
    pasta, pfquest, dump = argv[0], argv[1], argv[2]
    cm = tabelas(dump, ["npc_trainer", "npc_trainer_template", "creature_template", "spell_template", "npc_vendor",
                        "npc_vendor_template", "quest_template", "creature", "game_event_creature",
                        "fishing_loot_template", "reference_loot_template", "skill_fishing_base_level",
                        "gameobject_template", "gameobject_loot_template"])
    ct = {int(r["Entry"]): r for r in cm["creature_template"]}
    objs = json.load(open(os.path.join(FOREVER, "objects.json"), encoding="utf-8"))
    npcs = json.load(open(os.path.join(FOREVER, "npcs.json"), encoding="utf-8"))
    zonas = json.load(open(os.path.join(FOREVER, "zones.json"), encoding="utf-8"))
    itens = {int(k): v for k, v in entidades_fonte(pasta)["Item"].items()}
    meta, pfnomes = meta_pfquest(pfquest)

    def zona(z):
        n = (zonas.get(str(z)) or {}).get("name")
        return n if n and " - " not in n else None

    # -- coleta: o skill de cada nome de nó, e onde nascem os objetos com esse nome
    skill_nome = {MINING: {}, HERB: {}}
    for cat, linha in (("mines", MINING), ("herbs", HERB)):
        for oid, s in meta[cat].items():
            n = pfnomes.get(oid)
            if n and s.isdigit():
                skill_nome[linha][n] = min(int(s), skill_nome[linha].get(n, 999))
    nos = {MINING: defaultdict(lambda: defaultdict(list)), HERB: defaultdict(lambda: defaultdict(list))}
    peixe_nomes = {pfnomes.get(o) for o in meta["fish"]} - {None}
    cardumes = defaultdict(list)
    for o in objs.values():
        n = o.get("name")
        for linha in (MINING, HERB):
            if n in skill_nome[linha]:
                for z, pts in (o.get("spawns") or {}).items():
                    if zona(z):
                        nos[linha][n][zona(z)] += pts
        if n in peixe_nomes:
            for z, pts in (o.get("spawns") or {}).items():
                if zona(z):
                    cardumes[zona(z)] += pts

    # -- esfolar: as feras comuns, com nível
    feras = []
    # a nova do Forever com o nome de uma fera do jogo clássico (o Sand Crawler, a Thunderhead Hippogryph): o
    # cmangos diz se esfola
    esfola_nome = defaultdict(bool)
    for c in ct.values():
        if c["CreatureType"] == "1":
            esfola_nome[c["Name"]] |= bool(int(c["SkinningLootId"] or 0))
    for k, v in npcs.items():
        n = v.get("name") or ""
        lo, hi = int(v.get("minLevel") or 0), int(v.get("maxLevel") or 0)
        if not (lo and hi) or int(v.get("rank") or 0) or int(v.get("npcFlags") or 0):
            continue
        c = ct.get(int(k))
        if c is not None:              # do jogo clássico: o cmangos diz se é fera e se esfola
            if c["CreatureType"] != "1" or not int(c["SkinningLootId"] or 0):
                continue
            # a que ninguém ataca: amiga de todos (o Gizelton Caravan Kodo, facção 35) ou imune ao jogador (o Khaz
            # Modan Ram, a Pygmy Cockatrice: UNIT_FLAG_IMMUNE_TO_PLAYER)
            if c["Faction"] == "35" or int(c["UnitFlags"] or 0) & 0x100:
                continue
        elif n in esfola_nome:
            if not esfola_nome[n]:
                continue
        elif not any(n == f or n.endswith(" " + f) for f in FERAS):
            continue
        z = {zona(zz): pts for zz, pts in (v.get("spawns") or {}).items() if zona(zz)}
        if sum(len(p) for p in z.values()) >= 4:
            # a amiga de uma facção (o banco do Forever: os grifos Wildhammer, amigos da Aliança) só a outra esfola
            feras.append((n, lo, hi, z, v.get("faction") if v.get("faction") in ("A", "H") else None))

    # -- criação
    nome_feitico = {int(r["ID"]): r["Name_lang"] for r in csv_db2("SpellName")}
    reag = {}
    for r in csv_db2("SpellReagents"):
        lista = []
        for i in range(8):
            it, c = int(r["Reagent_%d" % i] or 0), int(r["ReagentCount_%d" % i] or 0)
            if it > 0 and c > 0:
                lista += [it, c]
        reag[int(r["SpellID"])] = lista
    cria = {}
    for r in csv_db2("SpellEffect"):
        if r["Effect"] == "24" and int(r["EffectItemType"] or 0) > 0:
            cria[int(r["SpellID"])] = (int(r["EffectItemType"]), max(1, int(float(r["EffectBasePointsF"] or 1))))
    # quem ensina o quê no cmangos: o feitiço de ensinar (efeito 36) aponta a receita; o skill pedido; o teto que cada
    # treinador dá (o maior feitiço de rank que ele ensina)
    st = {int(r["Id"]): r for r in cm["spell_template"]}

    def ensina(sp):
        r = st.get(sp)
        for k in (1, 2, 3):
            if r and r["Effect%d" % k] == "36":
                return int(r["EffectTriggerSpell%d" % k])
        return sp
    modelos = defaultdict(list)
    for r in cm["npc_trainer_template"]:
        modelos[int(r["entry"])].append(r)
    ensinos = [(int(r["entry"]), r) for r in cm["npc_trainer"]]
    for e, c in ct.items():
        ensinos += [(e, r) for r in modelos.get(int(c["TrainerTemplateId"] or 0), [])]
    ensinos = [(e, r) for e, r in ensinos if not ESPECIALIZACAO.search((ct.get(e) or {}).get("SubName") or "")]
    aprende, quem_ensina = {}, defaultdict(set)    # receita -> skill para aprender no treinador; -> os treinadores
    for e, r in ensinos:
        sp = ensina(int(r["spell"]))
        aprende[sp] = min(int(r["reqskillvalue"] or 0), aprende.get(sp, 999))
        quem_ensina[sp].add(e)
    # a receita com recarga (Mooncloth, transmutações): não sobe skill em série — fora
    recarga = {int(r["Id"]) for r in cm["spell_template"]
               if int(r["RecoveryTime"] or 0) > 0 or int(r["CategoryRecoveryTime"] or 0) > 0}
    sla = csv_db2("SkillLineAbility")
    nome_linha = {k: {v} for k, v in LINHAS.items()}
    nome_linha[HERB].add("Herb Gathering")         # o nome antigo do feitiço da Herborismo
    rank_de, de_rank = {}, {}          # feitiço de rank -> (linha, teto) no treinador; -> linha (todos)
    for r in sla:
        linha, sp = int(r["SkillLine"]), int(r["Spell"])
        if linha in LINHAS and nome_feitico.get(sp) in nome_linha[linha]:
            de_rank[sp] = linha
            if sp in aprende:
                rank_de[sp] = (linha, RANK_TETO[aprende[sp]])
    teto = defaultdict(dict)           # linha -> {npc: teto}
    ranks = defaultdict(lambda: defaultdict(set))   # linha -> {npc: os tetos dos ranks que ele ensina}
    for e, r in ensinos:
        sp = ensina(int(r["spell"]))
        if sp in rank_de:
            linha, t = rank_de[sp]
            teto[linha][e] = max(teto[linha].get(e, 0), t)
            ranks[linha][e].add(t)     # o de Artesão do Drakk Stonehand não ensina o de Especialista
    isp = csv_db2("ItemSparse")
    rank_item = {int(r["ID"]): int(r["RequiredSkillRank"] or 0) for r in isp}
    venda = {int(r["ID"]): int(r["SellPrice"] or 0) for r in isp}      # o preço de venda: a régua do custo
    # as ferramentas: a categoria que o feitiço pede (SpellTotems) e a de cada item; a de máscara maior do mesmo
    # tipo também serve (o bastão de prata faz o que o de cobre faz; a faca gnômica, tudo)
    cat = {int(r["ID"]): (int(r["TotemCategoryType"]), int(r["TotemCategoryMask"])) for r in csv_db2("TotemCategory")}
    pede = defaultdict(set)
    for r in csv_db2("SpellTotems"):
        for k in ("RequiredTotemCategoryID_0", "RequiredTotemCategoryID_1"):
            if int(r[k] or 0) in cat:
                pede[int(r["SpellID"])].add(int(r[k]))
    cat_item = {int(r["ID"]): int(r["TotemCategoryID"] or 0) for r in isp if int(r["TotemCategoryID"] or 0) in cat}
    nome_item = {int(r["ID"]): r["Display_lang"] for r in isp}
    vestir = {int(r["ID"]): int(r["InventoryType"] or 0) for r in isp}    # 0: não se equipa
    pilha = {int(r["ID"]): int(r["Stackable"] or 1) for r in isp}      # quantos cabem num espaço da bolsa
    de_reputacao = {int(r["ID"]) for r in isp if int(r["MinFactionID"] or 0) > 0}   # a receita pede reputação
    # a receita pede uma especialização (RequiredAbility: o Pattern: Storm Gauntlets, só do Elemental Leatherworking)
    de_especializacao = {int(r["ID"]) for r in isp if int(r["RequiredAbility"] or 0) > 0}
    vendido, ilimitado = set(), set()  # o cmangos: estoque limitado (Lhara, da Feira) não é "vendedor"
    limitado = set()                   # (item, vendedor) de estoque limitado (o Vendor-Tron 1000)
    modelo_vendedor = defaultdict(set)
    for e, c in ct.items():
        if int(c["VendorTemplateId"] or 0):
            modelo_vendedor[int(c["VendorTemplateId"])].add(e)
    for tabela in ("npc_vendor", "npc_vendor_template"):
        for r in cm[tabela]:
            vendido.add(int(r["item"]))
            if not int(r["maxcount"] or 0):
                ilimitado.add(int(r["item"]))
            else:
                quem = {int(r["entry"])} if tabela == "npc_vendor" else modelo_vendedor[int(r["entry"])]
                limitado |= {(int(r["item"]), e) for e in quem}
    # quem só aparece num evento (todas as aparições no game_event_creature: o Véu de Inverno, a Feira) não vende o ano
    # todo
    no_evento = {int(r["guid"]) for r in cm["game_event_creature"] if int(r["event"]) > 0}
    aparicoes = defaultdict(list)
    for r in cm["creature"]:
        aparicoes[int(r["id"])].append(int(r["guid"]))
    de_evento = {e for e, gs in aparicoes.items() if all(g in no_evento for g in gs)}

    # os NPCs de pesca (pescador, fornecedor, treinador): à beira d'água — só onde a zona não tem cardume no banco, e
    # sem o de evento (o Fishing Promoter da Extravaganza, na praça de Ironforge e Orgrimmar); o de uma facção (a vila
    # dela: Shadowprey, Thelsamar) só para ela ("A"/"H"; o neutro, "")
    cardumes_pool = {z: list(v) for z, v in cardumes.items()}
    pesca_npc = defaultdict(lambda: defaultdict(list))
    for k, v in npcs.items():
        if re.search(r"\bFish", v.get("subName") or "") and int(k) not in de_evento:
            lado = v.get("faction") if v.get("faction") in ("A", "H") else ""
            for z, pts in (v.get("spawns") or {}).items():
                if zona(z):
                    pesca_npc[zona(z)][lado] += [p for p in pts if p[0] >= 0][:1]
    for z, por_lado in pesca_npc.items():
        if not pontos(cardumes_pool.get(z, [])):
            cardumes[z] += por_lado[""]

    def comuns(it):
        # os vendedores comuns do item: sem o do Mercado Negro, o de evento e o de estoque limitado dele
        return sorted(v for v in set(((itens.get(it) or {}).get(14) or {}).values())
                      if not MERCADO_NEGRO.search((npcs.get(str(v)) or {}).get("subName") or "")
                      and int(v) not in de_evento and (it, int(v)) not in limitado)

    def a_venda(it):
        return bool(comuns(it)) and (it in ilimitado or it not in vendido)
    por_nome_receita = defaultdict(list)
    for iid, it in itens.items():
        m = RECEITA.match(it.get(1) or "")
        if m and (it.get(14) or it.get(2) or it.get(3) or it.get(6)):
            por_nome_receita[m.group(1).lower()].append(iid)
    linha_item = {int(r["ID"]): int(r["RequiredSkill"] or 0) for r in isp}

    def item_da_receita(nomes, linha, hi):
        # o nome repete entre linhas e versões (o "Major Healing Potion" da Alquimia e o manual dos Primeiros
        # Socorros; o "Lesser Arcane Elixir" do Season of Discovery): o que existe no cliente, da linha (os manuais
        # do Forever: 2942) e aprende antes do cinza; no empate, o primeiro
        cands = []
        for nm in nomes:
            for iid in por_nome_receita.get(nm.lower(), ()):
                if iid not in cands:
                    cands.append(iid)
        if not cands:
            return None
        return max(enumerate(cands), key=lambda t: (
            t[1] in rank_item, linha_item.get(t[1]) in LINHA_DO_ITEM.get(linha, {linha}),
            (rank_item.get(t[1]) or 0) < hi, -t[0]))[1]
    receitas = defaultdict(list)
    fundir = {}                        # barra -> minério (a fundição da Mineração)
    fundir_cadeia = {}                 # barra -> (feitiço, "a" com a Mineração | "t" treinador | "q" quest)
    for r in sla:
        linha, sp = int(r["SkillLine"]), int(r["Spell"])
        if linha == MINING and sp in cria and reag.get(sp):
            # o skill de fundir: a que vem com a Mineração (só a do cobre), 1; a do treinador, o skill de aprender, e o
            # feitiço vai junto (a rota a ensina: `ns.profSmelt`); a de quest (Dark Iron…), o amarelo do cliente, e o
            # feitiço (o jogador tem de sabê-lo: nenhum treinador o ensina)
            barra = cria[sp][0]
            if barra in fundir:
                pass
            elif r["AcquireMethod"] == "1":
                fundir[barra] = (reag[sp][0], 1, 0)
                fundir_cadeia[barra] = (sp, "a")
            elif sp in aprende:
                fundir[barra] = (reag[sp][0], max(1, aprende[sp]), sp)
                fundir_cadeia[barra] = (sp, "t")
            else:
                fundir[barra] = (reag[sp][0], max(1, int(r["TrivialSkillLineRankLow"] or 1)), sp)
                fundir_cadeia[barra] = (sp, "q")
        if linha not in CRIACAO or sp in SOD or sp not in reag or sp in recarga:
            continue
        lo, hi = int(r["TrivialSkillLineRankLow"] or 0), int(r["TrivialSkillLineRankHigh"] or 0)
        item, n = cria.get(sp, (0, 1))
        if item and item not in itens:
            continue                   # o item feito não existe no Forever
        nome = nome_feitico.get(sp) or (itens.get(item) or {}).get(1) or ("spell:%d" % sp)
        # de onde se aprende: junto com a profissão, no treinador, ou o item de receita (com o skill dele)
        auto = r["AcquireMethod"] == "1"
        if auto:
            mn, fonte = 1, 0
        elif sp in aprende:
            mn, fonte = aprende[sp], 0
        else:
            fonte = item_da_receita([nome, (itens.get(item) or {}).get(1) or ""], linha, hi)
            if not fonte:
                continue               # nem treinador nem item: especialização, quest, evento... fora
            mn = rank_item.get(fonte) or lo  # sem o skill no item: o amarelo (não promete antes)
        mn = max(1, mn)
        if hi <= mn:
            continue
        for e in (quem_ensina.get(sp, ()) if not auto and not fonte else ()):
            teto[linha].setdefault(e, 0)          # quem só ensina receitas (teto 0: não serve para treinar rank)
        receitas[linha].append({"id": sp, "n": nome, "item": item, "c": n, "min": mn, "y": max(lo, mn), "g": hi,
                                "src": fonte, "sv": 1 if fonte and a_venda(fonte) and fonte not in de_reputacao
                                and fonte not in de_especializacao else 0,
                                "a": auto, "t": quem_ensina.get(sp, set()) if not auto and not fonte else set(),
                                "r": reag[sp], "tl": sorted(pede.get(sp, ()))})

    # -- de onde vem cada reagente
    usados = {it for rs in receitas.values() for rc in rs for it in rc["r"][0::2]}
    # o que entra na fundição das barras usadas (o bronze pede a barra de estanho; o aço, carvão), até o minério
    falta = [it for it in usados if it in fundir_cadeia]
    while falta:
        b = falta.pop()
        for it in reag[fundir_cadeia[b][0]][0::2]:
            if it not in usados:
                usados.add(it)
                if it in fundir_cadeia:
                    falta.append(it)
    item_nome = {}                     # item -> (tipo, o nó de menor skill que o dá, esse skill)
    for linha in (MINING, HERB):
        for no in sorted(nos[linha], key=lambda n: (skill_nome[linha][n], n)):
            sk = max(1, skill_nome[linha][no])
            if linha == HERB:
                item_nome.setdefault(no, ("h", no, sk))
            for nm in MINERIO.get(no, []):
                item_nome.setdefault(nm, ("m", no, sk))
    reagentes = {}

    def lados_venda(it):
        # as facções que têm um vendedor do item (o neutro serve às duas; o Thunder Ale só a Aliança vende)
        fs = set()
        for npc in comuns(it):
            fs |= set((npcs.get(str(npc)) or {}).get("faction") or "") & {"A", "H"}
        return fs
    # a pesca: a chance de cada peixe por lançamento (fishing_loot_template, com as referências; no grupo, a chance
    # sem número divide o que sobra; sem a de condição — o peixe da estação — e a de quest). Como no cmangos: a
    # subzona com loot próprio troca o da zona (Rut'theran Village, em Teldrassil: só o do mar), e o nível de pesca
    # (skill_fishing_base_level; sem escapar = nível + 95) é o da subzona, ou o da zona; o cardume (gameobject do tipo
    # 25) tem o loot dele (o Oily Blackmouth School: o Oily Blackmouth)
    loot = defaultdict(list)
    for r in cm["fishing_loot_template"]:
        loot[("f", int(r["entry"]))].append(r)
    for r in cm["reference_loot_template"]:
        loot[("r", int(r["entry"]))].append(r)
    # o peixe que tem linha com condição em algum lugar é da estação (Summer Bass, Winter Squid): fora, mesmo
    # onde uma referência o lista sem ela
    sazonal = {int(r["item"]) for rs in loot.values() for r in rs
               if int(r["condition_id"] or 0) and int(r["mincountOrRef"]) >= 0}
    for r in cm["gameobject_loot_template"]:
        loot[("g", int(r["entry"]))].append(r)

    def chances(chave, mult, out, fundo=0):
        grupos = defaultdict(list)
        for r in loot.get(chave, ()) if fundo < 6 else ():
            if not int(r["condition_id"] or 0) and float(r["ChanceOrQuestChance"]) >= 0:
                grupos[int(r["groupid"])].append(r)
        for g, rs in grupos.items():
            com = sum(float(r["ChanceOrQuestChance"]) for r in rs)
            sem = sum(1 for r in rs if float(r["ChanceOrQuestChance"]) == 0)
            for r in rs:
                c = float(r["ChanceOrQuestChance"])
                pr = c / 100 if c > 0 or g == 0 else max(0.0, 100 - com) / 100 / sem
                if int(r["mincountOrRef"]) < 0:
                    chances(("r", -int(r["mincountOrRef"])), mult * pr, out, fundo + 1)
                else:
                    out[int(r["item"])] += mult * pr

    def peixes(chave):                 # item -> chance, dos que saem em >= 15% (sem o da estação)
        out = defaultdict(float)
        chances(chave, 1.0, out)
        return {it: pr for it, pr in out.items() if pr >= PEIXE_MIN and it not in sazonal}
    area = {int(a["ID"]): a for a in csv_db2("AreaTable")}
    nivel_pesca = {int(r["entry"]): int(r["skill"]) for r in cm["skill_fishing_base_level"]}
    pesca_zona = {}                    # zona -> (área, nível): sem pai, nos dois continentes (sem as instâncias)
    for aid, a in area.items():
        if (aid in nivel_pesca and ("f", aid) in loot and not int(a["ParentAreaID"] or 0)
                and a["ContinentID"] in ("0", "1")):
            pesca_zona[a["AreaName_lang"]] = (aid, nivel_pesca[aid])
    subs = defaultdict(list)           # zona -> [(área, nome)] das subzonas com loot próprio
    zona_de_area = {aid: z for z, (aid, _) in pesca_zona.items()}
    for aid, a in area.items():
        z = zona_de_area.get(int(a["ParentAreaID"] or 0))
        if z and ("f", aid) in loot:
            subs[z].append((aid, a["AreaName_lang"]))
    peixe = defaultdict(list)          # item -> [{z, p, r, sub | fora | pool + pts, f}]
    for z, (aid, nv) in sorted(pesca_zona.items()):
        da_sub = {nome: peixes(("f", sid)) for sid, nome in subs[z]}
        for it, pr in peixes(("f", aid)).items():
            peixe[it].append({"z": z, "p": pr, "r": nv, "fora": sorted({n for n, ps in da_sub.items() if it not in ps})})
        for sid, nome in sorted(subs[z], key=lambda t: t[1]):
            for it, pr in da_sub[nome].items():
                peixe[it].append({"z": z, "sub": nome, "p": pr, "r": nivel_pesca.get(sid, nv), "f": CIDADE.get(nome)})
    # o cardume: o peixe do loot dele, nos pontos dele em cada zona (o banco do Forever)
    peixe_cardume = defaultdict(dict)  # nome -> {item: chance}
    for g in cm["gameobject_template"]:
        if g["type"] == "25" and int(g["data1"] or 0):
            for it, pr in peixes(("g", int(g["data1"]))).items():
                peixe_cardume[g["name"]][it] = max(pr, peixe_cardume[g["name"]].get(it, 0))
    pontos_cardume = defaultdict(lambda: defaultdict(list))
    for o in objs.values():
        if o.get("name") in peixe_cardume:
            for zz, pts in (o.get("spawns") or {}).items():
                if zona(zz) in pesca_zona:
                    pontos_cardume[o["name"]][zona(zz)] += pts
    for nome in sorted(peixe_cardume):
        for z, pts in sorted(pontos_cardume[nome].items()):
            if pontos(pts):
                for it, pr in peixe_cardume[nome].items():
                    peixe[it].append({"z": z, "pool": nome, "p": pr, "r": pesca_zona[z][1], "pts": pontos(pts)})
    for it in sorted(usados):
        e = itens.get(it) or {}
        nome = e.get(1) or ""
        vend = a_venda(it)
        if vend:
            fs = lados_venda(it)
            vend = 1 if fs != {"A"} and fs != {"H"} else fs.pop()
        fonte = ""
        # "tipo:o quê:skill" — o skill da coleta (nó, fundição, couro) que a parceira precisa ter
        if nome in item_nome:
            fonte = "%s:%s:%d" % item_nome[nome]
        elif it in fundir:
            ore, sk, sp = fundir[it]
            fonte = "smelt:%d:%d" % (ore, sk) + (":%d" % sp if sp else "")
        elif nome in PANO:
            fonte = "cloth"
        elif nome in COURO_SKILL:
            fonte = "s:%s:%d" % (nome, COURO_SKILL[nome])
        elif it in peixe and not vend:  # o skill: o de pescar sem escapar no lugar mais fácil (o nível + 95; até 300)
            fonte = "f:fish:%d" % min(min(300, max(1, e["r"] + 95)) for e in peixe[it])
        reagentes[it] = (nome, vend or 0, fonte, venda.get(it, 0), max(1, pilha.get(it, 20)))

    def onde(npc, precisa=True):
        v = npcs.get(str(npc)) or {}
        if npc in DENTRO:
            z, x, y, inst = DENTRO[npc]
            return {"n": v.get("name"), "id": npc, "zone": z, "x": x, "y": y, "inst": inst}
        for zz, pts in (v.get("spawns") or {}).items():
            if zona(zz) and pts and pts[0][0] >= 0:
                return {"n": v.get("name"), "id": npc, "zone": zona(zz), "x": pts[0][0], "y": pts[0][1]}
        if precisa:
            sys.exit("sem posição: NPC %s" % npc)
        return None

    def campos(e):
        c = "n = %s, id = %d, zone = %s, x = %.2f, y = %.2f" % (lua_str(e["n"]), e["id"], lua_str(e["zone"]), e["x"],
                                                               e["y"])
        if e.get("inst"):
            c += ", inst = %s" % lua_str(e["inst"])
        return c

    def tem_lugar(npc):
        return onde(npc, False) is not None and ((npcs.get(str(npc)) or {}).get("faction") or "") in ("A", "H", "AH")

    lines = ["-- AUTO-GERADO (tools/gen_profs.py, #149). As rotas de profissão: onde nascem os nós, as feras e os",
             "-- cardumes, e as receitas. Pontos: \"xxyy...\" (2 letras base 36, coordenada x10).",
             "local ADDON, ns = ...", "if not ns then return end", "ns.profNodes = {"]
    for linha in (MINING, HERB):
        lines.append("\t[%d] = {" % linha)
        for no in sorted(nos[linha], key=lambda n: (skill_nome[linha][n], n)):
            zs = ", ".join("[%s] = %s" % (lua_str(z), lua_str(pontos(p))) for z, p in sorted(nos[linha][no].items())
                           if pontos(p))
            lines.append("\t\t{ n = %s, s = %d, z = { %s } }," % (lua_str(no), skill_nome[linha][no], zs))
        lines.append("\t},")
    lines.append("}")
    lines.append("ns.profSkin = {")
    for n, lo, hi, z, amiga in sorted(feras, key=lambda f: (f[1], f[0], f[4] or "")):
        zs = ", ".join("[%s] = %s" % (lua_str(zz), lua_str(pontos(p))) for zz, p in sorted(z.items()) if pontos(p))
        lines.append("\t{ n = %s, lo = %d, hi = %d, z = { %s }%s }," % (lua_str(n), lo, hi, zs,
                                                                     ", a = %s" % lua_str(amiga) if amiga else ""))
    lines.append("}")
    lines.append("ns.profFish = {")
    for z, (_, req) in sorted(pesca_zona.items(), key=lambda t: (t[1][1], t[0])):
        p = pontos(cardumes.get(z, []))
        # sem cardume, os NPCs da facção: pA, pH (os pontos da zona para cada uma: p .. pA / p .. pH)
        lados = "".join(", p%s = %s" % (f, lua_str(pontos(pesca_npc[z][f])))
                        for f in ("A", "H") if not pontos(cardumes_pool.get(z, [])) and pontos(pesca_npc[z][f]))
        lines.append("\t[%s] = { r = %d, p = %s%s }," % (lua_str(z), req, lua_str(p), lados))
    lines.append("}")
    # onde pescar cada peixe dos reagentes: a zona e a chance por lançamento (%), da maior
    lines.append("-- ns.profFishFor[item] = { { z = zona, p = chance % por lançamento, r = nível de pesca, e: sub = a subzona"
                 " (f: a facção dela) | fora = { as subzonas sem ele } | pool = o cardume, pts }, ... } (os peixes dos"
                 " reagentes)")
    lines.append("ns.profFishFor = {")

    def entrada(e):
        x = "z = %s, p = %d, r = %d" % (lua_str(e["z"]), round(e["p"] * 100), e["r"])
        if e.get("sub"):
            x += ", sub = %s" % lua_str(e["sub"]) + (", f = %s" % lua_str(e["f"]) if e.get("f") else "")
        elif e.get("pool"):
            x += ", pool = %s, pts = %s" % (lua_str(e["pool"]), lua_str(e["pts"]))
        elif e.get("fora"):
            x += ", fora = { %s }" % ", ".join(lua_str(n) for n in e["fora"])
        return "{ %s }" % x
    for it in sorted(i for i in reagentes if reagentes[i][2].startswith("f:")):
        es = sorted(peixe[it], key=lambda e: (-round(e["p"] * 100), e["z"], e.get("sub") or "", e.get("pool") or ""))
        lines.append("\t[%d] = { %s }," % (it, ", ".join(entrada(e) for e in es)))
    lines.append("}")
    lines.append("ns.profRecipes = {")
    for linha in sorted(receitas):
        lines.append("\t[%d] = {" % linha)
        for rc in sorted(receitas[linha], key=lambda r: (r["min"], r["y"], r["id"])):
            t = sorted(e for e in rc["t"] if tem_lugar(e))
            ps = pilha.get(rc["item"], 20) if rc["item"] else 20     # o item feito ocupa a bolsa também
            lines.append("\t\t{ id = %d, n = %s, item = %d, c = %d, min = %d, y = %d, g = %d, src = %d,%s%s%s%s%s r = { %s } },"
                         % (rc["id"], lua_str(rc["n"]), rc["item"], rc["c"], rc["min"], rc["y"], rc["g"], rc["src"],
                            " sv = 1," if rc["sv"] else "", " a = 1," if rc["a"] else "",
                            (" ps = %d," % ps) if ps != 20 else "",
                            (" tl = { %s }," % ", ".join(map(str, rc["tl"]))) if rc["tl"] else "",
                            (" t = { %s }," % ", ".join(map(str, t))) if t else "",
                            ", ".join(str(x) for x in rc["r"])))
        lines.append("\t},")
    lines.append("}")
    # -- os treinos especiais
    qs = entidades_fonte(pasta)["Quest"]

    # os treinadores (cmangos) que o Forever tem, com a facção e até que rank ensinam
    lines.append("-- ns.profTeachers[linha] = { { n, id, zone, x, y, f = \"A\"|\"H\"|\"AH\", cap, rk = { tetos dos ranks"
                 " que ensina } } } (cap 0: só receitas)")
    lines.append("ns.profTeachers = {")
    n_prof = 0
    for linha in sorted(LINHAS):
        lines.append("\t[%d] = {" % linha)
        for npc, cap in sorted(teto[linha].items()):
            fac = (npcs.get(str(npc)) or {}).get("faction") or ""
            e = onde(npc, False)
            if e and fac in ("A", "H", "AH"):
                rk = sorted(ranks[linha].get(npc, ()))
                lines.append("\t\t{ %s, f = %s, cap = %d%s }," % (campos(e), lua_str(fac), cap,
                                                                (", rk = { %s }" % ", ".join(map(str, rk))) if rk else ""))
                n_prof += 1
        lines.append("\t},")
    lines.append("}")
    # a fundição de cada barra usada: o feitiço, o que entra e quantas saem; a do treinador de Mineração, quem a
    # ensina (a rota de criação a ensina antes de fundir); a que vem com a Mineração (`a`); a de quest (`q`)
    lines.append("-- ns.profSmelt[barra] = { sp = feitiço, n = nome, r = { item, qtd, ... }, c = quantas saem,"
                 " t = { treinadores } | a = 1 | q = 1 }")
    lines.append("ns.profSmelt = {")
    for barra in sorted(b for b in fundir_cadeia if b in usados):
        sp, k = fundir_cadeia[barra]
        extra = ("t = { %s }" % ", ".join(map(str, sorted(e for e in quem_ensina[sp] if tem_lugar(e))))
                 if k == "t" else "a = 1" if k == "a" else "q = 1")
        lines.append("\t[%d] = { sp = %d, n = %s, r = { %s }, c = %d, %s }," % (
            barra, sp, lua_str(nome_feitico.get(sp) or "spell:%d" % sp), ", ".join(map(str, reag[sp])),
            cria[sp][1], extra))
    lines.append("}")
    rew = {int(r["entry"]): (int(r["RewSpell"] or 0), int(r["RewSpellCast"] or 0)) for r in cm["quest_template"]}
    # os itens de receita à venda: o nome e quem vende (com posição e facção)
    lines.append("-- ns.profRecipeItems[item] = { n = nome, v = { { n, id, zone, x, y, f } } }")
    lines.append("ns.profRecipeItems = {")
    for it in sorted({rc["src"] for rs in receitas.values() for rc in rs if rc["sv"]}):
        vs = []
        for npc in comuns(it):
            fac = (npcs.get(str(npc)) or {}).get("faction") or ""
            e = onde(npc, False)
            if e and fac in ("A", "H", "AH"):
                vs.append("{ %s, f = %s }" % (campos(e), lua_str(fac)))
        lines.append("\t[%d] = { n = %s, v = { %s } }," % (it, lua_str(itens[it][1]), ", ".join(vs)))
    lines.append("}")

    def lado(npc, fac):
        f = (npcs.get(str(npc)) or {}).get("faction") or ""
        return fac in f

    def vendem(it):
        vs = []
        if not a_venda(it):
            return vs
        for npc in comuns(it):
            fac = (npcs.get(str(npc)) or {}).get("faction") or ""
            e = onde(npc, False)
            if e and fac in ("A", "H", "AH"):
                vs.append("{ %s, f = %s }" % (campos(e), lua_str(fac)))
        return vs

    # as ferramentas que a rota pede: a das receitas e a da coleta (o rank da Mineração e do Esfolar pede a picareta
    # e a faca); e a vara de pescar (equipada: o cliente não a põe no SpellTotems)
    def serve(ci, cr):
        (t1, m1), (t2, m2) = cat[ci], cat[cr]
        return t1 == t2 and (m1 & m2) == m2
    da_linha = {}
    for sp, (linha, _t) in rank_de.items():
        for c in pede.get(sp, ()):
            da_linha[linha] = c
    precisa_cat = {c for rs in receitas.values() for rc in rs for c in rc["tl"]} | set(da_linha.values())
    feito_por = {rc["item"]: rc["id"] for rs in receitas.values() for rc in rs if rc["item"]}
    lines.append("-- ns.profTools[categoria|\"pole\"] = { item, n, sat = { itens que servem }, sp = receita que a faz,"
                 " v = { vendedores } }")
    lines.append("ns.profTools = {")
    ferramentas = {}
    for c in sorted(precisa_cat):
        sat = sorted(i for i, ci in cat_item.items() if i in itens and serve(ci, c))
        exata = [i for i in sat if cat_item[i] == c] or sat
        if not exata:
            sys.exit("ferramenta da categoria %d sem item no Forever" % c)
        ferramentas[c] = (exata[0], sat)
    # a vara: a arma da classe 2, subclasse 20 (Fishing Pole), que se equipa para pescar — fora a Goblin Fishing Pole
    # (4598, item de quest que não se equipa), a Dwarven Fishing Pole (3567, uma arma de fogo) e a Primitive Fishing
    # Pole (276203, uma arma de haste) pelo nome
    polos = sorted(i for i, e in itens.items() if e.get(12) == 2 and e.get(13) == 20 and vestir.get(i))
    ferramentas["pole"] = (6256, polos)
    for c, (it, sat) in sorted(ferramentas.items(), key=lambda x: str(x[0])):
        sp = feito_por.get(it)
        lines.append("\t[%s] = { item = %d, n = %s, sat = { %s },%s v = { %s } }," % (
            lua_str(c) if c == "pole" else str(c), it, lua_str(nome_item.get(it) or itens[it][1]),
            ", ".join(map(str, sat)), (" sp = %d," % sp) if sp else "", ", ".join(vendem(it))))
    lines.append("}")
    da_linha[FISH] = "pole"
    lines.append("ns.profLineTools = { %s }" % ", ".join(
        "[%d] = %s" % (l, lua_str(c) if c == "pole" else str(c)) for l, c in sorted(da_linha.items())))

    lines.append("-- ns.profSpecial[linha][rank] = { k = \"book\"|\"quest\", b = livro, lvl = nível pedido (o do livro, o"
                 " da quest), A = {...}, H = {...} } (a facção com treinador do rank, sem)")
    nivel_item = {int(r["ID"]): int(r["RequiredLevel"] or 0) for r in isp}
    nivel_quest = {int(r["entry"]): int(r["MinLevel"] or 0) for r in cm["quest_template"]}
    lines.append("ns.profSpecial = {")
    teto_rank = {"EXPERT": 225, "ARTISAN": 300}

    def treinador_ensina(linha, rank, fac):
        # um treinador da facção (com posição) ensina o rank: o especial não vale para ela (o Katoom the Angler, da
        # Horda, ensina o Artesão de Pesca; para a Aliança, a quest do Nat Pagle)
        return any(teto_rank[rank] in ranks[linha].get(npc, ()) and onde(npc, False)
                   and fac in ((npcs.get(str(npc)) or {}).get("faction") or "") for npc in teto[linha])
    for linha in sorted(ESPECIAIS):
        lines.append("\t[%d] = {" % linha)
        for rank, (k, v) in sorted(ESPECIAIS[linha].items()):
            por = {}
            extra = ""
            if k == "book":
                it = itens[v]
                extra = ", b = %s, item = %d, lvl = %d" % (lua_str(it[1]), v, nivel_item.get(v, 0))
                vend = sorted((it.get(14) or {}).values())
                for fac in ("A", "H"):
                    ok = [n for n in vend if lado(n, fac)]
                    if not ok:
                        sys.exit("livro %d sem vendedor da facção %s" % (v, fac))
                    por[fac] = onde(ok[0])
            else:
                extra = ", lvl = %d" % max(nivel_quest.get(q, 0) for q in v.values())
                for fac, q in v.items():
                    dado = {ensina(sp) for sp in rew.get(q, ())}
                    if not any(de_rank.get(sp) == linha for sp in dado):
                        sys.exit("a quest %d não dá um rank da linha %d no cmangos" % (q, linha))
                    qq = qs.get(q) or qs.get(str(q))
                    npc = list(qq[2][1].values())[0]
                    por[fac] = dict(onde(npc), q=q, qn=qq[1])
            partes = []
            for fac in ("A", "H"):
                if treinador_ensina(linha, rank, fac):
                    continue
                e = por[fac]
                c = campos(e)
                if e.get("q"):
                    c += ", q = %d, qn = %s" % (e["q"], lua_str(e["qn"]))
                partes.append("%s = { %s }" % (fac, c))
            lines.append("\t\t%s = { k = %s%s, %s }," % (rank, lua_str(k), extra, ", ".join(partes)))
        lines.append("\t},")
    lines.append("}")
    lines.append("-- ns.profReagents[item] = { nome, vendedor (1: das duas facções; \"A\"/\"H\": de uma; 0), fonte (\"m:nó:skill\" minério, \"h:nó:skill\" erva,"
                 " \"s:couro:skill\", \"smelt:minério:skill[:feitiço]\" barra, \"cloth\", \"\"), venda (cobre), pilha }")
    lines.append("ns.profReagents = {")
    for it, (n, v, f, pv, pl) in sorted(reagentes.items()):
        lines.append("\t[%d] = { %s, %s, %s, %d, %d }," % (it, lua_str(n), lua_str(v) if isinstance(v, str) else v,
                                                           lua_str(f), pv, pl))
    lines.append("}")
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")
    print("ok: nós %d minério / %d erva, %d feras, %d zonas de pesca (%d com ponto), receitas %s, %d reagentes, "
          "%d treinadores" % (len(nos[MINING]), len(nos[HERB]), len(feras), len(pesca_zona),
                              sum(1 for z in pesca_zona if pontos(cardumes.get(z, [])) or any(pesca_npc[z].values())),
                              {CRIACAO[k]: len(v) for k, v in receitas.items()}, len(reagentes), n_prof))


if __name__ == "__main__":
    main(sys.argv[1:])
