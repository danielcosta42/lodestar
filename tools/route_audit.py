#!/usr/bin/env python3
"""route_audit.py — a rota dos guias de leveling como o jogador a anda (#151).

Percorre a cadeia `next` de cada raça × classe a partir do guia inicial dela, avaliando o `only` como o
Guide.lua (raça, classe, `completed`/`haveq` pelo estado simulado, `level` pela XP das entregas e pelos `ding`),
pulando o passo que o jogo pularia (aceitar o que já pegou ou entregou, fazer o que não tem; a entrega do que não
tem, o Guide.lua não pula: a simulação segue e conta, para a passada final não criar uma) e mede,
em jardas (coordenadas de mundo do UiMapAssignment do cliente):

  PASSA  — quest pronta para entregar cuja entrega o guia adia com a rota passando por quem a recebe: entre dois
           pontos seguidos, parar lá custaria até DESVIO jardas a mais, a rota depois se afasta de lá (VOLTA jardas,
           ao menos) e entregar ali encurta a rota em GANHO jardas, ao menos, pelo que a entrega custa onde está —
           ou a rota passa no NPC (até PERTO jardas) e sai do vilarejo (HUB jardas) antes de voltar, o que basta. É o
           "passou pelo vilarejo e não mandou entregar".
           Cada passo por onde a rota passa assim é um lugar a tentar, se um dos dois pontos fica na zona do NPC
           (noutra zona, a reta não vê a serra entre elas).
  FICA   — a PASSA que não dá para antecipar a nenhum desses lugares, com o porquê do de menor desvio: lá um perfil
           que a faz andaria mais (ou a perderia); é o caminho de uma quest com tempo ou de uma escolta; um passo
           dela na mesma visita leva a rota lá de qualquer jeito; um passo entre lá e aqui depende dela.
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
faz nenhum andar mais de TOLERA jardas, somadas as mudanças no guia (nem perder uma entrega, pegar quest antes do
nível ou do pré-requisito, entregar antes do objetivo ou parar numa entrega sem a quest) e encurta a rota de algum
em GANHO — ou a rota passa no NPC; depois, com a mesma prova, a que custa um desvio de até IDA jardas num ponto de
antes e poupa mais que isso onde está. Antes das entregas, o voo (`voo_no_lugar`) e os aceites (`aceite_no_caminho`).

Uso: python3 tools/route_audit.py [--full] [--faction Horde|Alliance] [--guide <trecho da chave>]
Sai com 1 se houver ocorrência além de FICA.
"""
import functools
import glob
import hashlib
import json
import os
import re
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from mundo import dist, mundo, no_de_voo, nos, travessia, trecho  # noqa: E402
from router import BUILD, DIARIO, LV_ACIMA, VOO_FOLGA, com_tempo, esc, na_hora, nivel_por_xp, xp_quest  # noqa: E402

GUIDES = os.environ.get("GUIAS_DIR") or os.path.join(HERE, "..", "Guides", "Leveling")   # outro: comparar com a versão de antes
DESVIO = 300      # jardas a mais para parar no NPC de entrega entre dois pontos seguidos (~40 s correndo)
VOLTA = 400       # e o quanto a rota se afasta dele antes de voltar para entregar
PERTO = 60        # o NPC do passo nasce a até isto do `|goto`
IDA = 1500        # ida e volta só para um ponto (voo, viagem)
GANHO = 50        # e o quanto antecipar a entrega tem de encurtar a rota de alguém (fora do NPC)
TOLERA = 30       # o quanto ela pode alongar a de outro (o arredondamento das contas)
VOLTAS = 4        # as voltas de aceites e entregas na passada final
HUB = 150         # a mesma visita: os passos seguidos a até isto do NPC de entrega (o vilarejo)

CLASSES = ("WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID")
RACES = ("HUMAN", "DWARF", "NIGHTELF", "GNOME", "ORC", "SCOURGE", "TAUREN", "TROLL")
# as combinações do jogo clássico; a Skyborne (Forever) leva todas as da facção. As outras que o Forever tem
# (Undead Paladin, Dwarf Shaman...) vêm dos guias que as citam (`_combinacoes`)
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
# quem dá a primeira quest de cada raça, ao lado de onde ela nasce: a chegada do guia inicial (sem ela, ir ao
# primeiro passo não custava nada, e a passada punha qualquer aceite no começo: Dun Morogh começava em Talin
# Keeneye, 358 jd a oeste de Sten Stoutarm, e voltava a ele)
NASCE = {"HUMAN": 823, "DWARF": 658, "GNOME": 658, "NIGHTELF": 2079, "ORC": 10176, "TROLL": 10176,
         "TAUREN": 2981, "SCOURGE": 1568, "SKYBORNE": 251362}

# o voo que cada raça conhece ao nascer: o da capital (a Skyborne, nenhum)
VOO_INICIAL = {"ORC": "Orgrimmar", "TROLL": "Orgrimmar", "TAUREN": "Thunder Bluff", "SCOURGE": "Undercity",
               "HUMAN": "Stormwind", "DWARF": "Ironforge", "GNOME": "Ironforge", "NIGHTELF": "Rut'theran"}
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
    """O passo é outra vez a mesma entrega (a cópia para quem a original deixa de fora) ou a seguinte dela — o
    aceite que só o `completed(q)` cita: pode ficar depois da entrega antecipada (quem faz as duas acha a de depois
    feita; a seguinte, quem entregou antes também vê). O `not completed(q)` e o `haveq(q)` pulariam o passo."""
    if any(t[0] == q for t in p.turnins):
        return True
    if not p.accepts or p.turnins or p.faz or _cita_linhas(p, q):
        return False
    return all(t.startswith("completed(") for t in _tokens(p.cond) if q in _ids(t))


def _ponto(ln):
    """(ponto de mundo, zona) do `goto` da linha, ou None."""
    m = GOTO.search(ln)
    pt = m and mundo(m.group(1), float(m.group(2)), float(m.group(3)))
    return (pt, m.group(1)) if pt else None


def _mesmo_npc(q):
    """A quest `q` volta a quem a deu (o mesmo NPC ou objeto)."""
    d = Q.get(str(q)) or {}
    return bool(set(d.get("startNpcs") or ()) & set(d.get("endNpcs") or ()) or
                set(d.get("startObjects") or ()) & set(d.get("endObjects") or ()))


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
        # a entrega com o objetivo só na nota, a quem deu a quest, não diz onde ele se faz (explorar Shaper's Terrace
        # e entregar a Curator Thorius, em Ironforge): conta como feito ali. A outro NPC ("Speak with Senani…"), não:
        # levar ou falar é a própria entrega
        p.faz += [t[0] for t in p.turnins if _mesmo_npc(t[0]) and any(t[0] in POR_NOTA.get(n, ()) for n in p.notas)]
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


def nasce(raca):
    """(ponto de mundo, zona) onde a raça nasce: o NPC de NASCE na zona de INICIO; None sem spawn lá."""
    zona = INICIO[raca]
    sp = ((N.get(str(NASCE.get(raca))) or {}).get("spawns") or {}).get(str(AREA.get(zona))) or []
    pt = next((mundo(zona, s[0], s[1]) for s in sp if s and s[0] >= 0), None)
    return (pt, zona) if pt else None


@functools.lru_cache(maxsize=None)
def _le_token(tok):
    """(not?, tipo, argumento) do token do `only`, avaliado como o Guide.lua: completed(a,b) é qualquer uma; hasitem,
    knows e collected, o jogador médio não tem; `isdead` é falso (vivo); `skill(id)<N`, verdadeiro (a perícia não
    aprendida fica abaixo); `level>=` sem o número, falso; o token desconhecido não bloqueia."""
    neg = tok.startswith("not ")
    if neg:
        tok = tok[4:]
    u = tok.upper().replace(" ", "")
    m = re.match(r"^(\w+)\(([^)]*)\)$", tok)
    if m:
        fn, arg = m.group(1).lower(), m.group(2)
        if fn == "completed":
            return neg, "completed", tuple(int(x) for x in re.findall(r"\d+", arg))
        if fn == "haveq":
            return neg, "haveq", int(arg)
        return neg, "fixo", False
    if tok == "isdead":
        return neg, "fixo", False
    if re.match(r"^skill\w*\(\d+\)[<>=]", tok):
        sk = re.match(r"^skill\w*\(\d+\)([<>=]=?)(\d+)$", tok)
        return neg, "fixo", bool(sk) and sk.group(1) in ("<", "<=")
    if re.match(r"^level\s*[<>=]", tok):
        lvm = re.match(r"^level\s*([<>=]=?)\s*(\d+)$", tok)
        return (neg, "level", (lvm.group(1), int(lvm.group(2)))) if lvm else (neg, "fixo", False)
    if u in ("ALLIANCE", "HORDE"):
        return neg, "faccao", u
    if u in CLASSES:
        return neg, "classe", u
    if u == "SKYBORNE":
        return neg, "raca", "SKYBORNE"
    if u in RACES or u == "UNDEAD":
        return neg, "raca", "SCOURGE" if u == "UNDEAD" else u
    return neg, "fixo", True


