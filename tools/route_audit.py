#!/usr/bin/env python3
"""route_audit.py — a rota dos guias de leveling como o jogador a anda (#151).

Percorre a cadeia `next` de cada raça × classe a partir do guia inicial dela, avaliando o `only` como o
Guide.lua (raça, classe, `completed`/`haveq` pelo estado simulado, `level` pela XP das entregas e pelos `ding`),
pulando o passo que o jogo pularia (aceitar o que já pegou ou entregou, fazer ou entregar o que não tem) e mede,
em jardas (coordenadas de mundo do UiMapAssignment do cliente):

  PASSA  — quest pronta para entregar cuja entrega o guia adia com a rota passando por quem a recebe: entre dois
           pontos seguidos, parar lá custaria até DESVIO jardas a mais, a rota depois se afasta de lá (VOLTA jardas,
           ao menos) e entregar ali encurta a rota em GANHO jardas, ao menos, pelo que a entrega custa onde está.
           É o "passou pelo vilarejo e não mandou entregar".
  FICA   — a PASSA que não dá para antecipar, com o porquê: lá um perfil que a faz andaria mais (ou a perderia); é
           o caminho de uma quest com tempo ou de uma escolta; um passo dela na mesma visita leva a rota lá de
           qualquer jeito; um passo entre lá e aqui depende dela.
  ORDEM  — entrega antes de um passo que ainda faz a quest.
  SEMNPC — accept/turnin sem `talk`/`click` (nem o item que começa a quest) no passo, com quem dá ou recebe no banco.
  LONGE  — `talk`/`click` de accept/turnin cujo NPC/objeto não nasce a até PERTO jardas do `|goto` do passo (ou
           nem nasce na zona: o NPC faltante).
  ATOA   — passo só de ir (ponto de voo, viagem; não o `goto` de explorar ou de escolta) que, para algum perfil, é
           uma ida e volta de mais de IDA jardas além do caminho do passo de antes ao de depois.
  SEMMAPA— `goto` numa zona sem mapa de mundo: o guia sairia das medidas sem ninguém ver.

As jardas são de caminhada (`mundo.trecho`): a pé ou de voo, o que for mais rápido, mais a entrada de uma capital.
Os guias que nenhuma cadeia alcança (os de nível 60 à parte) são andados por todo perfil da facção, do `ding` da
entrada, sem quest feita.

`polir()` é a passada final do generate_all: antecipa nos arquivos a PASSA que, simulada em todo perfil do guia, não
faz nenhum andar mais (nem perder uma entrega ou pegar quest abaixo do nível) e encurta a rota de algum.

Uso: python3 tools/route_audit.py [--full] [--faction Horde|Alliance] [--guide <trecho da chave>]
Sai com 1 se houver ocorrência além de FICA.
"""
import glob
import hashlib
import json
import os
import re
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from mundo import dist, mundo, trecho  # noqa: E402
from router import BUILD, com_tempo, esc, na_hora, nivel_por_xp, xp_quest  # noqa: E402

GUIDES = os.environ.get("GUIAS_DIR") or os.path.join(HERE, "..", "Guides", "Leveling")   # outro: comparar com a versão de antes
DESVIO = 300      # jardas a mais para parar no NPC de entrega entre dois pontos seguidos (~40 s correndo)
VOLTA = 400       # e o quanto a rota se afasta dele antes de voltar para entregar
PERTO = 60        # o NPC do passo nasce a até isto do `|goto`
IDA = 1500        # ida e volta só para um ponto (voo, viagem)
GANHO = 100       # e o quanto antecipar a entrega tem de encurtar a rota de alguém
TOLERA = 30       # o quanto ela pode alongar a de outro (o arredondamento das contas)

