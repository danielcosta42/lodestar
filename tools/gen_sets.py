"""Gera SetData.lua (#147, specs/sets): os sets de item do cliente do Forever e, por peça, de onde ela vem.

Fontes:
- ItemSet.db2 e ItemSparse.db2 do cliente 1.60.1.71139 (wago.tools, em tools/build/): as peças de cada set, a classe
  (AllowableClass) e a qualidade de cada peça;
- o banco do Forever (QuestieDB fonte, carregado pelo próprio QuestieDB: `questiedb.entidades_fonte`): de que NPC ou
  objeto o item cai, que quest o dá, que NPC o vende; NPCs, quests e zonas do tools/build/forever;
- DungeonData.lua (o chefe e a chance) e o banco de drops do pfQuest (MIT, github.com/shagu/pfQuest: quem deixa cair
  cada item e a chance — o QuestieDB não tem a origem de várias peças de raide, como o Stormrage Belt);
- support/Forever/Zones/dungeons.lua do QuestieDB: a área de cada instância (e as alternativas).

Entra o set com todas as peças no banco do Forever (o cliente traz também os sets do Season of Discovery e outros
que o servidor não tem). Por peça, a origem, nesta ordem: chefe de masmorra/raide do DungeonData (com a chance) >
drop do pfQuest numa instância > quest > vendedor > NPC do QuestieDB (dentro de instância: a instância; fora: o NPC ou o
mundo) > profissão (o set pede perícia ou o item não tem origem).

Fica de fora o Season of Discovery (peças de 200000 a 239999: o cliente as traz, o servidor do Forever não). A classe
dos sets de classe (tiers 0 a 3, Zul'Gurub, Ahn'Qiraj) vem de `CLASSE`: o ItemSparse deste cliente não tem essas peças
ou as dá para todas; nos outros, o AllowableClass do ItemSparse.

    python3 tools/gen_sets.py <pasta do QuestieDB> <pasta do pfQuest>      # escreve ../SetData.lua
"""
import csv
import json
import os
import re
import sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from questiedb import entidades_fonte  # noqa: E402

BUILD = os.path.join(HERE, "build")
FOREVER = os.path.join(BUILD, "forever")
CLIENTE = "1.60.1.71139"
OUT = os.path.join(HERE, "..", "SetData.lua")
DUNGEON_DATA = os.path.join(HERE, "..", "DungeonData.lua")
MUNDO_NPCS = 6          # mais NPCs que isto, fora de instância: drop do mundo, não de um NPC
SOD = range(200000, 240000)
TODAS = 1 + 2 + 4 + 8 + 16 + 64 + 128 + 256 + 1024     # as nove classes: o AllowableClass com todas é sem classe
# a raide do tier: a peça que o pfQuest dá a dois chefes sem chance (as de T1/T2 vêm assim, às vezes um de cada
# raide) fica com o desta; o elmo do T2 (Onyxia) e as calças (Ragnaros) vêm com chance e não passam por aqui
TIER_RAIDE = dict([(i, "Molten Core") for i in range(201, 210)] + [(i, "Blackwing Lair") for i in range(210, 219)]
                  + [(i, "Naxxramas") for i in [521] + list(range(523, 531))])     # 522 é PvP
# os sets de PvP (o vendedor de honra, que o banco não tem), pelo título no nome, e a facção
PVP = {"Champion's": "H", "Warlord's": "H", "Legionnaire's": "H", "Blood Guard's": "H", "General's": "H",
       "Lieutenant Commander's": "A", "Field Marshal's": "A", "Knight-Lieutenant's": "A", "Marshal's": "A",
       "Knight-Captain's": "A"}

# os sets de classe (bit da classe: Warrior 1, Paladin 2, Hunter 4, Rogue 8, Priest 16, Shaman 64, Mage 128,
# Warlock 256, Druid 1024)
W, P, H, R, PR, S, M, WL, D = 1, 2, 4, 8, 16, 64, 128, 256, 1024
CLASSE = {
    # Dungeon Set 1 (tier 0)
    181: M, 182: PR, 183: WL, 184: R, 185: D, 186: H, 187: S, 188: P, 189: W,
    # Dungeon Set 2 (tier 0.5)
    511: W, 512: R, 513: D, 514: PR, 515: H, 516: P, 517: M, 518: WL, 519: S,
    # tier 1 (Molten Core), tier 2 (Blackwing Lair), tier 3 (Naxxramas)
    201: M, 202: PR, 203: WL, 204: R, 205: D, 206: H, 207: S, 208: P, 209: W,
    210: M, 211: PR, 212: WL, 213: R, 214: D, 215: H, 216: S, 217: P, 218: W,
    521: D, 523: W, 524: R, 525: PR, 526: M, 527: S, 528: P, 529: WL, 530: H,
    # Zul'Gurub
    474: W, 475: P, 476: S, 477: H, 478: R, 479: D, 480: PR, 481: WL, 482: M,
    # Ruins of Ahn'Qiraj e Temple of Ahn'Qiraj
    493: D, 494: D, 495: W, 496: W, 497: R, 498: R, 499: WL, 500: WL, 501: S, 502: S, 503: M, 504: M,
    505: P, 506: P, 507: PR, 508: PR, 509: H, 510: H,
}