@functools.lru_cache(maxsize=None)
def _tokens(cond):
    """Os tokens do `only` como o Guide.lua os junta ("not X", "level >= N" -> "level>=N"), na ordem."""
    palavras, toks, i = (cond or "").split(), [], 0   # (uma tupla: o resultado é guardado)
    while i < len(palavras):
        w = palavras[i]
        if w == "not" and i + 1 < len(palavras):
            toks.append("not " + palavras[i + 1]); i += 2
        elif w == "level" and i + 2 < len(palavras) and palavras[i + 2].isdigit():
            toks.append("level" + palavras[i + 1] + palavras[i + 2]); i += 3
        elif w == "level" and i + 1 < len(palavras):           # "level >=" sem o número: um token (falso)
            toks.append("level" + palavras[i + 1]); i += 2
        else:
            toks.append(w); i += 1
    return tuple(toks)


# --- o jogador ------------------------------------------------------------------------------------------------
class Jogador:
    def __init__(s, faccao, raca, classe, foto=None):
        s.faccao, s.raca, s.classe = faccao, raca, classe
        s.acc, s.feitas = set(), set()
        s.base, s.xp = 1, 0.0
        s.baixo = 0                                # quests que pegou abaixo do reqLevel
        s.preso = 0                                # entregas que vê sem ter a quest: o Guide.lua para nelas
        s.pico = 0                                 # o máximo de quests no diário
        s.voos = {i for i, n in nos(faccao).items() if VOO_INICIAL.get(raca) and n.startswith(VOO_INICIAL[raca])}
        if foto:
            s.acc, s.feitas, s.base, s.xp, s.voos = set(foto[0]), set(foto[1]), foto[2], foto[3], set(foto[4])

    def foto(s):
        return (frozenset(s.acc), frozenset(s.feitas), s.base, s.xp, frozenset(s.voos))

    def nivel(s):
        return _nivel(s.base, s.xp)

    def token(s, tok):
        neg, kind, arg = _le_token(tok)
        if kind == "completed":
            r = any(x in s.feitas for x in arg)
        elif kind == "haveq":
            r = arg in s.acc
        elif kind == "level":
            lv = s.nivel()
            op, n = arg
            r = {">=": lv >= n, "<=": lv <= n, ">": lv > n, "<": lv < n}.get(op, int(lv) == n)
        elif kind == "faccao":
            r = arg == s.faccao.upper()
        elif kind == "classe":
            r = arg == s.classe
        elif kind == "raca":
            r = s.raca == arg
        else:
            r = arg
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
            # entregue antes, o passo se dá por feito (IsQuestComplete); sem a quest, o Guide.lua para ali e o
            # jogador pula à mão: a simulação segue, e conta
            j.preso += any(t[0] not in j.feitas for t in p.turnins)
            continue
        if p.faz and not faz and not acc and not tur and not (p.accepts or p.turnins):
            continue
        for q, _, _ in acc:
            qq = Q.get(str(q)) or {}
            pre1, preg = qq.get("preSingle") or (), qq.get("preGroup") or ()
            lv = j.nivel()                         # antes do nível do jogo, do nível do roteador, do pré-requisito:
            j.baixo += ((qq.get("reqLevel") or 0) > lv) + ((qq.get("questLevel") or 0) - LV_ACIMA > lv) + \
                bool(pre1 and not any(x in j.feitas for x in pre1) or any(x not in j.feitas for x in preg))
            # cada um conta (a quest que já vinha acima do nível não esconde o pré-requisito que falta)
            j.acc.add(q)
        j.pico = max(j.pico, len(j.acc))
        for q, _, _ in tur:
            j.acc.discard(q)
            j.feitas.add(q)
            qq = Q.get(str(q))
            if qq:
                j.xp += _xp(q)
        if p.ding and p.ding > j.nivel():
            j.base, j.xp = p.ding, 0.0
        if _voo(p, j.faccao) is not None:
            j.voos.add(_voo(p, j.faccao))
        feitos.append((p, acc, tur, faz))
    return feitos


def _voo(p, fac):
    """O mestre de voo que o passo `{fp}` ensina, ou None."""
    if p.notas and p.pts and any(n.startswith("{fp}") for n in p.notas):
        return _no_de_voo(p.pts[-1][0], fac)
    return None


# a passada final anda o guia uma vez por lugar que prova: o que não muda, uma vez só
_nivel = functools.lru_cache(maxsize=1 << 16)(nivel_por_xp)
_no_de_voo = functools.lru_cache(maxsize=None)(no_de_voo)


@functools.lru_cache(maxsize=None)
def _xp(q):
    qq = Q.get(str(q))
    return xp_quest(q, qq, XP, ITENS) if qq else 0


def _voos_de(feitos, fac, voos0):
    """Os mestres de voo que o jogador conhece ao chegar a cada passo de `feitos`."""
    out, v = [], set(voos0)
    for p, _, _, _ in feitos:
        out.append(frozenset(v))
        if _voo(p, fac) is not None:
            v.add(_voo(p, fac))
    return out


# --- as medidas -----------------------------------------------------------------------------------------------
def _desvio(a, e, b, fac, voos):
    """O que parar em `e` custa a mais no trecho a→b — pontos (mundo, zona) —, em jardas, com os mestres de voo
    `voos`; None se não se sabe."""
    ta, tb, tab = (trecho(x[0], x[1], y[0], y[1], fac, voos) for x, y in ((a, e), (e, b), (a, b)))
    return None if None in (ta, tb, tab) else ta + tb - tab


def _perto(pt, e, ate=PERTO):
    d = dist(pt, e)
    return d is not None and d <= ate


def _da_visita(p, e):
    """Passo que vai junto com a entrega na mesma visita: só entregar ou só aceitar, a até HUB jardas dela."""
    return bool(p.pts) and (_so_entrega(p) or _so_aceite(p)) and all(_perto(pt[0], e, HUB) for pt in p.pts)


def custo_ali(feitos, k, e, fac, voos):
    """O que a entrega do passo `k` de `feitos` (em `e`) custa onde está: a ida e a volta da visita — os passos de
    só entregar ou só aceitar ali, que vão junto (`antecipa(grupo=True)`). None: não se sabe — conta como muito."""
    a = b = None
    for pp, _, _, _ in reversed(feitos[:k]):
        if pp.pts and not _da_visita(pp, e[0]):
            a = pp.pts[-1][:2]
            break
    for pp, _, _, _ in feitos[k + 1:]:
        if pp.pts and not _da_visita(pp, e[0]):
            b = pp.pts[0][:2]
            break
    if a is None:
        return None
    return trecho(a[0], a[1], e[0], e[1], fac, voos) if b is None else _desvio(a, e, b, fac, voos)


def passa(feitos, fac, voos0, desvio=DESVIO, ja=()):
    """PASSA: [(passo da entrega, quest, passo onde passou, qual ponto dele, desvio, afastou, onde entrega, no NPC)],
    cada passo por onde a rota passa com ela pronta (o ponto dele de menor desvio), entre dois pontos dos quais um
    fica na zona dela. Serve o ponto onde a entrega custa até `desvio` (maior na passada final: o desvio médio que
    poupa mais), de onde a rota se afasta VOLTA e que poupa GANHO onde está — ou onde a rota passa no NPC (um desvio
    até PERTO, ou um ponto a até PERTO dele) e depois sai do vilarejo (HUB) antes de voltar, o que basta: o jogador
    está ali com ela pronta (Sergeant Yohwa, no acampamento de Stranglethorn). A quest que já vem no diário (`ja`, a
    carta de outro guia) está pronta desde o primeiro ponto, se nenhum passo a faz."""
    out, voos = [], _voos_de(feitos, fac, voos0)
    pontos, qual = [], []                         # (posição em feitos, (ponto, zona)); o índice do ponto no passo
    for k, (p, _, _, _) in enumerate(feitos):
        for m, pt in enumerate(p.pts):
            pontos.append((k, pt[:2]))
            qual.append(m)
    pronta = {q: -1 for q in ja}                  # quest -> posição em feitos a partir da qual está pronta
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
            ini = 0 if pronta[q] < 0 else max((n for n, (kk, _) in enumerate(pontos) if kk <= pronta[q]), default=None)
            fim = next((n for n, (kk, _) in enumerate(pontos) if kk >= k), None)
            if ini is None or fim is None:
                continue
            agora, melhor, longe = custo_ali(feitos, k, e, fac, voos[k]), {}, {}
            for x in range(fim - 1, ini, -1):    # o quanto a rota se afasta dela do ponto x até a entrega
                d = dist(pontos[x][1][0], e[0])   # None: outro continente, longe
                longe[x] = max(float("inf") if d is None else d, longe.get(x + 1, 0))
            for n in range(ini, fim - 1):
                if e[1] not in (pontos[n][1][1], pontos[n + 1][1][1]):
                    continue                      # noutra zona: a reta não vê a serra (Malaka'Jin e Mulgore)
                dv = _desvio(pontos[n][1], e, pontos[n + 1][1], fac, voos[pontos[n + 1][0]])
                if dv is None or dv > desvio:
                    continue
                # no NPC: Threat From the Sea, em Swamp of Sorrows, saía de Tok'Kar, a 57 jd de Katar (um desvio de
                # 114), e a entrega vinha depois de uma volta de 3200 jd
                ali = dv <= PERTO or any(_perto(pontos[x][1][0], e[0]) for x in (n, n + 1))
                if longe[n + 1] < VOLTA and not (ali and longe[n + 1] >= HUB):
                    continue                      # a rota não se afasta: só no NPC, se sai do vilarejo e volta
                kk = pontos[n + 1][0]
                if (agora is None or agora - dv >= GANHO or ali) and (kk not in melhor or dv < melhor[kk][4]):
                    melhor[kk] = (p, q, feitos[kk][0], qual[n + 1], dv, longe[n + 1], e, ali)
            out += [melhor[kk] for kk in sorted(melhor)]
    return out