CLASSES = ("WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID")
RACES = ("HUMAN", "DWARF", "NIGHTELF", "GNOME", "ORC", "SCOURGE", "TAUREN", "TROLL")
# as combinações do jogo clássico; a Skyborne (Forever) leva todas as da facção
POR_RACA = {
    "Horde": {"ORC": ("WARRIOR", "HUNTER", "ROGUE", "SHAMAN", "WARLOCK"),
              "SCOURGE": ("WARRIOR", "ROGUE", "PRIEST", "MAGE", "WARLOCK"),
              "TAUREN": ("WARRIOR", "HUNTER", "SHAMAN", "DRUID"),
              "TROLL": ("WARRIOR", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE"),
              "SKYBORNE": ("WARRIOR", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID")},
    "Alliance": {"HUMAN": ("WARRIOR", "PALADIN", "ROGUE", "PRIEST", "MAGE", "WARLOCK"),
                 "DWARF": ("WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST"),
                 "NIGHTELF": ("WARRIOR", "HUNTER", "ROGUE", "PRIEST", "DRUID"),
                 "GNOME": ("WARRIOR", "ROGUE", "MAGE", "WARLOCK"),
                 "SKYBORNE": ("WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "MAGE", "WARLOCK", "DRUID")},
}
INICIO = {"HUMAN": "Elwynn Forest", "DWARF": "Dun Morogh", "GNOME": "Dun Morogh", "NIGHTELF": "Teldrassil",
          "ORC": "Durotar", "TROLL": "Durotar", "TAUREN": "Mulgore", "SCOURGE": "Tirisfal Glades",
          "SKYBORNE": "Zephras Isle"}

GOTO = re.compile(r"(?:^goto |\|goto )(.+?) (-?[\d.]+),(-?[\d.]+)")
ID = re.compile(r"##(\d+)")
QREF = re.compile(r"\|q (\d+)")


def carrega():
    ld = lambda n: json.load(open(os.path.join(BUILD, n), encoding="utf-8"))  # noqa: E731
    return ld("quests.json"), ld("npcs.json"), ld("objects.json"), ld("zones.json"), ld("xp.json"), ld("items.json")


Q, N, O, Z, XP, ITENS = carrega()
# a nota do passo de fazer é o texto do objetivo (ou do gatilho): o `goto` de explorar não cita a quest com `|q`
POR_NOTA = defaultdict(set)
for _q, _v in Q.items():
    for _t in ((_v.get("objText") or [""])[0], ((_v.get("trigger") or [""]) or [""])[0]):
        if _t:
            POR_NOTA[esc(_t)].add(int(_q))
AREA = {}                                     # nome da zona -> areaID (o primeiro com mapa)
for a, v in sorted(Z.items(), key=lambda x: int(x[0])):
    AREA.setdefault(v.get("name"), int(a))


# --- guias ---------------------------------------------------------------------------------------------------
class Passo:
    __slots__ = ("i", "cond", "linhas", "pts", "accepts", "turnins", "faz", "ding", "so_ir", "texto", "notas")


def _outra_vez(p, q):
    """O passo é outra vez a mesma entrega (a cópia para quem a original deixa de fora) ou a seguinte dela: pode
    ficar depois da entrega antecipada — quem faz as duas acha a de depois feita."""
    return any(t[0] == q for t in p.turnins) or (
        p.accepts and not p.turnins and not p.faz and not re.search(r"(##|\|q )%d\b" % q, " ".join(p.linhas)))


def _ponto(ln):
    """(ponto de mundo, zona) do `goto` da linha, ou None."""
    m = GOTO.search(ln)
    pt = m and mundo(m.group(1), float(m.group(2)), float(m.group(3)))
    return (pt, m.group(1)) if pt else None


def le_corpo(body, arq=None):
    """Os passos do corpo de um guia. Com `arq`, o `goto` sem mapa de mundo vai para SEM_MAPA."""
    passos, cur = [], None
    for raw in body.splitlines():
        ln = raw.strip()
        if not ln:
            continue
        if ln == "step":
            cur = Passo()
            cur.i, cur.cond, cur.linhas, cur.pts = len(passos), "", [], []
            cur.accepts, cur.turnins, cur.faz, cur.ding, cur.texto, cur.notas = [], [], [], None, [], []
            passos.append(cur)
            continue
        if cur is None:
            continue
        cur.texto.append(ln)
        if ln.startswith("only "):
            cur.cond = ln[5:]
            continue
        verbo = ln.split(" ", 1)[0]
        m = GOTO.search(ln)
        pt = _ponto(ln)
        if pt:
            cur.pts.append((pt[0], pt[1], float(m.group(2)), float(m.group(3))))
        elif m and arq:
            SEM_MAPA.append((arq, cur.i, ln))
        if verbo == "note":
            cur.notas.append(ln[5:].strip())
        if verbo == "ding":
            cur.ding = int(ln.split()[1])
        elif verbo in ("accept", "turnin"):
            q = int(ID.search(ln).group(1))
            (cur.accepts if verbo == "accept" else cur.turnins).append((q, len(cur.linhas), pt))
        else:
            for qm in QREF.finditer(ln):
                cur.faz.append(int(qm.group(1)))
        cur.linhas.append(ln)
    for p in passos:
        p.so_ir = bool(p.pts) and not (p.accepts or p.turnins or p.faz) and all(
            l.split(" ", 1)[0] in ("goto", "note") for l in p.linhas)
    return passos


def le_guia(path):
    src = open(path, encoding="utf-8").read()
    key = re.search(r'RegisterGuide\(\s*"([^"]+)"', src).group(1)
    fac = (re.search(r'faction\s*=\s*"(\w+)"', src) or [None, None])[1]
    nxt = re.search(r'next\s*=\s*"([^"]+)"', src)
    body = re.search(r'\}\s*,\s*\[\[(.*?)\]\]', src, re.S).group(1)
    return key, fac, (nxt.group(1) if nxt else None), le_corpo(body, path)


GUIAS = {}
SEM_MAPA = []


def carrega_guias():
    GUIAS.clear()
    del SEM_MAPA[:]
    for f in sorted(glob.glob(os.path.join(GUIDES, "*", "*.lua"))):
        k, fac, nxt, passos = le_guia(f)
        GUIAS[k] = (fac, nxt, passos, f)


carrega_guias()


def inicio(raca, faccao):
    zona = INICIO[raca]
    melhor = None
    for k, (fac, _, _, _) in GUIAS.items():
        if fac == faccao and zona in k:
            lo = int(re.search(r"\((\d+)", k).group(1))
            if melhor is None or lo < melhor[0]:
                melhor = (lo, k)
    return melhor and melhor[1]


def _tokens(cond):
    """Os tokens do `only` como o Guide.lua os junta ("not X", "level >= N" -> "level>=N"), na ordem."""
    palavras, toks, i = (cond or "").split(), [], 0
    while i < len(palavras):
        w = palavras[i]
        if w == "not" and i + 1 < len(palavras):
            toks.append("not " + palavras[i + 1]); i += 2
        elif w == "level" and i + 2 < len(palavras) and palavras[i + 2].isdigit():
            toks.append("level" + palavras[i + 1] + palavras[i + 2]); i += 3
        else:
            toks.append(w); i += 1
    return toks


# --- o jogador ------------------------------------------------------------------------------------------------
class Jogador:
    def __init__(s, faccao, raca, classe, foto=None):
        s.faccao, s.raca, s.classe = faccao, raca, classe
        s.acc, s.feitas = set(), set()
        s.base, s.xp = 1, 0.0
        s.baixo = 0                                # quests que pegou abaixo do reqLevel
        if foto:
            s.acc, s.feitas, s.base, s.xp = set(foto[0]), set(foto[1]), foto[2], foto[3]

    def foto(s):
        return (frozenset(s.acc), frozenset(s.feitas), s.base, s.xp)

    def nivel(s):
        return nivel_por_xp(s.base, s.xp)

    def token(s, tok):
        neg = tok.startswith("not ")
        if neg:
            tok = tok[4:]
        u = tok.upper().replace(" ", "")
        m = re.match(r"^(\w+)\(([^)]*)\)$", tok)
        if m:
            fn, arg = m.group(1).lower(), m.group(2)
            if fn == "completed":
                r = any(int(x) in s.feitas for x in re.findall(r"\d+", arg))
            elif fn == "haveq":
                r = int(arg) in s.acc
            else:                                  # hasitem, knows, collected: o jogador médio não tem
                r = False
        elif re.match(r"^level\s*[<>=]", tok):
            op, n = re.match(r"^level\s*([<>=]=?)\s*(\d+)$", tok).groups()
            lv, n = s.nivel(), int(n)
            r = {">=": lv >= n, "<=": lv <= n, ">": lv > n, "<": lv < n}.get(op, int(lv) == n)
        elif u in ("ALLIANCE", "HORDE"):
            r = u == s.faccao.upper()
        elif u in CLASSES:
            r = u == s.classe
        elif u == "SKYBORNE":
            r = s.raca == "SKYBORNE"
        elif u in RACES or u == "UNDEAD":
            r = s.raca == ("SCOURGE" if u == "UNDEAD" else u)
        else:
            r = True
        return r != neg

    def ve(s, cond):
        return all(s.token(t) for t in _tokens(cond))


def anda(j, passos):
    """Os passos que o jogador `j` faz, na ordem: [(passo, accepts, turnins, faz)] — e atualiza o estado dele."""
    feitos = []
    for p in passos:
        if p.cond and not j.ve(p.cond):
            continue
        acc = [a for a in p.accepts if a[0] not in j.acc and a[0] not in j.feitas]
        tur = [t for t in p.turnins if t[0] in j.acc]
        faz = [q for q in p.faz if q in j.acc or q in j.feitas]
        if not p.faz and not p.accepts and not p.turnins:      # o passo de explorar: pela nota
            faz = sorted({q for n in p.notas for q in POR_NOTA.get(n, ()) if q in j.acc or q in j.feitas})
        if p.accepts and not acc and not p.turnins and not faz:
            continue                              # já pegou ou entregou: o jogo pula
        if p.turnins and not tur and not acc and not faz and not p.accepts:
            continue                              # não tem a quest: o jogo pula
        if p.faz and not faz and not acc and not tur and not (p.accepts or p.turnins):
            continue
        for q, _, _ in acc:
            if ((Q.get(str(q)) or {}).get("reqLevel") or 0) > j.nivel():
                j.baixo += 1
            j.acc.add(q)
        for q, _, _ in tur:
            j.acc.discard(q)
            j.feitas.add(q)
            qq = Q.get(str(q))
            if qq:
                j.xp += xp_quest(q, qq, XP, ITENS)
        if p.ding and p.ding > j.nivel():
            j.base, j.xp = p.ding, 0.0
        feitos.append((p, acc, tur, faz))
    return feitos


# --- as medidas -----------------------------------------------------------------------------------------------
def _desvio(a, e, b, fac):
    """O que parar em `e` custa a mais no trecho a→b — pontos (mundo, zona) —, em jardas; None se não se sabe."""
    ta, tb, tab = (trecho(x[0], x[1], y[0], y[1], fac) for x, y in ((a, e), (e, b), (a, b)))
    return None if None in (ta, tb, tab) else ta + tb - tab


def _perto(pt, e):
    d = dist(pt, e)
    return d is not None and d <= PERTO


def custo_ali(feitos, k, e, fac):
    """O que a entrega do passo `k` de `feitos` (em `e`) custa onde está: a ida até lá e a volta ao caminho, sem
    os passos seguintes de só aceitar no mesmo NPC que vão junto com ela (`antecipa`). None: não se sabe — conta
    como muito."""
    a = next((pt[:2] for pp, _, _, _ in reversed(feitos[:k]) for pt in reversed(pp.pts)), None)
    T, b = feitos[k][0], None
    pode = set(_tokens(T.cond)) | {"completed(%d)" % t[0] for t in T.turnins}
    for pp, _, _, _ in feitos[k + 1:]:
        if not pp.pts:
            continue
        if pp.accepts and not pp.turnins and not pp.faz and all(_perto(pt[0], e[0]) for pt in pp.pts) and \
                set(_tokens(pp.cond)) <= pode:
            continue
        b = pp.pts[0][:2]
        break
    if a is None:
        return None
    return trecho(a[0], a[1], e[0], e[1], fac) if b is None else _desvio(a, e, b, fac)


def passa(feitos, fac):
    """PASSA: [(passo da entrega, quest, passo onde passou, qual ponto dele, desvio, afastou, onde entrega)]."""
    out = []
    pontos, qual = [], []                         # (posição em feitos, (ponto, zona)); o índice do ponto no passo
    for k, (p, _, _, _) in enumerate(feitos):
        for m, pt in enumerate(p.pts):
            pontos.append((k, pt[:2]))
            qual.append(m)
    pronta = {}                                   # quest -> posição em feitos a partir da qual está pronta
    for k, (p, acc, tur, faz) in enumerate(feitos):
        for q, _, _ in acc:
            pronta[q] = k
        for q in faz:
            pronta[q] = max(pronta.get(q, -1), k)
    for k, (p, acc, tur, faz) in enumerate(feitos):
        for q, li, e in tur:
            if not e or q not in pronta or pronta[q] >= k:
                continue
            # o ponto onde o jogador está quando a quest fica pronta é o último do passo pronta[q] (ou antes)
            ini = max((n for n, (kk, _) in enumerate(pontos) if kk <= pronta[q]), default=None)
            fim = next((n for n, (kk, _) in enumerate(pontos) if kk >= k), None)
            if ini is None or fim is None:
                continue
            agora = custo_ali(feitos, k, e, fac)
            for n in range(ini, fim - 1):
                dv = _desvio(pontos[n][1], e, pontos[n + 1][1], fac)
                if dv is None or dv > DESVIO:
                    continue
                longe = max((dist(pontos[x][1][0], e[0]) or 0) for x in range(n + 1, fim))
                if longe >= VOLTA and (agora is None or agora - dv >= GANHO):
                    out.append((p, q, feitos[pontos[n + 1][0]][0], qual[n + 1], dv, longe, e))
                break
    return out


def rota(feitos, fac):
    """As jardas (de caminhada) que o jogador anda pelos passos `feitos`."""
    tot, ant = 0.0, None
    for p, _, _, _ in feitos:
        for pt in p.pts:
            if ant is not None:
                t = trecho(ant[0], ant[1], pt[0], pt[1], fac)
                tot += t or 0
            ant = pt
    return tot


class Perfil:
    """Um raça × classe na entrada de um guia: o estado dele ali (`foto`) e o que fez no guia (`feitos`)."""
    __slots__ = ("nome", "fac", "raca", "classe", "foto", "feitos")

    def __init__(s, nome, fac, raca, classe, foto, feitos):
        s.nome, s.fac, s.raca, s.classe, s.foto, s.feitos = nome, fac, raca, classe, foto, feitos

    def anda(s, passos):
        j = Jogador(s.fac, s.raca, s.classe, s.foto)
        feitos = anda(j, passos)
        return feitos, (rota(feitos, s.fac), frozenset(t[0] for _, _, tur, _ in feitos for t in tur),
                        frozenset(a[0] for _, acc, _, _ in feitos for a in acc), j.baixo)


def ordem(feitos):
    """ORDEM: entrega antes de um passo que ainda faz a quest (o objetivo depois da entrega)."""
    out, entregue = [], {}
    for k, (p, acc, tur, faz) in enumerate(feitos):
        for q in faz:
            if q in entregue:
                out.append((entregue[q], q, p))
        for q, _, _ in tur:
            entregue[q] = p
    return out


def semnpc(passos):
    out = []
    for p in passos:
        for lista, chave in ((p.accepts, "start"), (p.turnins, "end")):
            for q, li, _ in lista:
                antes = [l.split(" ", 1)[0] for l in p.linhas[:li]]
                if any(v in ("talk", "click", "use", "collect", "kill", "buy") for v in antes):
                    continue
                qq = Q.get(str(q)) or {}
                if qq.get(chave + "Npcs") or qq.get(chave + "Objects"):
                    out.append((p, q, chave))
    return out


def longe(passos):
    out = []
    for p in passos:
        for lista in (p.accepts, p.turnins):
            for q, li, pt in lista:
                if not pt:
                    continue
                quem = None
                for l in reversed(p.linhas[:li]):
                    v = l.split(" ", 1)[0]
                    if v in ("talk", "click"):
                        m = ID.search(l)
                        quem = (v, int(m.group(1))) if m else None
                        break
                if not quem:
                    continue
                ent = (N if quem[0] == "talk" else O).get(str(quem[1]))
                gm = GOTO.search(p.linhas[li])
                area = AREA.get(gm.group(1)) if gm else None
                sp = ((ent or {}).get("spawns") or {}).get(str(area)) or []
                ds = [dist(pt[0], mundo(gm.group(1), s[0], s[1])) for s in sp if s and s[0] >= 0]
                ds = [d for d in ds if d is not None]
                if not ds or min(ds) > PERTO:
                    out.append((p, q, quem, min(ds) if ds else None))
    return out


def atoa(feitos, fac):
    out = []
    for k, (p, _, _, faz) in enumerate(feitos):
        if not p.so_ir or not p.pts or faz:       # o `goto` de explorar (escolta, descobrir) é objetivo da quest
            continue
        g = p.pts[-1][:2]
        a = next((pt[:2] for pp, _, _, _ in reversed(feitos[:k]) for pt in reversed(pp.pts)), None)
        b = next((pt[:2] for pp, _, _, _ in feitos[k + 1:] for pt in pp.pts), None)
        if a is None or b is None:
            continue
        dv = _desvio(a, g, b, fac)
        if dv is not None and dv > IDA:
            out.append((p, dv))
    return out


def _perfis(so_fac=None):
    """{guia: [Perfil]}: cada raça × classe pela cadeia `next` desde o guia inicial dela; o guia que nenhuma
    cadeia alcança, por todo raça × classe da facção, do `ding` da entrada dele (ou do começo da faixa)."""
    por_guia, vistos = defaultdict(list), set()
    for fac, racas in POR_RACA.items():
        if so_fac and fac != so_fac:
            continue
        for raca, classes in racas.items():
            for classe in classes:
                j = Jogador(fac, raca, classe)
                k, cadeia = inicio(raca, fac), set()
                while k and k in GUIAS and k not in cadeia:
                    cadeia.add(k)
                    foto = j.foto()
                    feitos = anda(j, GUIAS[k][2])
                    por_guia[k].append(Perfil("%s %s" % (raca.title(), classe.title()), fac, raca, classe, foto,
                                              feitos))
                    k = GUIAS[k][1]
                vistos |= cadeia
    for k, (fac, _, passos, _) in sorted(GUIAS.items()):
        if k in vistos or (so_fac and fac and fac != so_fac):
            continue
        ding = next((p.ding for p in passos if p.ding), None) or int(re.search(r"\((\d+)", k).group(1))
        for f, racas in POR_RACA.items():
            if fac and f != fac or so_fac and f != so_fac:
                continue
            for raca, classes in racas.items():
                for classe in classes:
                    j = Jogador(f, raca, classe, (frozenset(), frozenset(), ding, 0.0))
                    foto = j.foto()
                    por_guia[k].append(Perfil("%s %s" % (raca.title(), classe.title()), f, raca, classe, foto,
                                              anda(j, passos)))
    return por_guia


def audita(so_fac=None, so_guia=None, perfis=False):
    """(achados, detalhe[, {guia: [Perfil]}]): achados[(tipo, guia, passo, quest)] = {perfis}."""
    achados = defaultdict(set)                   # (tipo, guia, passo, detalhe) -> perfis
    detalhe = {}
    por_guia = _perfis(so_fac)
    for k, lista in sorted(por_guia.items()):
        if so_guia and so_guia not in k:
            continue
        for pf in lista:
            for p, q, onde, m, dv, lg, e in passa(pf.feitos, pf.fac):
                c = ("PASSA", k, p.i, q)
                achados[c].add(pf.nome)
                detalhe.setdefault(c, (onde.i, dv, lg, m, e))
            for p, q, depois in ordem(pf.feitos):
                c = ("ORDEM", k, p.i, q)
                achados[c].add(pf.nome)
                detalhe.setdefault(c, (depois.i,))
            for p, dv in atoa(pf.feitos, pf.fac):
                c = ("ATOA", k, p.i, 0)
                achados[c].add(pf.nome)
                detalhe.setdefault(c, (dv,))
    # FICA: a entrega que não dá para antecipar sem fazer um perfil andar mais, ou que um passo dela leva a rota lá
    for c in [c for c in achados if c[0] == "PASSA"]:
        _, k, i, q = c
        onde, dv, lg, m, e = detalhe[c]
        _, porque = plano(por_guia[k], GUIAS[k][2], i, q, onde, m)
        if porque and not porque.startswith("!"):
            achados[("FICA",) + c[1:]] = achados.pop(c)
            detalhe[("FICA",) + c[1:]] = (onde, dv, porque)
    for k, (fac, _, passos, arq) in GUIAS.items():
        if (so_fac and fac and fac != so_fac) or (so_guia and so_guia not in k):
            continue
        for p, q, chave in semnpc(passos):
            achados[("SEMNPC", k, p.i, q)].add("-")
            detalhe[("SEMNPC", k, p.i, q)] = (chave,)
        for p, q, quem, d in longe(passos):
            achados[("LONGE", k, p.i, q)].add("-")
            detalhe[("LONGE", k, p.i, q)] = (quem, d)
        for a, i, ln in SEM_MAPA:
            if a == arq:
                achados[("SEMMAPA", k, i, 0)].add("-")
                detalhe[("SEMMAPA", k, i, 0)] = (ln,)
    return (achados, detalhe, por_guia) if perfis else (achados, detalhe)


# --- a passada final do gerador ----------------------------------------------------------------------------------
def _corpo(passos):
    out = []
    for p in passos:
        out.append("step")
        out += ["  " + ln for ln in p.texto]
    return "\n".join(out)


def _escreve(k, passos):
    """O corpo do guia `k` a partir dos passos, com a `rev` como o roteador a calcula."""
    path = GUIAS[k][3]
    src = open(path, encoding="utf-8").read()
    corpo = _corpo(passos)
    src = re.sub(r'rev = "[0-9a-f]+"', 'rev = "%s"' % hashlib.sha1(corpo.encode("utf-8")).hexdigest()[:8], src, count=1)
    src = re.sub(r"(\}, \[\[\n).*?(\n\]\]\))", lambda m: m.group(1) + corpo + m.group(2), src, count=1, flags=re.S)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(src)


def _so_entrega(p):
    verbos = [ln.split(" ", 1)[0] for ln in p.linhas]
    return len(p.turnins) == 1 and all(v in ("note", "talk", "click", "turnin") for v in verbos)


def _cita(p, q):
    return bool(re.search(r"(##|\|q |[(,])%d\b" % q, " ".join([p.cond] + p.linhas)))


def _passo(texto):
    p = Passo()
    p.texto = texto
    return p


def antecipa(passos, i, q, onde, m, fora=None, leva=True):
    """(passos com a entrega `i` antes do ponto `m` do passo `onde` — partido em dois ali —, None) ou (None, o
    porquê não dá). O porquê começa com "!" quando é uma falha do gerador, não uma razão para a entrega ficar.
    Com `fora` (uma classe ou raça), vai uma cópia com `not <fora>` e a original fica para quem ela deixa de fora.
    Com `leva`, o aceite da seguinte no mesmo NPC, logo depois, vai junto."""
    T = passos[i]
    if not _so_entrega(T):
        return None, "!o passo da entrega faz mais que entregar"
    k = next((k for k in range(onde, i) if _cita(passos[k], q) and not _outra_vez(passos[k], q)), None)
    if k is not None:
        return None, "o passo %d, entre lá e aqui, depende dela" % k
    for a, p in enumerate(passos[:onde]):         # entre o aceite e a entrega da quest com tempo, ou o passo
        for t in p.accepts:                       # da escolta: ali não entra nada (falha se demora ou sai)
            qq = Q.get(str(t[0]))
            if not qq or not na_hora(qq):
                continue
            tempo = com_tempo(qq)
            u = next((u for u in range(a + 1, len(passos)) if any(x[0] == t[0] for x in passos[u].turnins) or
                      not tempo and (t[0] in passos[u].faz or any(t[0] in POR_NOTA.get(n, ()) for n in passos[u].notas))),
                     None)
            if u is not None and onde <= u:
                return None, "é o caminho da %s %d (passos %d a %d)" % (
                    "quest com tempo" if tempo else "escolta", t[0], a, u)
    E = T.pts[-1][0]
    perto = lambda p: bool(p.pts) and _perto(p.pts[0][0], E)      # noqa: E731
    # a seguinte no mesmo NPC logo depois vai junto, se só pede a entrega (o `only` dela cabe no da entrega)
    pode, n = set(_tokens(T.cond)) | {"completed(%d)" % q}, i + 1
    while leva and n < len(passos) and passos[n].accepts and not passos[n].turnins and not passos[n].faz and \
            perto(passos[n]) and set(_tokens(passos[n].cond)) <= pode:
        n += 1
    T, fim = passos[i:n], n
    # a cópia de depois, para quem via menos que a original, sobra quando ela muda de lugar
    sobra = lambda p: not fora and any(p.linhas == t.linhas and set(_tokens(p.cond)) >= set(_tokens(t.cond))  # noqa: E731
                                       for t in T)
    for k in range(fim, len(passos)):             # a visita fica por um passo dela que não vai junto
        if passos[k].pts and not all(_perto(pt[0], E) for pt in passos[k].pts):
            break
        if _cita(passos[k], q) and not sobra(passos[k]):
            return None, "o passo %d dela, no mesmo NPC, leva a rota lá de qualquer jeito" % k
    if fora:                                      # a cópia; a original e a seguinte ficam onde estão
        T = [_passo(["only " + " ".join(filter(None, [p.cond, "not " + fora]))] +
                    [ln for ln in p.texto if not ln.startswith("only ")]) for p in T]
        meio, depois = passos[onde:i], passos[i:]
    else:
        meio, depois = [p for p in passos[onde:i] if not sobra(p)], [p for p in passos[fim:] if not sobra(p)]
    if m == 0:
        return passos[:onde] + T + meio + depois, None
    b = passos[onde]
    if b.accepts or b.turnins:
        return None, "!o passo %d tem accept/turnin e não se parte" % onde
    only = [ln for ln in b.texto if ln.startswith("only ")]
    linhas = [ln for ln in b.texto if not ln.startswith("only ")]
    corte = [n for n, ln in enumerate(linhas) if _ponto(ln)][m]      # os pontos do passo são os das linhas
    notas = [ln for ln in linhas[:corte] if ln.startswith("note ")]
    return passos[:onde] + [_passo(only + linhas[:corte])] + T + [_passo(only + notas + linhas[corte:])] + \
        [p for p in meio if p is not b] + depois, None


RACA_TOKEN = {"Human": "Human", "Dwarf": "Dwarf", "Nightelf": "NightElf", "Gnome": "Gnome", "Orc": "Orc",
              "Scourge": "Undead", "Tauren": "Tauren", "Troll": "Troll", "Skyborne": "Skyborne"}


def plano(perfis, passos, i, q, onde, m):
    """(os passos com a entrega `i` antes do ponto `m` do passo `onde`, None) ou (None, o porquê ela fica). Vale a
    mudança que, andada por todo perfil do guia, não faz nenhum andar mais de TOLERA jardas, perder uma entrega ou um
    aceite, ou pegar quest abaixo do nível — e encurta a rota de algum em GANHO. Se os que piorariam são todos de
    uma classe (ou de uma raça), vai uma cópia que os deixa de fora."""
    antes = {pf.nome: pf.anda(passos)[1] for pf in perfis}

    def testa(fora, leva):
        novo, porque = antecipa(passos, i, q, onde, m, fora, leva)
        if not novo:
            return None, porque, []
        novo, piores, ganho = le_corpo(_corpo(novo)), [], 0
        for pf in perfis:
            (c0, t0, a0, b0), (c1, t1, a1, b1) = antes[pf.nome], pf.anda(novo)[1]
            if (t1, a1) != (t0, a0):
                piores.append((pf, "deixaria de entregar ou de pegar uma quest"))
            elif b1 > b0:
                piores.append((pf, "pegaria uma quest abaixo do nível"))
            elif c1 > c0 + TOLERA:
                piores.append((pf, "andaria %d jd a mais" % (c1 - c0)))
            ganho = max(ganho, c0 - c1)
        if ganho < GANHO:                        # um passo de depois leva a rota lá de qualquer jeito
            return None, "ali ela não encurta a rota de ninguém: a rota volta lá depois", []
        if piores:
            return None, None, piores
        return novo, None, []

    porque = None
    for leva in (True, False):
        novo, motivo, piores = testa(None, leva)
        if novo:
            return novo, None
        classes = {pf.classe.title() for pf, _ in piores}
        racas = {RACA_TOKEN[pf.raca.title()] for pf, _ in piores}
        for fora in [c for c in (classes, racas) if len(c) == 1]:
            novo, _, _ = testa(fora.pop(), leva)
            if novo:
                return novo, None
        porque = porque or motivo or "lá %s %s" % (piores[0][0].nome, piores[0][1])
    return None, porque


def polir(limite=400):
    """A passada final do gerador (#151): guia a guia, a entrega que a auditoria acha pronta no caminho (PASSA) vai
    para antes do ponto onde a rota passa, se o `plano` serve a todo perfil do guia — uma de cada vez, auditando de
    novo depois de cada uma. Devolve quantas moveu (ou copiou)."""
    carrega_guias()
    movidas = 0
    for k, perfis in sorted(_perfis().items()):
        passos, mudou, tentadas = GUIAS[k][2], False, set()
        for _ in range(limite):
            achou = set()
            for pf in perfis:
                for p, q, onde, m, _, _, _ in passa(pf.anda(passos)[0], pf.fac):
                    achou.add((onde.i, m, p.i, q))
            novo = None
            for onde, m, i, q in sorted(achou):
                chave = (q, "\n".join(passos[i].texto), "\n".join(passos[onde].texto), m)
                if chave in tentadas:
                    continue
                tentadas.add(chave)
                novo, _ = plano(perfis, passos, i, q, onde, m)
                if novo:
                    break
            if not novo:
                break
            passos, mudou = novo, True
            movidas += 1
        if mudou:
            _escreve(k, passos)
    carrega_guias()
    return movidas


def main(argv):
    full = "--full" in argv
    so_fac = argv[argv.index("--faction") + 1] if "--faction" in argv else None
    so_guia = argv[argv.index("--guide") + 1] if "--guide" in argv else None
    achados, detalhe = audita(so_fac, so_guia)
    por_tipo = defaultdict(int)
    for c in sorted(achados, key=lambda c: (c[0], c[1], c[2])):
        por_tipo[c[0]] += 1
        if full:
            tipo, k, i, q = c
            nome = (Q.get(str(q)) or {}).get("name", "")
            d = detalhe.get(c)
            if tipo == "PASSA":
                info = "pronta, passa no passo %d (desvio %d jd, se afasta %d jd)" % (d[0], d[1], d[2])
            elif tipo == "FICA":
                info = "passa no passo %d (desvio %d jd), mas %s" % d
            elif tipo == "ORDEM":
                info = "entregue antes do passo %d, que ainda a faz" % d[0]
            elif tipo == "ATOA":
                info = "ida e volta de %d jd" % d[0]
            elif tipo == "SEMMAPA":
                info = "zona sem mapa de mundo: %s" % d[0]
            elif tipo == "SEMNPC":
                info = "sem quem %s" % ("dá" if d[0] == "start" else "recebe")
            else:
                info = "%s##%d a %s" % (d[0][0], d[0][1], "%d jd" % d[1] if d[1] is not None else "sem spawn na zona")
            perfis = sorted(achados[c])
            print("%-6s %s s%d %s %s — %s [%d perfis: %s]" % (tipo, k, i, q or "", nome, info, len(perfis),
                                                             ", ".join(perfis[:4]) + (" ..." if len(perfis) > 4 else "")))
    print("total:", dict(por_tipo) or 0)
    return 1 if any(c[0] != "FICA" for c in achados) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