def csv_db2(nome):
    path = os.path.join(BUILD, "%s-%s.csv" % (nome, CLIENTE))
    if not os.path.exists(path):
        sys.exit("falta %s (baixe de https://wago.tools/db2/%s/csv?build=%s)" % (path, nome, CLIENTE))
    with open(path, encoding="utf-8") as fh:
        return list(csv.DictReader(fh))


def ids(v):
    """Lista do Questie (dict 1-based ou lista) -> [int]."""
    if isinstance(v, dict):
        v = [v[k] for k in sorted(v, key=lambda x: int(x))]
    return [x for x in (v or []) if isinstance(x, int)]


def chefes():
    """DungeonData.lua: {item: (masmorra, raide, chefe, chance)} e {npc: (masmorra, chefe)}."""
    texto = open(DUNGEON_DATA, encoding="utf-8").read()
    loot, npc = {}, {}
    for bloco in re.finditer(r'\{ key = "((?:[^"\\]|\\.)*)", instance = \d+.*?raid = (true|false),(.*?)\n\t\} \},',
                             texto, re.S):
        chave, raide = bloco.group(1).replace('\\"', '"'), bloco.group(2) == "true"
        for b in re.finditer(r'\{ name = "((?:[^"\\]|\\.)*)", npc = (\d+), loot = \{(.*?)\} \}', bloco.group(3)):
            nome = b.group(1).replace('\\"', '"')
            npc[int(b.group(2))] = (chave, nome)
            for it, ch in re.findall(r"\{ (\d+), ([\d.]+) \}", b.group(3)):
                it, ch = int(it), float(ch)
                if it not in loot or ch > loot[it][3]:
                    loot[it] = (chave, raide, nome, ch)
    return loot, npc


def instancias(pasta):
    """support/Forever/Zones/dungeons.lua: {área: nome} (as alternativas também)."""
    out = {}
    texto = open(os.path.join(pasta, "support", "Forever", "Zones", "dungeons.lua"), encoding="utf-8").read()
    for m in re.finditer(r'^\s*\[(\d+)\]\s*=\s*\{"([^"]+)",\s*(nil|\{[\d,\s]*\})', texto, re.M):
        out[int(m.group(1))] = m.group(2)
        if m.group(3) != "nil":
            for a in re.findall(r"\d+", m.group(3)):
                out[int(a)] = m.group(2)
    return out


def drops_pfquest(pfquest):
    """O pfQuest: {item: [(unidade, chance)]} (a chance pode vir 0: sem número)."""
    sys.path.insert(0, HERE)
    import gen_dungeons
    out = {}
    for u, lista in gen_dungeons.drops(os.path.join(pfquest, "db")).items():
        for it, ch in lista:
            out.setdefault(it, []).append((u, ch))
    return out


def sod_ids(pasta):
    """Os itens do Season of Discovery (src/corrections/Sod/sodBaseItems.lua do QuestieDB): passam de 239999
    (Inquisition, Fireleaf...)."""
    path = os.path.join(pasta, "src", "corrections", "Sod", "sodBaseItems.lua")
    if not os.path.exists(path):
        print("aviso: sem %s — os sets do Season of Discovery acima de 239999 voltam" % path)
        return set()
    return {int(m) for m in re.findall(r"^\s*\[(\d+)\]\s*=", open(path, encoding="utf-8").read(), re.M)}