def rota(feitos, fac, voos0, chegada=None):
    """As jardas (de caminhada) que o jogador anda pelos passos `feitos`, com os voos que conhece em cada um, desde
    a `chegada` (o último ponto do guia de antes; None: do primeiro ponto); entre continentes, a ida ao cais e a
    vinda do outro (`travessia`), ou IDA se nenhum barco liga os dois."""
    tot, ant = 0.0, chegada
    for (p, _, _, _), voos in zip(feitos, _voos_de(feitos, fac, voos0)):
        for pt in p.pts:
            if ant is not None:
                t = trecho(ant[0], ant[1], pt[0], pt[1], fac, voos)
                if t is None:
                    t = travessia(ant[0], ant[1], pt[0], pt[1], fac, voos)
                tot += IDA if t is None else t     # sem barco que ligue (a ilha de Zephras): uma ida, não 0
            ant = pt
    return tot


class Perfil:
    """Um raça × classe na entrada de um guia: o estado dele ali (`foto`), de onde chega (`chegada`, o último ponto
    do guia de antes na cadeia, ou onde a raça nasce) e o que fez no guia (`feitos`)."""
    __slots__ = ("nome", "fac", "raca", "classe", "foto", "feitos", "chegada")

    def __init__(s, nome, fac, raca, classe, foto, feitos, chegada=None):
        s.nome, s.fac, s.raca, s.classe, s.foto, s.feitos, s.chegada = nome, fac, raca, classe, foto, feitos, chegada

    def anda(s, passos):
        j = Jogador(s.fac, s.raca, s.classe, s.foto)
        feitos = anda(j, passos)
        return feitos, (rota(feitos, s.fac, s.foto[4], s.chegada), frozenset(t[0] for _, _, tur, _ in feitos for t in tur),
                        frozenset(a[0] for _, acc, _, _ in feitos for a in acc), j.baixo, j.preso,
                        len(ordem(feitos)), j.pico)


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


def atoa(feitos, fac, voos0):
    out, voos = [], _voos_de(feitos, fac, voos0)
    for k, (p, _, _, faz) in enumerate(feitos):
        if not p.so_ir or not p.pts or faz:       # o `goto` de explorar (escolta, descobrir) é objetivo da quest
            continue
        g = p.pts[-1][:2]
        a = next((pt[:2] for pp, _, _, _ in reversed(feitos[:k]) for pt in reversed(pp.pts)), None)
        b = next((pt[:2] for pp, _, _, _ in feitos[k + 1:] for pt in pp.pts), None)
        if a is None or b is None:
            continue
        dv = _desvio(a, g, b, fac, voos[k])
        if dv is not None and dv > IDA:
            out.append((p, dv))
    return out


def _combinacoes():
    """{facção: {raça: classes}}: as de POR_RACA e, depois delas, as que um `only` de um guia da facção cita
    juntas — o guia que atende a combinação é andado por ela."""
    raca = {v: k.upper() for k, v in RACA_TOKEN.items()}
    raca["Scourge"] = "SCOURGE"
    extra = defaultdict(set)
    for fac, _, passos, _ in GUIAS.values():
        for p in passos if fac in POR_RACA else ():
            toks = _tokens(p.cond)
            for r in (raca[t] for t in toks if t in raca):
                extra[fac, r] |= {t.upper() for t in toks if t in CLASSE_TOKEN} - set(POR_RACA[fac].get(r, ()))
    return {f: {r: tuple(POR_RACA[f].get(r, ())) + tuple(sorted(extra[f, r]))
                for r in list(rs) + sorted({r for ff, r in extra if ff == f} - set(rs))}
            for f, rs in POR_RACA.items()}


def _perfis(so_fac=None):
    """{guia: [Perfil]}: cada raça × classe (`_combinacoes`) pela cadeia `next` desde o guia inicial dela, que ela
    começa de onde nasce (`nasce`); o guia que nenhuma cadeia alcança, por todo raça × classe da facção, do `ding`
    da entrada dele (ou do começo da faixa)."""
    por_guia, vistos, combinacoes = defaultdict(list), set(), _combinacoes()
    for fac, racas in combinacoes.items():
        if so_fac and fac != so_fac:
            continue
        for raca, classes in racas.items():
            for classe in classes:
                j = Jogador(fac, raca, classe)
                k, cadeia, ult = inicio(raca, fac), set(), nasce(raca)
                while k and k in GUIAS and k not in cadeia:
                    cadeia.add(k)
                    foto = j.foto()
                    feitos = anda(j, GUIAS[k][2])
                    por_guia[k].append(Perfil("%s %s" % (raca.title(), classe.title()), fac, raca, classe, foto,
                                              feitos, ult))
                    ult = next((p.pts[-1][:2] for p, _, _, _ in reversed(feitos) if p.pts), ult)
                    k = GUIAS[k][1]
                vistos |= cadeia
    for k, (fac, _, passos, _) in sorted(GUIAS.items()):
        if k in vistos or (so_fac and fac and fac != so_fac):
            continue
        ding = next((p.ding for p in passos if p.ding), None) or int(re.search(r"\((\d+)", k).group(1))
        for f, racas in combinacoes.items():
            if fac and f != fac or so_fac and f != so_fac:
                continue
            for raca, classes in racas.items():
                for classe in classes:
                    j = Jogador(f, raca, classe, (frozenset(), frozenset(), ding, 0.0, frozenset(nos(f))))
                    foto = j.foto()
                    por_guia[k].append(Perfil("%s %s" % (raca.title(), classe.title()), f, raca, classe, foto,
                                              anda(j, passos)))
    return por_guia


def audita(so_fac=None, so_guia=None):
    """(achados, detalhe): achados[(tipo, guia, passo, quest)] = {perfis}."""
    achados = defaultdict(set)                   # (tipo, guia, passo, detalhe) -> perfis
    detalhe = {}
    lugares = defaultdict(dict)                  # ("PASSA", guia, passo, quest) -> {(onde, ponto): (desvio, ...)}
    por_guia = _perfis(so_fac)
    for k, lista in sorted(por_guia.items()):
        if so_guia and so_guia not in k:
            continue
        for pf in lista:
            for p, q, onde, m, dv, lg, e, ali in passa(pf.feitos, pf.fac, pf.foto[4], ja=pf.foto[0]):
                c = ("PASSA", k, p.i, q)
                achados[c].add(pf.nome)
                if (onde.i, m) not in lugares[c] or dv < lugares[c][(onde.i, m)][0]:
                    lugares[c][(onde.i, m)] = (dv, lg, e, ali)
            for p, q, depois in ordem(pf.feitos):
                c = ("ORDEM", k, p.i, q)
                achados[c].add(pf.nome)
                detalhe.setdefault(c, (depois.i,))
            for p, dv in atoa(pf.feitos, pf.fac, pf.foto[4]):
                c = ("ATOA", k, p.i, 0)
                achados[c].add(pf.nome)
                detalhe.setdefault(c, (dv,))
    # FICA: a entrega que não dá para antecipar a nenhum dos lugares por onde a rota passa sem fazer um perfil andar
    # mais, ou que um passo dela leva a rota lá; o porquê é o do lugar de menor desvio. PASSA: o que o gerador deixou
    for c in [c for c in achados if c[0] == "PASSA"]:
        _, k, i, q = c
        fica = None
        for (onde, m), (dv, lg, e, ali) in sorted(lugares[c].items(), key=lambda x: (x[1][0], x[0])):
            _, porque = plano(por_guia[k], GUIAS[k][2], i, q, onde, m, ali)
            if not porque:
                detalhe[c], fica = (onde, dv, lg, m, e), None
                break
            if not porque.startswith("!"):
                fica = fica or (onde, dv, porque)
            detalhe.setdefault(c, (onde, dv, lg, m, e))
        if fica:
            achados[("FICA",) + c[1:]] = achados.pop(c)
            detalhe[("FICA",) + c[1:]] = fica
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
    return achados, detalhe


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
    return len(p.turnins) == 1 and not p.faz and all(v in ("note", "talk", "click", "turnin") for v in verbos)


def _ids(t):
    """Os ids do argumento de completed()/haveq() no token ou na linha."""
    return {int(n) for g in re.findall(r"(?:completed|haveq)\(([\d, ]+)\)", t) for n in g.split(",") if n.strip()}


def _cita_linhas(p, q):
    """As linhas do passo citam a quest: o `##q` do accept/turnin (não o id do NPC, do objeto ou do item) ou o
    `|q q` de um objetivo."""
    return any(re.search(r"\|q %d\b" % q, ln) or re.match(r"\s*(?:accept|turnin) ", ln) and re.search(r"##%d\b" % q, ln)
               for ln in p.linhas)


def _cita(p, q):
    """O passo cita a quest: nas linhas (`_cita_linhas`) ou no argumento de completed()/haveq() do `only`."""
    return _cita_linhas(p, q) or q in _ids(p.cond or "")


def _passo(texto):
    p = Passo()
    p.texto = texto
    return p


def _so_aceite(p):
    verbos = [ln.split(" ", 1)[0] for ln in p.linhas]
    return bool(p.accepts) and all(v in ("note", "talk", "click", "accept") for v in verbos)


def _visita(passos, i, E):
    """Os índices da visita do passo `i`: os vizinhos seguidos a até HUB jardas de `E` — e, no meio, os sem ponto e
    os de uma classe ou raça (`only X`), que quem não os faz não anda — não o `only not X`, que quase todos
    andam. O de um estado de quest (`haveq`, `completed`,
    `level`) longe dali quebra a visita: quem o anda sai de lá."""
    def junto(k):
        toks = _tokens(passos[k].cond)
        return all(_perto(pt[0], E, HUB) for pt in passos[k].pts) or \
            any(t in PUBLICO for t in toks) and all(t.split()[-1] in PUBLICO for t in toks)
    a, b = i, i
    while a > 0 and junto(a - 1):
        a -= 1
    while b + 1 < len(passos) and junto(b + 1):
        b += 1
    perto = lambda k: passos[k].pts and all(_perto(pt[0], E, HUB) for pt in passos[k].pts)  # noqa: E731
    while a < i and not perto(a):                 # nas pontas, só o passo perto: o de classe ou sem ponto é do meio
        a += 1
    while b > i and not perto(b):
        b -= 1
    return list(range(a, b + 1))


def _na_hora(q):
    """A quest `q` é de escolta ou com tempo (a que o banco não tem, não)."""
    qq = Q.get(str(q))
    return bool(qq) and na_hora(qq)


def _janelas(passos):
    """[(a, u, quest, com tempo?)]: do aceite (passo `a`) da quest com tempo ou de escolta ao passo `u` que a entrega
    (ou, da escolta, que a faz). Ali não entra nada: ela falha se o jogador demora ou sai."""
    out = []
    for a, p in enumerate(passos):
        for t in p.accepts:
            qq = Q.get(str(t[0]))
            if not qq or not na_hora(qq):
                continue
            tempo = com_tempo(qq)
            u = next((u for u in range(a + 1, len(passos)) if any(x[0] == t[0] for x in passos[u].turnins) or
                      not tempo and (t[0] in passos[u].faz or any(t[0] in POR_NOTA.get(n, ()) for n in passos[u].notas))),
                     None)
            if u is not None:
                out.append((a, u, t[0], tempo))
    return out


def antecipa(passos, i, q, onde, m, fora=None, leva=True, grupo=False, fica=frozenset()):
    """(passos com a entrega `i` antes do ponto `m` do passo `onde` — partido em dois ali —, None, (início, tamanho)
    do bloco que entrou) ou (None, o porquê não dá, None). O porquê começa com "!" quando é uma falha do gerador, não
    uma razão para a entrega ficar.
    - `leva`: o aceite da seguinte no mesmo NPC, logo depois, vai junto.
    - `grupo`: vão junto os outros passos de só entregar ou só aceitar da mesma visita (o vilarejo), e a visita de
      depois some.
    - `fora` (uma classe ou raça): vai uma cópia com `not <fora>`, e a original fica para quem ela deixa de fora.
    - `fica`: os passos (pelo texto) que não vão junto, nem com a visita nem pela cadeia (`_nunca`)."""
    T = passos[i]
    if not _so_entrega(T):
        return None, "!o passo da entrega faz mais que entregar", None
    for a, u, qe, tempo in _janelas(passos):
        if a < onde <= u:
            return None, "é o caminho da %s %d (passos %d a %d)" % (
                "quest com tempo" if tempo else "escolta", qe, a, u), None
    E = T.pts[-1][0]
    V = _visita(passos, i, E)
    def carta(k):
        """O aceite do passo `k` é de quest pronta ao aceitar (levar uma carta) a alguém do mesmo vilarejo (até VOLTA
        jardas de quem a dá), entregue mais adiante: ir sozinho o faria sair de lá com ela pronta e voltar (The Missing
        Shipment, de Gazlowe a Dizzywig). [] se vai só (a carta para outra zona vai junto); [u] se vai com a entrega
        dela, o passo `u` de só entregar (Guile of the Raptor, de Gor'mul a Tor'gan); None se fica."""
        out, ali = [], passos[k].pts[-1][0] if passos[k].pts else E
        for a, _, _ in passos[k].accepts:
            if _na_hora(a):     # o aceite de quest com tempo ou escolta fica onde está
                return None
            u = next((u for u in range(k + 1, len(passos)) if any(t[0] == a for t in passos[u].turnins)), None)
            if u is None or not passos[u].pts or not _perto(passos[u].pts[-1][0], ali, VOLTA) or \
                    any(a in passos[x].faz or any(a in POR_NOTA.get(n, ()) for n in passos[x].notas)
                        for x in range(k + 1, u)):
                continue
            if not _so_entrega(passos[u]):
                return None
            out.append(u)
        return out

    def vai(k):
        return carta(k) is not None
    if grupo and not fora:
        mover = [k for k in V if k == i or k > onde and _da_visita(passos[k], E) and vai(k) and
                 "\n".join(passos[k].texto) not in fica]
    else:                                         # a seguinte no mesmo NPC, se só pede a entrega
        pode, n = set(_tokens(T.cond)) | {"completed(%d)" % q}, i + 1
        while leva and n < len(passos) and _so_aceite(passos[n]) and vai(n) and passos[n].pts and \
                _perto(passos[n].pts[0][0], E) and set(_tokens(passos[n].cond)) <= pode:
            n += 1
        mover = list(range(i, n))
    # a seguinte da cadeia, aceita mais adiante no mesmo lugar (Discover Rolf's Fate, no corpo de Find the Lost
    # Guards): vai junto, ou a entrega fica — senão o jogador entrega, sai e volta ali só para aceitá-la. Vale para
    # cada entrega que vai, a carta também (Gazlowe → Dizzywig → Gazlowe)
    def pede(pu):
        out = {int(n) for g in re.findall(r"completed\(([\d, ]+)\)", pu.cond) for n in g.split(",") if n.strip()}
        for a, _, _ in pu.accepts:
            qa = Q.get(str(a)) or {}
            out |= set(qa.get("preSingle") or ()) | set(qa.get("preGroup") or ())
        return out
    mover, vistos = set(mover), set()
    while True:
        novos = {u for k in mover if k != i for u in (carta(k) or [])} - mover
        for k in sorted(mover - vistos):
            vistos.add(k)
            pk = passos[k]
            if not pk.turnins or not pk.pts:
                continue
            for u in range(k + 1, len(passos)):
                pu = passos[u]
                if u in mover or \
                        not (_so_aceite(pu) and pu.pts and all(_perto(pt[0], pk.pts[-1][0], HUB) for pt in pu.pts)):
                    continue
                if not pede(pu) & {t[0] for t in pk.turnins} or \
                        any(_na_hora(a) for a, _, _ in pu.accepts):
                    continue                      # (a escolta e a com tempo se aceitam por último, de propósito)
                if fora or "\n".join(pu.texto) in fica or not vai(u):
                    return None, "o passo %d, a seguinte dela no mesmo lugar, fica e leva a rota lá de qualquer jeito" \
                        % u, None
                novos.add(u)
        if not novos:
            break
        mover |= novos
    if fora and len(mover) > 1 and any(carta(k) for k in mover):   # a cópia não leva a entrega de outra quest
        return None, "a seguinte, pronta ao aceitar, se entrega ali do lado", None
    mover = sorted(mover)
    ms = set(mover)
    for k in mover:                               # um passo que vai e pede uma entrega que fica entre lá e aqui (o
        precisa = {int(n) for g in re.findall(r"completed\(([\d, ]+)\)", passos[k].cond)   # aceite da seguinte)
                   for n in g.split(",") if n.strip()}
        for a, _, _ in passos[k].accepts:
            qa = Q.get(str(a)) or {}
            precisa |= set(qa.get("preSingle") or ()) | set(qa.get("preGroup") or ())
        d = next((x for x in range(onde, k) if x not in ms and any(t[0] in precisa for t in passos[x].turnins)), None)
        if d is not None:
            return None, "o passo %d pede a entrega do passo %d, que fica entre lá e aqui" % (k, d), None
    for k in mover:                               # um passo entre lá e aqui que depende de uma entrega que vai
        for qq, _, _ in passos[k].turnins:
            d = next((x for x in range(onde, k) if x not in ms and _cita(passos[x], qq) and
                      not _outra_vez(passos[x], qq)), None)
            if d is not None:
                return None, "o passo %d, entre lá e aqui, depende %s" % (
                    d, "dela" if qq == q else "de %d, que iria junto" % qq), None
    movidos = [passos[k] for k in mover]
    # a cópia de depois, para quem via menos que a original, sobra quando ela muda de lugar
    sobra = lambda p: not fora and any(p.linhas == t.linhas and set(_tokens(p.cond)) >= set(_tokens(t.cond))  # noqa: E731
                                       for t in movidos)
    entregues = {qq for t in movidos for qq, _, _ in t.turnins}
    for k in V:                                   # a visita fica por um passo dela que não vai junto
        if k > i and k not in ms and not sobra(passos[k]) and any(_cita(passos[k], qq) for qq in entregues):
            return None, "o passo %d dela, no mesmo lugar, leva a rota lá de qualquer jeito" % k, None
    if fora:                                      # a cópia; a original e a seguinte ficam onde estão
        movidos = [_passo(["only " + " ".join(filter(None, [p.cond, "not " + fora]))] +
                          [ln for ln in p.texto if not ln.startswith("only ")]) for p in movidos]
        resto = passos[onde:]
    else:
        resto = [p for x, p in enumerate(passos[onde:], onde) if x not in ms and not sobra(p)]
    if m == 0:
        return passos[:onde] + movidos + resto, None, (onde, len(movidos))
    b = passos[onde]
    if b.accepts or b.turnins:
        return None, "!o passo %d tem accept/turnin e não se parte" % onde, None
    only = [ln for ln in b.texto if ln.startswith("only ")]
    linhas = [ln for ln in b.texto if not ln.startswith("only ")]
    corte = [n for n, ln in enumerate(linhas) if _ponto(ln)][m]      # os pontos do passo são os das linhas
    while linhas[corte - 1].split(" ", 1)[0] in ("talk", "click") and not _ponto(linhas[corte - 1]):
        corte -= 1                                # o `talk` do NPC vai com a linha do ponto dele, logo abaixo
    notas = [ln for ln in linhas[:corte] if ln.startswith("note ")]
    return passos[:onde] + [_passo(only + linhas[:corte])] + movidos + [_passo(only + notas + linhas[corte:])] + \
        [p for p in resto if p is not b], None, (onde + 1, len(movidos))