def lua_str(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def main(argv):
    if len(argv) < 2:
        sys.exit(__doc__)
    pasta, pfquest = argv[0], argv[1]
    sets = csv_db2("ItemSet")
    sparse = {int(r["ID"]): r for r in csv_db2("ItemSparse")}
    raw = entidades_fonte(pasta)["Item"]
    itens = {int(k): v for k, v in raw.items()}
    npcs = json.load(open(os.path.join(FOREVER, "npcs.json"), encoding="utf-8"))
    quests = json.load(open(os.path.join(FOREVER, "quests.json"), encoding="utf-8"))
    zonas = json.load(open(os.path.join(FOREVER, "zones.json"), encoding="utf-8"))
    loot_chefe, chefe_npc = chefes()
    area_inst = instancias(pasta)
    raides = set(re.findall(r'key = "((?:[^"\\]|\\.)*)", instance = \d+[^\n]*raid = true', open(DUNGEON_DATA, encoding="utf-8").read()))
    pf = drops_pfquest(pfquest)
    sod = sod_ids(pasta)

    def zona(z):
        return (zonas.get(str(z)) or {}).get("name")

    def instancia(z):
        nome = area_inst.get(int(z))
        if not nome:
            n = zona(z) or ""
            for suf in (" - Dungeon", " - Raid"):
                if n.endswith(suf):
                    nome = n[:-len(suf)]
        return (nome, nome in raides or (zona(z) or "").endswith(" - Raid")) if nome else None

    def inst_npc(n):
        for z in ((npcs.get(str(n)) or {}).get("spawns") or {}):
            i = instancia(z)
            if i:
                return i
        return None

    def lugar(npc):
        """O primeiro ponto do NPC num mapa de fora: (zona, x, y) ou None."""
        for z, pts in sorted(((npcs.get(str(npc)) or {}).get("spawns") or {}).items()):
            nome = zona(z)
            if nome and not instancia(z):
                for x, y in pts:
                    if x >= 0 and y >= 0:
                        return nome, round(x, 2), round(y, 2)
        return None

    def origem(iid, pericia):
        if iid in loot_chefe:
            m, raide, chefe, ch = loot_chefe[iid]
            return ["r" if raide else "d", m, chefe, round(ch, 1)]
        # o pfQuest: a unidade de maior chance que está numa instância. Sem chance (0) e mais de uma — as peças de
        # tier T1/T2 vêm assim, de dois chefes, às vezes de duas raides —, o set decide (`resolve`)
        cand = [(u, ch, inst_npc(u)) for u, ch in pf.get(iid, [])]
        cand = [c for c in cand if c[2]]
        if cand:
            topo = max(ch for _, ch, _ in cand)
            melhores = [c for c in cand if c[1] == topo]
            def nome_de(u):
                return chefe_npc.get(u, (None, None))[1] or (npcs.get(str(u)) or {}).get("name")
            if topo > 0 and len(melhores) == 1:
                u, ch, (m, raide) = melhores[0]
                return ["r" if raide else "d", m, nome_de(u), round(ch, 1) or None]
            return ["amb", sorted({(m, raide, nome_de(u) or "") for u, _, (m, raide) in melhores}), topo]
        it = itens.get(iid) or {}
        qs = [q for q in ids(it.get(6)) if str(q) in quests]
        if qs:
            return ["q"] + sorted(qs)
        vend = [n for n in ids(it.get(14)) if lugar(n)]
        if vend:
            return ["v", vend[0]]
        por = Counter()
        for n in ids(it.get(2)):
            for z in ((npcs.get(str(n)) or {}).get("spawns") or {}):
                i = instancia(z)
                if i:
                    por[i] += 1
        if por:
            (m, raide), _ = por.most_common(1)[0]
            nomes = [(npcs.get(str(n)) or {}).get("name") for n in ids(it.get(2))]
            chefe = nomes[0] if len(nomes) == 1 else None
            return ["r" if raide else "d", m, chefe, None]
        fora = [n for n in ids(it.get(2)) if lugar(n)]
        if fora:
            l = lugar(fora[0])
            return ["w", l[0]] if len(fora) > MUNDO_NPCS else ["n", fora[0]]
        if pericia:
            return ["c"]
        return ["?"]

    out_sets, fontes, qinfo, ninfo = [], {}, {}, {}
    # o set novo do Forever com o nome de um set de classe (as versões dos tiers que caem no mundo) é da mesma classe
    por_nome = {r["Name_lang"]: CLASSE[int(r["ID"])] for r in sets if int(r["ID"]) in CLASSE}
    for r in sets:
        pecas = [int(r["ItemID_%d" % i]) for i in range(17) if int(r["ItemID_%d" % i] or 0)]
        if not pecas or any(p not in itens for p in pecas) or any(p in SOD or p in sod for p in pecas):
            continue
        pericia = int(r["RequiredSkill"] or 0)
        mascara = CLASSE.get(int(r["ID"])) or por_nome.get(r["Name_lang"])
        armadura = 0
        for p in pecas:
            c = int((sparse.get(p) or {}).get("AllowableClass") or -1)
            if c > 0 and c & TODAS != TODAS and int(r["ID"]) not in CLASSE and r["Name_lang"] not in por_nome:
                mascara = c if mascara is None else (mascara & c)
            it = itens[p]
            if it.get(12) == 4 and it.get(13) in (1, 2, 3, 4):
                armadura = max(armadura, it.get(13))
        for p in pecas:
            if p not in fontes:
                fontes[p] = origem(p, pericia)
        # a peça de dois chefes sem chance: a instância da maioria das peças do set; os chefes dela juntos
        votos = Counter()
        for p in pecas:
            src = fontes[p]
            if src[0] in ("d", "r"):
                votos[src[1]] += 1
            elif src[0] == "amb":
                for m in {c[0] for c in src[1]}:
                    votos[m] += 1
        for p in pecas:
            src = fontes[p]
            if src[0] != "amb":
                continue
            maioria = TIER_RAIDE.get(int(r["ID"])) or (max(votos, key=lambda m: (votos[m], m)) if votos else None)
            aqui = [c for c in src[1] if c[0] == maioria] or src[1][:1]
            m, raide = aqui[0][0], aqui[0][1]
            quem = sorted({c[2] for c in aqui if c[2]})
            # até três nomes (22 mobs de Scarlet Monastery viravam 410 letras); a chance do empate, se havia
            texto = " / ".join(quem) if len(quem) <= 3 else "%s +%d" % (" / ".join(quem[:2]), len(quem) - 2)
            fontes[p] = ["r" if raide else "d", m, texto if quem else None, round(src[2], 1) or None]
        tipos = Counter(fontes[p][0] for p in pecas)
        kind = max(tipos, key=lambda k: (tipos[k], k != "?"))
        cat = {"d": "dungeon", "r": "raid", "q": "quest", "v": "vendor", "c": "craft", "w": "world",
               "n": "world", "?": "craft"}[kind]
        fac = next((f for t, f in PVP.items() if r["Name_lang"].startswith(t + " ")), "")
        if fac:
            cat = "pvp"
        out_sets.append({"id": int(r["ID"]), "n": r["Name_lang"], "cat": cat, "c": mascara or 0, "a": armadura,
                         "s": pericia, "f": fac, "items": pecas})
    for src in fontes.values():
        if src[0] == "q":
            for q in src[1:]:
                qq = quests[str(q)]
                l = next((lugar(n) for n in qq["startNpcs"] if lugar(n)), None)
                qinfo[q] = [qq["name"], qq["faction"]] + (list(l) if l else [])
        elif src[0] in ("v", "n"):
            n = src[1]
            l = lugar(n)
            ninfo[n] = [(npcs.get(str(n)) or {}).get("name") or "?"] + list(l)

    lines = ["-- AUTO-GERADO (tools/gen_sets.py, #147). Os sets de item do Forever e de onde vem cada peça.",
             "-- Fontes: ItemSet/ItemSparse do cliente %s (wago.tools), o QuestieDB do Forever, DungeonData.lua." % CLIENTE,
             "-- ns.itemSets = { { id, n, cat, c (classes, 0 = todas), a (armadura 1-4, 0 = sem), s (perícia), f (facção do PvP),",
             "--   items } }; cat = dungeon | raid | quest | vendor | pvp | craft | world",
             "-- ns.setSources[item] = { \"d\"|\"r\", masmorra, chefe|nil, chance|nil } | { \"q\", quest, ... } |",
             "--   { \"v\", npc } (vendedor) | { \"n\", npc } (NPC de fora) | { \"w\", zona } (mundo) | { \"c\" } (profissão)",
             "-- ns.setQuests[q] = { nome, facção, zona, x, y }; ns.setNpcs[npc] = { nome, zona, x, y }",
             "local ADDON, ns = ...", "if not ns then return end", "ns.itemSets = {"]
    for s in sorted(out_sets, key=lambda s: s["id"]):
        lines.append("\t{ id = %d, n = %s, cat = %s, c = %d, a = %d, s = %d,%s items = { %s } }," % (
            s["id"], lua_str(s["n"]), lua_str(s["cat"]), s["c"], s["a"], s["s"],
            (" f = %s," % lua_str(s["f"])) if s["f"] else "", ", ".join(str(p) for p in s["items"])))
    lines.append("}")
    lines.append("ns.setSources = {")

    def val(v):
        if v is None:
            return "nil"
        if isinstance(v, str):
            return lua_str(v)
        return ("%g" % v) if isinstance(v, float) else str(v)
    for p in sorted(fontes):
        lines.append("\t[%d] = { %s }," % (p, ", ".join(val(v) for v in fontes[p])))
    lines.append("}")
    lines.append("ns.setQuests = {")
    for q in sorted(qinfo):
        lines.append("\t[%d] = { %s }," % (q, ", ".join(val(v) for v in qinfo[q])))
    lines.append("}")
    lines.append("ns.setNpcs = {")
    for n in sorted(ninfo):
        lines.append("\t[%d] = { %s }," % (n, ", ".join(val(v) for v in ninfo[n])))
    lines.append("}")
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")
    print("ok: %d sets, %d peças, %s" % (len(out_sets), len(fontes),
                                         dict(Counter(s["cat"] for s in out_sets))))


if __name__ == "__main__":
    main(sys.argv[1:])