RACA_TOKEN = {"Human": "Human", "Dwarf": "Dwarf", "Nightelf": "NightElf", "Gnome": "Gnome", "Orc": "Orc",
              "Scourge": "Undead", "Tauren": "Tauren", "Troll": "Troll", "Skyborne": "Skyborne"}


CLASSE_TOKEN = {c.title() for c in CLASSES}
PUBLICO = CLASSE_TOKEN | set(RACA_TOKEN.values())


def _compat(a, b):
    """Algum jogador vê os dois `only`: nenhum exclui pela classe ou raça quem o outro pede."""
    def lados(cond):
        toks = _tokens(cond)
        return {t for t in toks if t in PUBLICO}, {t[4:] for t in toks if t.startswith("not ") and t[4:] in PUBLICO}
    (pa, na), (pb, nb) = lados(a), lados(b)
    if pa & nb or pb & na:
        return False
    return all(not (pa & g and pb & g) or pa & g == pb & g for g in (CLASSE_TOKEN, PUBLICO - CLASSE_TOKEN))


RACA_BIT = {"HUMAN": 1, "ORC": 2, "DWARF": 4, "NIGHTELF": 8, "SCOURGE": 16, "TAUREN": 32, "GNOME": 64, "TROLL": 128,
            ("SKYBORNE", "Alliance"): 1 << 32, ("SKYBORNE", "Horde"): 1 << 33}   # a Skyborne é uma raça por facção
CLASSE_BIT = {"WARRIOR": 1, "PALADIN": 2, "HUNTER": 4, "ROGUE": 8, "PRIEST": 16, "SHAMAN": 64, "MAGE": 128,
              "WARLOCK": 256, "DRUID": 1024}


def _pode(pf, q):
    """A raça e a classe de `pf` podem pegar a quest `q` (as máscaras do banco; 0 ou sem ela: todas)."""
    qq = Q.get(str(q)) or {}
    raca = RACA_BIT.get(pf.raca) or RACA_BIT.get((pf.raca, pf.fac), 0)
    return all(not qq.get(k) or qq[k] & b for k, b in (("races", raca), ("classes", CLASSE_BIT.get(pf.classe, 0))))


def _quem_anda(pf, c):
    """`pf` pode cumprir o `only c` fora da simulação: a classe e a raça dele, e as quests que `c` pede ter ou ter
    feito ele pode pegar (o `level` vale para todos: a simulação só conta o XP das quests, e o jogador vai à frente)."""
    j = Jogador(pf.fac, pf.raca, pf.classe)
    for t in _tokens(c):
        if t.split()[-1] in PUBLICO and not j.token(t):
            return False
        m = re.match(r"^(completed|haveq)\(([^)]*)\)$", t)
        if m and not any(_pode(pf, int(x)) for x in re.findall(r"\d+", m.group(2))):
            return False
    return True


def _trecho_mudado(passos, novo):
    """[a, b): o trecho de `passos` que `novo` muda (o começo e o fim iguais, pelo texto, ficam de fora)."""
    n = min(len(passos), len(novo))
    a = next((k for k in range(n) if passos[k].texto != novo[k].texto), n)
    z = next((k for k in range(n - a) if passos[-1 - k].texto != novo[-1 - k].texto), n - a)
    return a, len(passos) - z


def _rota_de(pf, passos, anda_):
    """A `rota` de `pf` (com os voos que ele conhece, desde a chegada) pelos passos de `passos` que `anda_` diz."""
    return rota([(p, [], [], []) for p in passos if anda_(p)], pf.fac, pf.foto[4], pf.chegada)


def _antes(passos0, andou0):
    """f(pf, c): a rota, no guia antes da passada final (`passos0`, que cada perfil anda como `andou0` diz), de quem
    anda os passos de `pf` e os do `only c`; infinita se nenhum passo de lá tem essa condição."""
    meus, memo = {k: {id(p) for p, _, _, _ in fs} for k, (fs, _) in andou0.items()}, {}

    def f(pf, c):
        k = (pf.fac, pf.nome, c)
        if k not in memo:
            m = meus[pf.fac, pf.nome]
            memo[k] = _rota_de(pf, passos0, lambda p: id(p) in m or p.cond == c) \
                if any(p.cond == c for p in passos0) else float("inf")
        return memo[k]
    return f


def outro_estado(perfis, passos, novo, andou, feitos, pre=None):
    """O passo com `only` que nenhum perfil simulado anda (quem fez a 713 fora do guia, em Badlands; o `level>=20` a
    que o jogador chega antes da simulação, que só conta o XP das quests) é andado por quem o cumpre (`_quem_anda`):
    os passos do perfil e os dele. Os que ficam no trecho que muda, ou entre ele e o passo de antes e o de depois que
    todo perfil anda (o vizinho de quem o anda), não podem deixar essa rota — com os voos, desde a chegada, como a dos
    perfis — mais de DESVIO jd mais longa que no guia de agora nem, com `pre` (`_antes`), que no de antes da passada
    final. `andou`/`feitos`: o que cada perfil anda em `passos`/`novo`. (o perfil, o porquê) ou None."""
    if not perfis:
        return None
    meus = [{id(p) for p, _, _, _ in andou[pf.fac, pf.nome][0]} for pf in perfis]
    todos, algum = set.intersection(*meus), set.union(*meus)
    a, b = _trecho_mudado(passos, novo)
    lo = next((k for k in range(a - 1, -1, -1) if passos[k].pts and id(passos[k]) in todos), 0)
    hi = next((k for k in range(b, len(passos)) if passos[k].pts and id(passos[k]) in todos), len(passos) - 1)
    conds = {p.cond for p in passos[lo:hi + 1] if p.cond and p.pts and id(p) not in algum}
    for c in sorted(conds):
        for pf, meus0, fs in zip(perfis, meus, feitos):
            if not _quem_anda(pf, c):
                continue
            meus1 = {id(p) for p, _, _, _ in fs}
            r0 = _rota_de(pf, passos, lambda p: id(p) in meus0 or p.cond == c)
            if pre is not None:
                r0 = min(r0, pre(pf, c))
            d = _rota_de(pf, novo, lambda p: id(p) in meus1 or p.cond == c) - r0
            if d > DESVIO:
                return pf, "o %s que anda o `only %s`, que a simulação não cobre, andaria %d jd a mais" % (pf.nome, c, d)
    return None


def plano(perfis, passos, i, q, onde, m, junto=False, base=None, pre=None):
    """(os passos com a entrega `i` antes do ponto `m` do passo `onde`, None) ou (None, o porquê ela fica). Vale a
    mudança que, andada por todo perfil do guia, não faz nenhum andar mais de TOLERA jardas (que o guia de agora e,
    com `base`, a rota dele antes da passada final: as mudanças somadas), perder uma entrega ou um aceite, pegar
    quest antes do nível ou do pré-requisito, entregar antes do objetivo ou parar numa entrega sem a quest — e
    encurta a rota de algum em GANHO, a não ser que a rota passe ali no NPC (`junto`). O passo que nenhum perfil anda (o de um
    estado de quest que a simulação não cobre) não fica longe dela, colado ao bloco (`fantasma`), nem alonga a rota
    de quem o anda (`outro_estado`, com `pre`: nem que no guia antes da passada).
    Primeiro com os outros passos de entregar e aceitar da mesma visita (o vilarejo inteiro); depois só ela. Se os
    que piorariam são todos de uma classe (ou de uma raça) que tem passo próprio entre lá e aqui, ou logo depois
    dela, vai uma cópia que os deixa de fora."""
    andou = {(pf.fac, pf.nome): pf.anda(passos) for pf in perfis}
    antes = {n: r for n, (_, r) in andou.items()}
    nunca = _nunca(passos, [fs for fs, _ in andou.values()])   # o de `level>=` que ninguém anda não vai junto
    T = passos[i]

    def fantasma(novo, bloco, feitos):
        """O vizinho do bloco que só quem não foi simulado anda (o `only` de outra quest de classe) não pode ficar
        a mais de DESVIO dela (a pé) — o desvio dele é o que a prova não vê —, ou do desvio de quem foi, se os dois
        vizinhos ficam a até VOLTA dos de quem foi (o mesmo caminho)."""
        andados = {p.i for fs in feitos for p, _, _, _ in fs}
        antes_, depois = range(bloco[0] - 1, -1, -1), range(bloco[0] + bloco[1], len(novo))
        viz = lambda ks, ok: next((k for k in ks if novo[k].pts and ok(k)), None)              # noqa: E731
        tc = next((novo[k].cond for k in range(bloco[0], bloco[0] + bloco[1])
                   if any(t[0] == q for t in novo[k].turnins)), T.cond)   # a cópia `not <fora>`, se é ela
        comum = lambda k: _compat(novo[k].cond, tc)                                           # noqa: E731
        a, b = viz(antes_, comum), viz(depois, comum)
        if a is None or b is None or (a in andados and b in andados):
            return None
        e = T.pts[-1][:2]
        dv = _desvio(novo[a].pts[-1][:2], e, novo[b].pts[0][:2], None, set())
        sa, sb = viz(antes_, andados.__contains__), viz(depois, andados.__contains__)
        ref = None
        if sa is not None and sb is not None and _perto(novo[a].pts[-1][0], novo[sa].pts[-1][0], VOLTA) and \
                _perto(novo[b].pts[0][0], novo[sb].pts[0][0], VOLTA):
            ref = _desvio(novo[sa].pts[-1][:2], e, novo[sb].pts[0][:2], None, set())
        if dv is None or dv > max(DESVIO, (ref or 0) + TOLERA):
            x = a if a not in andados else b
            n = next((n for n, p in enumerate(passos) if p.texto == novo[x].texto), None)
            return "o passo %s, que nenhum perfil simulado anda, ficaria a %s jd dela" % (
                "%d do guia novo" % x if n is None else n, "?" if dv is None else "%d" % dv)
        return None

    def testa(fora, leva, grupo):
        novo, porque, bloco = antecipa(passos, i, q, onde, m, fora, leva, grupo, nunca)
        if not novo:
            return None, porque, []
        novo, piores, ganho, feitos = le_corpo(_corpo(novo)), [], 0, []
        for pf in perfis:
            fs, (c1, t1, a1, b1, p1, o1, d1) = pf.anda(novo)
            (c0, t0, a0, b0, p0, o0, d0) = antes[pf.fac, pf.nome]
            feitos.append(fs)
            if (t1, a1) != (t0, a0):
                piores.append((pf, "deixaria de entregar ou de pegar uma quest"))
            elif b1 > b0:
                piores.append((pf, "pegaria uma quest antes do nível ou do pré-requisito"))
            elif o1 > o0:
                piores.append((pf, "entregaria uma quest antes de fazer o objetivo"))
            elif p1 > p0:
                piores.append((pf, "pararia numa entrega sem ter a quest"))
            elif d1 > max(d0, DIARIO):
                piores.append((pf, "teria %d quests no diário" % d1))
            elif c1 > min(c0, (base or {}).get((pf.fac, pf.nome), c0)) + TOLERA:
                piores.append((pf, "andaria %d jd a mais" % (c1 - min(c0, (base or {}).get((pf.fac, pf.nome), c0)))))
            ganho = max(ganho, c0 - c1)
        if piores:
            return None, None, piores
        dentro = range(bloco[0], bloco[0] + bloco[1])
        if not any(pp.i in dentro and any(t[0] == q for t in tur) for fs in feitos for pp, _, tur, _ in fs):
            return None, "ninguém a entregaria lá", []    # a cópia de uma cópia: não muda nada
        if ganho < GANHO and not junto:          # um passo de depois leva a rota lá de qualquer jeito
            return None, "a rota volta lá depois: ali ela encurta a de um perfil em %d jd no máximo" % ganho, []
        f = fantasma(novo, bloco, feitos)
        if f:
            return None, f, []
        o = outro_estado(perfis, passos, novo, andou, feitos, pre)     # o perfil vai em `piores`: a cópia sem ele
        return (None, o[1], [o]) if o else (novo, None, [])

    novo, _, _ = testa(None, True, True)
    if novo:
        return novo, None
    j = i + 1                                     # a janela: entre lá e aqui, e os passos só de uma classe ou raça
    while j < len(passos) and any(t in PUBLICO for t in _tokens(passos[j].cond)):   # logo depois dela (o ladino
        j += 1                                    # entrega Return to the Crossroads., na Barrens, indo a Ratchet)
    porque, janela = None, passos[max(onde - 1, 0):i] + passos[i + 1:j]
    for leva in (True, False):
        novo, motivo, piores = testa(None, leva, False)
        if novo:
            return novo, None
        classes = {pf.classe.title() for pf, _ in piores}
        racas = {RACA_TOKEN[pf.raca.title()] for pf, _ in piores}
        for fora in [c.pop() for c in (classes, racas) if len(c) == 1]:
            if any(fora in _tokens(p.cond) for p in janela):
                novo, _, _ = testa(fora, leva, False)
                if novo:
                    return novo, None
        porque = porque or motivo or "lá %s %s" % (piores[0][0].nome, piores[0][1])
    return None, porque


def voo_no_lugar(perfis, passos):
    """O passo `{fp}` sem `only` vai, entre o lugar dele, o começo do guia e os de antes de um passo cujo caminho passa
    a até DESVIO do mestre, ao primeiro onde cada perfil do guia anda até VOO_FOLGA acima do lugar de menor rota
    somada, cada um desde a chegada, encurte ou não (aprender o voo cedo vale; a conta não sabe: em Duskwood o
    jogador falava com Madame Eva, a 50 jd de Felicia Maline, 80 passos antes do voo). Nenhum perfil anda
    mais de TOLERA nem perde nada do que o `plano` prova, e o caminho que a simulação não cobre não alonga
    (`outro_estado`). Não entra entre o aceite e a entrega de quest com tempo nem no caminho da escolta. O roteador
    não sabe quem anda cada passo nem de onde o jogador chega: em Teldrassil 48-55 punha o voo depois de Daryn, entre
    ele e Troyas, que só quem fez a 2944 anda. (os passos, mudou?)."""
    fps = [k for k, p in enumerate(passos) if not p.cond and p.pts and any(n.startswith("{fp}") for n in p.notas)]
    if len(fps) != 1:
        return passos, False
    f = fps[0]
    F, resto = passos[f], passos[:f] + passos[f + 1:]
    E = F.pts[-1][:2]
    um = next((k for k, p in enumerate(resto) if p.pts), None)
    if um is None:
        return passos, False
    andou = {(pf.fac, pf.nome): pf.anda(passos) for pf in perfis}
    agora = [andou[pf.fac, pf.nome][1] for pf in perfis]
    janelas = _janelas(resto)
    lugares, ant = [(f, passos, agora)], None
    for k in range(um, len(resto) + 1):
        a = next((p.pts[-1][:2] for p in reversed(resto[:k]) if p.pts), None)
        b = next((p.pts[0][:2] for p in resto[k:] if p.pts), None)
        if k == f or (a, b) == ant or b is None or any(ja < k <= u for ja, u, _, _ in janelas):
            continue
        ant = (a, b)
        dv = 0 if a is None else _desvio(a, E, b, None, set())   # o começo, a simulação mede desde a chegada
        if dv is None or dv > DESVIO:
            continue
        novo = resto[:k] + [F] + resto[k:]
        anda1 = [pf.anda(novo) for pf in perfis]
        c = [r for _, r in anda1]
        if any(c1[1:3] != c0[1:3] or c1[3] > c0[3] or c1[4] > c0[4] or c1[5] > c0[5] or
               c1[6] > max(c0[6], DIARIO) or c1[0] > c0[0] + TOLERA for c0, c1 in zip(agora, c)):
            continue
        if outro_estado(perfis, passos, novo, andou, [fs for fs, _ in anda1]):
            continue
        lugares.append((k, novo, c))
    lugares.sort(key=lambda x: x[0])
    melhor = min(lugares, key=lambda x: sum(y[0] for y in x[2]))[2]
    k, novo, _ = next((x for x in lugares if all(y[0] <= m[0] + VOO_FOLGA for y, m in zip(x[2], melhor))),
                      (f, passos, agora))
    if k == f:
        return passos, False
    return le_corpo(_corpo(novo)), True


def _usa(p, q):
    """O passo usa a quest: cita (`_cita`) ou é o de explorar que a nota dela faz (`POR_NOTA`)."""
    return _cita(p, q) or any(q in POR_NOTA.get(n, ()) for n in p.notas if not (p.faz or p.accepts or p.turnins))


def _entrada(passos):
    """1 se o guia abre no `ding` da entrada (o nível de quem o guia supõe): nada vai para antes dele; senão 0."""
    return int(bool(passos) and bool(passos[0].ding) and not passos[0].pts)


def _so_pegar(p):
    """O passo só pega quests: fala com quem dá (ou junta o item que começa uma) e aceita."""
    verbos = [ln.split(" ", 1)[0] for ln in p.linhas]
    return bool(p.accepts) and not p.turnins and not p.faz and \
        all(v in ("note", "talk", "click", "accept", "collect") for v in verbos) and \
        all("|q " not in ln for ln in p.linhas)


def _tirar(andou, bloco, E):
    """O quanto tirar os passos de `bloco` (em `E`) poupa, somado, a quem os anda: o desvio entre os passos com ponto
    que cada um anda antes e depois deles (Barbecued Buzzard Wings, em Badlands, ficava ao lado de Martek, que só quem
    fez a 1106 anda; a ida de Lotwil a Rigglefuzz era dela). None se a algum falta o vizinho."""
    ids, tot = {id(p) for p in bloco}, 0.0
    for fs, _ in andou.values():
        ns = [n for n, (p, _, _, _) in enumerate(fs) if id(p) in ids]
        if not ns:
            continue
        a = next((p.pts[-1][:2] for p, _, _, _ in reversed(fs[:ns[0]]) if p.pts), None)
        b = next((p.pts[0][:2] for p, _, _, _ in fs[ns[-1] + 1:] if p.pts), None)
        d = _desvio(a, E, b, None, set()) if a and b else None
        if d is None:
            return None
        tot += d
    return tot


def _so_voo(p):
    """O passo só aprende o voo: o `{fp}` sem `only`, sem quest."""
    return not p.cond and bool(p.pts) and any(n.startswith("{fp}") for n in p.notas) and \
        not (p.accepts or p.turnins or p.faz)


def _nunca(passos, feitos):
    """Os passos (pelo texto) de `level>=` que nenhum perfil anda: a simulação não prova o nível deles, e mais cedo o
    jogador chega mais baixo — a passada não os leva para antes, nem junto de outro passo (a seguinte da cadeia que
    fica segura a entrega). O de texto igual ao de um passo que alguém anda não conta: o texto é a chave."""
    andados = {p.i for fs in feitos for p, _, _, _ in fs}
    anda = {"\n".join(p.texto) for p in passos if p.i in andados}
    return {"\n".join(p.texto) for p in passos
            if p.i not in andados and any(t.startswith("level>=") for t in _tokens(p.cond))} - anda


def _grupos(passos, fora=frozenset()):
    """[(i0, i1)]: dois ou mais passos seguidos que só pegam quest (`_so_pegar`) ou aprendem o voo (`_so_voo`), a até
    HUB do primeiro: a visita que mover um de cada vez não desfaz (Madame Eva e o voo de Darkshire, em Duskwood,
    entre Raven Hill e Sven's Camp). O passo de `fora` (`_nunca`) não entra: fica, e o grupo vai sem ele."""
    def membro(p):
        return (_so_pegar(p) or _so_voo(p)) and p.pts and "\n".join(p.texto) not in fora
    out, i = [], 0
    while i < len(passos):
        p = passos[i]
        if not membro(p):
            i += 1
            continue
        E, j = p.pts[-1][:2], i + 1
        while j < len(passos) and membro(passos[j]) and all(_perto(pt[0], E[0], HUB) for pt in passos[j].pts):
            j += 1
        if j - i >= 2:
            out.append((i, j))
        i = j
    return out


def _no_npc(feitos, qs):
    """As quests de `qs` que ficam prontas no vilarejo de quem as recebe (a rota passa a até PERTO dele antes de se
    afastar HUB) e cuja entrega vem só depois de a rota sair dali. A passagem mais adiante fica para as entregas
    (Lieutenant Paval Reethe, em Dustwallow: o crachá pego em Shady Rest, a entrega na ida a Theramore)."""
    out = set()
    for q in qs:
        pr = max((k for k, (_, acc, _, faz) in enumerate(feitos) if q in faz or any(a[0] == q for a in acc)),
                 default=None)
        kt = None if pr is None else next((k for k in range(pr + 1, len(feitos))
                                           if any(t[0] == q and t[2] for t in feitos[k][2])), None)
        if kt is None:
            continue
        e = next(t[2] for t in feitos[kt][2] if t[0] == q)
        pts = [(k, pt[0]) for k, (p, _, _, _) in enumerate(feitos[:kt]) for pt in p.pts]
        ini, ali = max((n for n, (k, _) in enumerate(pts) if k <= pr), default=0), False
        for _, x in pts[ini:]:
            d = dist(x, e[0])
            if d is None or d >= HUB:
                if ali:
                    out.add(q)
                break
            ali = ali or d <= PERTO
    return out


def _com_entrega(novo, k, n, qs, fica=frozenset()):
    """`novo` com a entrega de cada quest de `qs` logo depois do bloco de `n` passos que entrou em `k` (`antecipa`,
    com a seguinte no mesmo NPC; a visita vai sem os passos de `fica`, e a seguinte que é um deles segura a entrega),
    ou None se uma não vai."""
    for q in qs:
        kt = next((j for j in range(k + n, len(novo)) if any(t[0] == q for t in novo[j].turnins)), None)
        onde = next((j for j in range(k + n, len(novo)) if novo[j].pts), None)
        if kt is None or onde is None or onde >= kt:
            return None
        for leva in (True, False):
            novo2, _, _ = antecipa(novo, kt, q, onde, 0, None, leva, False, fica)
            if novo2:
                novo = le_corpo(_corpo(novo2))
                break
        else:
            return None
    return novo


def _lugar(perfis, passos, i0, i1, andou, agora, s0, base, pre, depois):
    """O melhor lugar para os passos [i0, i1) de `passos` (um aceite ou um grupo, `aceite_no_caminho`):
    (soma, passos novos, índice em que entram nos outros) ou None."""
    B = passos[i0:i1]
    E = B[0].pts[-1][:2]
    if any(_na_hora(a) for p in B for a, _, _ in p.accepts):
        return None
    resto = passos[:i0] + passos[i1:]
    ult = max((k for k, p in enumerate(resto) if p.pts), default=-1)
    if ult < i0:
        return None                               # o último ponto do guia: o próximo começa dele
    d0 = _tirar(andou, B, E)
    if d0 is not None and d0 < GANHO:
        return None                               # tirar dali não poupa a soma GANHO
    qs = [a for p in B for a, _, _ in p.accepts]
    precisa = set().union(*(_ids(p.cond or "") for p in B))   # o pré-requisito (ou o `completed()`) entregue antes
    exclui = set()                                # e a quest que exclui a dela (`exclusiveTo`), aceita antes
    for a in qs:
        qa = Q.get(str(a)) or {}
        precisa |= set(qa.get("preSingle") or ()) | set(qa.get("preGroup") or ())
        exclui |= set(qa.get("exclusiveTo") or ())
    fim = next((k for k in range(i0, len(resto)) if any(_usa(resto[k], q) for q in qs)), len(resto))
    if not depois or any(_so_voo(p) for p in B) or \
            any(q in p.faz and any(t[0] == q for t in p.turnins) for p in resto for q in qs):
        fim = i0                                  # o voo, cedo; e o objetivo só na nota da entrega não diz onde se
                                                  # faz: depois, o aceite podia passar dele (Blademaster's Bonfires,
                                                  # em Mount Hyjal, ia para depois de Dae'gun, onde estão as fogueiras)
    ali = {n: _no_npc(fs, qs) for n, (fs, _) in andou.items()}
    nunca = _nunca(passos, [fs for fs, _ in andou.values()])
    cedo = not any("\n".join(p.texto) in nunca for p in B)
    janelas, melhor, ant = _janelas(resto), None, None
    pubs = [[t for t in _tokens(p.cond) if t.split()[-1] in PUBLICO] for p in B]   # quem não é da classe/raça de
    anda_ = [any(all(Jogador(pf.fac, pf.raca, pf.classe).token(t) for t in pub) for pub in pubs)   # nenhum, não muda
             for pf in perfis]
    for k in range(_entrada(resto), min(fim, ult) + 1):
        if k == i0:
            ant = None                            # o lugar deles: o par de vizinhos de depois é outro
            continue
        if k < i0 and not cedo:
            continue                              # o de `level>=` que ninguém anda: não vai para antes
        a = next((p.pts[-1][:2] for p in reversed(resto[:k]) if p.pts), None)
        b = next((p.pts[0][:2] for p in resto[k:] if p.pts), None)
        if (a, b) == ant or b is None or any(ja < k <= u for ja, u, _, _ in janelas):
            continue
        ant = (a, b)
        dv = 0 if a is None else _desvio(a, E, b, None, set())
        if dv is None or dv > DESVIO:
            continue
        entre = resto[k:i0] if k < i0 else resto[i0:k]   # os que trocam de lado com os aceites
        if any(x[0] in exclui or set(qs) & set((Q.get(str(x[0])) or {}).get("exclusiveTo") or ())
               for p in entre for x in p.accepts):
            continue
        if k < i0 and (any(t[0] in precisa for p in entre for t in p.turnins) or
                       any(_cita(p, q) for p in entre for q in qs)):
            continue                              # e não muda nada que dependa deles: o jogo não a daria ali
        novo = resto[:k] + B + resto[k:]
        anda1 = [pf.anda(novo) if ok else andou[pf.fac, pf.nome] for pf, ok in zip(perfis, anda_)]
        soma = sum(r[0] for _, r in anda1)
        if s0 - soma < GANHO or melhor and soma >= melhor[0]:
            continue
        no_npc = set().union(*(_no_npc(fs, qs) - ali[pf.fac, pf.nome] for pf, (fs, _) in zip(perfis, anda1)))
        if no_npc:                                # pronta ao lado de quem a recebe: a entrega vem junto (Argent
            novo = _com_entrega(novo, k, len(B), sorted(no_npc), nunca)   # Dawn Commission, em Western
            if novo is None:                      # Plaguelands), ou fica (Threat From the Sea, em Swamp of Sorrows:
                continue                          # a entrega a Katar logo depois de Tok'Kar faria a soma subir)
            anda1 = [pf.anda(novo) for pf in perfis]
            soma = sum(r[0] for _, r in anda1)
            if s0 - soma < GANHO or melhor and soma >= melhor[0] or \
                    any(_no_npc(fs, qs) - ali[pf.fac, pf.nome] for pf, (fs, _) in zip(perfis, anda1)):
                continue
        c = [r for _, r in anda1]
        if any(c1[1:3] != c0[1:3] or c1[3] > c0[3] or c1[4] > c0[4] or c1[5] > c0[5] or
               c1[6] > max(c0[6], DIARIO) or c1[0] > base.get((pf.fac, pf.nome), c0[0]) + TOLERA
               for pf, c0, c1 in zip(perfis, agora, c)):
            continue
        if outro_estado(perfis, passos, novo, andou, [fs for fs, _ in anda1], pre):
            continue
        melhor = (soma, novo, k)
    return melhor


def aceite_no_caminho(perfis, passos, base, pre, depois=True):
    """O passo de só pegar quest (`_so_pegar`, num lugar só) vai ao lugar de menor rota somada dos perfis entre os por
    onde o caminho passa a até DESVIO de quem a dá, antes dele ou, com `depois`, depois, até o primeiro passo que usa a
    quest (`_usa`; só antes, se o objetivo dela está só na nota da entrega, que não diz onde ele se faz): Avenge My
    Village, na Barrens, era uma ida de Walton a Makaba e de lá a Regthar, e o jogador fala com Seereth, a 11 jd de
    Makaba, antes de ir aos Grimtotem. Depois dos passos, os grupos (`_grupos`), juntos (o voo, só para antes). Vale se
    a soma cai GANHO e, como no `plano`, nenhum perfil anda mais de TOLERA acima da rota de antes da passada (`base`: a
    passada pode desfazer o que um aceite levado antes deu a um perfil, se dá mais aos outros — Centaur Bracers, levada
    ao começo, ficou longe das braçadeiras depois de mudarem a ida à capital), perde uma entrega ou um aceite, pega a
    quest antes do nível (o do jogo ou mais de LV_ACIMA acima dele: a regra do roteador) ou do pré-requisito, entrega
    antes do objetivo, para numa entrega sem a quest ou passa de DIARIO quests, e o caminho que a simulação não cobre
    não alonga (`outro_estado`). Para antes, não passa da entrega de um pré-requisito (`preSingle`/`preGroup`, o
    `completed()` do `only`) nem de um passo que a cita (o `haveq` dela, que o jogo pularia); para nenhum lado, do
    aceite de uma quest que exclui a dela ou que ela exclui (`exclusiveTo`, que no banco nem sempre vem dos dois
    lados), do `ding` da entrada (quem chega abaixo dele não pega a quest de `only level>=`: Tanaris punha cinco antes
    do `ding 40`) nem do último ponto do guia (de onde o próximo começa). A quest com tempo ou de escolta fica, e nada
    entra no caminho de uma. Nem deixa a quest pronta ao lado de quem a recebe com a entrega na volta (`_no_npc`),
    nem leva para antes o passo de `level>=` que ninguém anda. Uma mudança de cada vez, em até três voltas pelo
    guia. (os passos, quantas mudanças)."""
    movidos = 0
    for _ in range(3):                            # as outras voltas: o que uma mudança abriu
        mudou, i, tentados = False, 0, set()
        andou = {(pf.fac, pf.nome): pf.anda(passos) for pf in perfis}
        agora = [andou[pf.fac, pf.nome][1] for pf in perfis]
        s0 = sum(c[0] for c in agora)
        while i < len(passos):
            S, i = passos[i], i + 1
            chave = "\n".join(S.texto)
            if not _so_pegar(S) or not S.pts or chave in tentados or \
                    any(not _perto(pt[0], S.pts[-1][0]) for pt in S.pts):
                continue
            tentados.add(chave)
            melhor = _lugar(perfis, passos, i - 1, i, andou, agora, s0, base, pre, depois)
            if melhor:
                passos, mudou, movidos = le_corpo(_corpo(melhor[1])), True, movidos + 1
                andou = {(pf.fac, pf.nome): pf.anda(passos) for pf in perfis}
                agora = [andou[pf.fac, pf.nome][1] for pf in perfis]
                s0 = sum(c[0] for c in agora)
                if melhor[2] > i - 1:
                    i -= 1                        # foi para depois: o passo seguinte está agora no índice i - 1
        while True:                               # os grupos: um de cada vez, até nenhum novo
            g = next(((i0, i1) for i0, i1 in _grupos(passos, _nunca(passos, [fs for fs, _ in andou.values()]))
                      if "\n\n".join("\n".join(p.texto) for p in passos[i0:i1]) not in tentados), None)
            if g is None:
                break
            tentados.add("\n\n".join("\n".join(p.texto) for p in passos[g[0]:g[1]]))
            melhor = _lugar(perfis, passos, g[0], g[1], andou, agora, s0, base, pre, depois)
            if melhor:
                passos, mudou, movidos = le_corpo(_corpo(melhor[1])), True, movidos + 1
                andou = {(pf.fac, pf.nome): pf.anda(passos) for pf in perfis}
                agora = [andou[pf.fac, pf.nome][1] for pf in perfis]
                s0 = sum(c[0] for c in agora)
        if not mudou:
            break
    return passos, movidos


def _voltas(perfis, passos, base, pre, dois_lados, limite):
    """Aceites e entregas, até as entregas pararem (duas voltas no mínimo, VOLTAS no máximo): um abre o outro (Luck
    Be With You, em Winterspring, depois da entrega de A Little Luck levada antes; The Bloodsail Buccaneers, em
    Stranglethorn, pronta no caminho depois de um aceite levado antes). Sem `dois_lados`, a primeira volta só leva
    aceites para antes. Devolve (passos, aceites levados, entregas movidas)."""
    aceites = movidas = 0
    for volta in range(VOLTAS):
        passos, n = aceite_no_caminho(perfis, passos, base, pre, dois_lados or volta > 0)
        aceites, m0, tentadas = aceites + n, movidas, set()
        for desvio in (DESVIO, IDA):
            for _ in range(limite):
                achou = {}                    # (onde, ponto, passo da entrega, quest) -> passa no NPC
                for pf in perfis:
                    for p, q, onde, m, _, _, _, ali in passa(pf.anda(passos)[0], pf.fac, pf.foto[4], desvio,
                                                             pf.foto[0]):
                        achou[(onde.i, m, p.i, q)] = ali or achou.get((onde.i, m, p.i, q), False)
                novo = None
                for onde, m, i, q in sorted(achou):
                    chave = (q, "\n".join(passos[i].texto), "\n".join(passos[onde].texto), m)
                    if chave in tentadas:
                        continue
                    tentadas.add(chave)
                    novo, _ = plano(perfis, passos, i, q, onde, m, achou[(onde, m, i, q)], base, pre)
                    if novo:
                        break
                if not novo:
                    break
                passos, tentadas = novo, set()   # o guia mudou: o que não dava antes pode dar agora
                movidas += 1
        if movidas == m0 and volta:
            break
    return passos, aceites, movidas


def polir(limite=400):
    """A passada final do gerador (#151): guia a guia, a entrega que a auditoria acha pronta no caminho (PASSA) vai
    para antes do ponto onde a rota passa, se o `plano` serve a todo perfil do guia — uma de cada vez, auditando de
    novo depois de cada uma. Depois, com a mesma prova, a que custa lá um desvio médio (até IDA) e poupa mais do que
    isso onde está. Antes, o voo (`voo_no_lugar`) e os aceites (`aceite_no_caminho`); os aceites e as entregas
    voltam, até VOLTAS vezes, enquanto as entregas mudam (um abre o outro). Devolve quantas entregas moveu
    (ou copiou); para sem escrever nada (`_mesma_cadeia`) se mudou como alguém chega a um guia."""
    carrega_guias()
    movidas, aceites, todos, novos = 0, 0, _perfis(), {}
    for k, perfis in sorted(todos.items()):
        passos = GUIAS[k][2]
        andou0 = {(pf.fac, pf.nome): pf.anda(passos) for pf in perfis}
        base = {n: r[0] for n, (_, r) in andou0.items()}    # a rota de cada um antes da passada
        pre = _antes(passos, andou0)
        passos, _ = voo_no_lugar(perfis, passos)
        # a passada é gulosa e a ordem pesa: a primeira volta só com aceites para antes ganha em Redridge (Messenger
        # to Stormwind ia para o fim e levava a entrega a uma ida só a Stormwind); com aceites para os dois lados, em
        # Azshara da Horda e noutros 15. Roda as duas e fica com a de menor soma (no empate, a primeira)
        melhor = None
        for dois_lados in (False, True):
            r = _voltas(perfis, passos, base, pre, dois_lados, limite)
            soma = sum(pf.anda(r[0])[1][0] for pf in perfis)
            if melhor is None or soma < melhor[0]:
                melhor = (soma,) + r
        passos, aceites, movidas = melhor[1], aceites + melhor[2], movidas + melhor[3]
        if passos is not GUIAS[k][2]:
            novos[k] = passos
    for k, passos in novos.items():               # a cadeia, antes de escrever: o guia que ela não prova fica
        GUIAS[k] = GUIAS[k][:2] + (passos,) + GUIAS[k][3:]
    _mesma_cadeia(todos, _perfis())
    for k, passos in sorted(novos.items()):
        _escreve(k, passos)
    carrega_guias()
    print("aceites levados para o caminho: %d" % aceites)
    return movidas


def _mesma_cadeia(antes, depois):
    """Cada guia prova as mudanças com quem chega a ele como o guia de antes o deixava. A passada não refaz a
    cadeia: se ela mudou o estado (quests, nível, voos) ou o ponto com que algum perfil chega a um guia — uma entrega
    que passou de um `ding`, o último passo de um guia —, a prova daquele guia não vale, e o gerador para."""
    def chave(pf):
        acc, feitas, base, xp, voos = pf.foto
        return acc, feitas, base, round(xp, 3), voos, pf.chegada
    for k in sorted(set(antes) | set(depois)):
        a = {(pf.fac, pf.nome): chave(pf) for pf in antes.get(k, ())}
        d = {(pf.fac, pf.nome): chave(pf) for pf in depois.get(k, ())}
        if a != d:
            n = sorted(x for x in set(a) | set(d) if a.get(x) != d.get(x))
            raise RuntimeError("a passada final mudou como %s chega(m) a %s: a prova do guia não vale" % (
                ", ".join("%s %s" % x for x in n[:3]), k))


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
