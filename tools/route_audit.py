#!/usr/bin/env python3
"""route_audit.py — a rota dos guias de leveling como o jogador a anda (#151).

Percorre a cadeia `next` de cada raça × classe a partir do guia inicial dela, avaliando o `only` como o
Guide.lua (raça, classe, `completed`/`haveq` pelo estado simulado, `level` pela XP das entregas e pelos `ding`),
pulando o passo que o jogo pularia (aceitar o que já pegou ou entregou, fazer ou entregar o que não tem) e mede,
em jardas (coordenadas de mundo do UiMapAssignment do cliente):

  PASSA  — quest pronta para entregar cuja entrega o guia adia com a rota passando por quem a recebe: entre dois
           pontos seguidos, parar lá custaria até DESVIO jardas a mais, e depois a rota se afasta de lá (VOLTA
           jardas, ao menos) antes de voltar para entregar. É o "passou pelo vilarejo e não mandou entregar".
  FICA   — a PASSA que não dá para antecipar, com o porquê: um perfil que a faz pagaria mais de DESVIO lá (ou
           ainda não a tem pronta), e eles não são todos de uma classe ou raça que uma cópia deixe de fora; é o
           caminho de uma quest com tempo ou de uma escolta; um passo dela no mesmo NPC leva a rota de volta lá.
  ORDEM  — entrega antes de um passo que ainda faz a quest.
  SEMNPC — accept/turnin sem `talk`/`click` (nem o item que começa a quest) no passo, com quem dá ou recebe no banco.
  LONGE  — `talk`/`click` de accept/turnin cujo NPC/objeto não nasce a até PERTO jardas do `|goto` do passo (ou
           nem nasce na zona: o NPC faltante).
  ATOA   — passo só de ir (ponto de voo, viagem; não o `goto` de explorar ou de escolta) que, para algum perfil, é
           uma ida e volta de mais de IDA jardas além do caminho direto entre o passo de antes e o de depois.

`polir()` é a passada final do generate_all: antecipa nos arquivos a PASSA que todo perfil pode fazer lá.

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
from mundo import dist, mundo  # noqa: E402
from router import BUILD, Router, com_tempo, esc, na_hora, nivel_por_xp, xp_quest  # noqa: E402

GUIDES = os.environ.get("GUIAS_DIR") or os.path.join(HERE, "..", "Guides", "Leveling")   # outro: comparar com a versão de antes
DESVIO = 300      # jardas a mais para parar no NPC de entrega entre dois pontos seguidos (~40 s correndo)
VOLTA = 400       # e o quanto a rota se afasta dele antes de voltar para entregar
PERTO = 60        # o NPC do passo nasce a até isto do `|goto`
IDA = 1500        # ida e volta só para um ponto (voo, viagem)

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
    m = GOTO.search(ln)
    return m and mundo(m.group(1), float(m.group(2)), float(m.group(3)))


def le_guia(path):
    src = open(path, encoding="utf-8").read()
    key = re.search(r'RegisterGuide\(\s*"([^"]+)"', src).group(1)
    fac = (re.search(r'faction\s*=\s*"(\w+)"', src) or [None, None])[1]
    nxt = re.search(r'next\s*=\s*"([^"]+)"', src)
    body = re.search(r'\}\s*,\s*\[\[(.*?)\]\]', src, re.S).group(1)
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
            cur.pts.append((pt, m.group(1), float(m.group(2)), float(m.group(3))))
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
    return key, fac, (nxt.group(1) if nxt else None), passos


GUIAS = {}


def carrega_guias():
    GUIAS.clear()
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


# --- o jogador ------------------------------------------------------------------------------------------------
class Jogador:
    def __init__(s, faccao, raca, classe):
        s.faccao, s.raca, s.classe = faccao, raca, classe
        s.acc, s.feitas = set(), set()
        s.base, s.xp = 1, 0.0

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
        palavras, toks, i = cond.split(), [], 0
        while i < len(palavras):
            w = palavras[i]
            if w == "not" and i + 1 < len(palavras):
                toks.append("not " + palavras[i + 1]); i += 2
            elif w == "level" and i + 2 < len(palavras) and palavras[i + 2].isdigit():
                toks.append("level" + palavras[i + 1] + palavras[i + 2]); i += 3
            else:
                toks.append(w); i += 1
        return all(s.token(t) for t in toks)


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
def passa(feitos):
    """PASSA: [(passo da entrega, quest, passo onde passou, qual ponto dele, desvio, afastou, onde entrega)]."""
    out = []
    pontos, qual = [], []                         # (posição em feitos, ponto); o índice do ponto no passo
    for k, (p, _, _, _) in enumerate(feitos):
        for m, pt in enumerate(p.pts):
            pontos.append((k, pt[0]))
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
            r = pronta[q]
            idx = [n for n, (kk, _) in enumerate(pontos) if r <= kk < k]
            if not idx:
                continue
            # o ponto onde o jogador está quando a quest fica pronta é o último do passo r (ou antes)
            ini = max(n for n, (kk, _) in enumerate(pontos) if kk <= r)
            fim = min(n for n, (kk, _) in enumerate(pontos) if kk >= k) if any(kk >= k for kk, _ in pontos) else None
            if fim is None:
                continue
            for n in range(ini, fim - 1):
                a, b = pontos[n][1], pontos[n + 1][1]
                da, db, dab = dist(a, e), dist(e, b), dist(a, b)
                if da is None or db is None:
                    continue
                desvio = da + db - dab
                if desvio > DESVIO:
                    continue
                longe = max((dist(pontos[m][1], e) or 0) for m in range(n + 1, fim))
                if longe >= VOLTA:
                    out.append((p, q, feitos[pontos[n + 1][0]][0], qual[n + 1], desvio, longe, e))
                break
    return out


def conflitos(perfis, q, e, onde, m):
    """Antecipar a entrega de `q` (em `e`) para antes do ponto `m` do passo `onde` serve a todo perfil que a faz
    dali em diante (neste passo ou noutro: a cópia de quem a original deixa de fora)? Os que pagariam mais de
    DESVIO jardas por ela ali — ou que nem a têm pronta ainda —, como [(perfil, o porquê)]; vazio se serve a
    todos. Um guia só tem uma ordem: o passo opcional de outra classe ou de outro estado de quest no caminho faz o
    desvio de um perfil caber e o de outro não."""
    chave, out = (onde, m), []
    for perfil, feitos in perfis:
        aqui = next((p.i for p, _, tur, _ in feitos if p.i >= onde and any(t[0] == q for t in tur)), None)
        if aqui is None:
            continue
        pronta = max((p.i for p, acc, _, faz in feitos if p.i < aqui and (q in faz or any(a[0] == q for a in acc))),
                     default=-1)
        if pronta >= onde:
            out.append((perfil, "ainda não a tem pronta"))
            continue
        seq = [((p.i, n), pt[0]) for p, _, _, _ in feitos for n, pt in enumerate(p.pts)]
        antes = [pt for k, pt in seq if k < chave]
        depois = [pt for k, pt in seq if chave <= k < (aqui, 0)]
        if not antes or not depois:
            continue                              # a ordem não muda para ele
        a, b = antes[-1], depois[0]
        da, db, dab = dist(a, e), dist(e, b), dist(a, b)
        if None in (da, db, dab):
            out.append((perfil, "a faria noutro continente"))
        elif da + db - dab > DESVIO:
            out.append((perfil, "pagaria %d jd de desvio" % (da + db - dab)))
    return out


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
                ds = [dist(pt, mundo(gm.group(1), s[0], s[1])) for s in sp if s and s[0] >= 0]
                ds = [d for d in ds if d is not None]
                if not ds or min(ds) > PERTO:
                    out.append((p, q, quem, min(ds) if ds else None))
    return out


def atoa(feitos):
    out = []
    for k, (p, _, _, faz) in enumerate(feitos):
        if not p.so_ir or not p.pts or faz:       # o `goto` de explorar (escolta, descobrir) é objetivo da quest
            continue
        g = p.pts[-1][0]
        a = next((pt[0] for pp, _, _, _ in reversed(feitos[:k]) for pt in reversed(pp.pts)), None)
        b = next((pt[0] for pp, _, _, _ in feitos[k + 1:] for pt in pp.pts), None)
        da, db, dab = dist(a, g), dist(g, b), dist(a, b)
        if None in (da, db, dab):
            continue
        if da + db - dab > IDA:
            out.append((p, da + db - dab))
    return out


def audita(so_fac=None, so_guia=None, perfis=False):
    """(achados, detalhe[, a rota de cada perfil por guia]): achados[(tipo, guia, passo, quest)] = {perfis}."""
    achados = defaultdict(set)                   # (tipo, guia, passo, detalhe) -> perfis
    detalhe = {}
    por_guia = defaultdict(list)                 # guia -> [(perfil, feitos)]
    for fac, racas in POR_RACA.items():
        if so_fac and fac != so_fac:
            continue
        for raca, classes in racas.items():
            for classe in classes:
                j = Jogador(fac, raca, classe)
                k, vistos = inicio(raca, fac), set()
                perfil = "%s %s" % (raca.title(), classe.title())
                while k and k in GUIAS and k not in vistos:
                    vistos.add(k)
                    _, nxt, passos, arq = GUIAS[k]
                    feitos = anda(j, passos)
                    if not so_guia or so_guia in k:
                        por_guia[k].append((perfil, feitos))
                        for p, q, onde, m, dv, lg, e in passa(feitos):
                            c = ("PASSA", k, p.i, q)
                            achados[c].add(perfil)
                            detalhe.setdefault(c, (onde.i, dv, lg, m, e))
                        for p, q, depois in ordem(feitos):
                            c = ("ORDEM", k, p.i, q)
                            achados[c].add(perfil)
                            detalhe.setdefault(c, (depois.i,))
                        for p, dv in atoa(feitos):
                            c = ("ATOA", k, p.i, 0)
                            achados[c].add(perfil)
                            detalhe.setdefault(c, (dv,))
                    k = nxt
    # FICA: a entrega que não dá para antecipar — nenhuma ordem do guia serve a todos os perfis, ou um passo dela
    # que não pode ir junto leva a rota de volta lá de qualquer jeito
    for c in [c for c in achados if c[0] == "PASSA"]:
        _, k, i, q = c
        onde, dv, lg, m, e = detalhe[c]
        _, porque = plano(por_guia[k], GUIAS[k][2], i, q, e, onde, m, achados[c])
        if porque and not porque.startswith("!"):
            achados[("FICA",) + c[1:]] = achados.pop(c)
            detalhe[("FICA",) + c[1:]] = (onde, dv, porque)
    for k, (fac, _, passos, _) in GUIAS.items():
        if (so_fac and fac != so_fac) or (so_guia and so_guia not in k):
            continue
        for p, q, chave in semnpc(passos):
            achados[("SEMNPC", k, p.i, q)].add("-")
            detalhe[("SEMNPC", k, p.i, q)] = (chave,)
        for p, q, quem, d in longe(passos):
            achados[("LONGE", k, p.i, q)].add("-")
            detalhe[("LONGE", k, p.i, q)] = (quem, d)
    return (achados, detalhe, por_guia) if perfis else (achados, detalhe)


# --- a passada final do gerador ----------------------------------------------------------------------------------
def _escreve(k, passos):
    """O corpo do guia `k` a partir dos passos, com a `rev` como o roteador a calcula."""
    path = GUIAS[k][3]
    src = open(path, encoding="utf-8").read()
    corpo = []
    for p in passos:
        corpo.append("step")
        corpo += ["  " + ln for ln in p.texto]
    corpo = "\n".join(corpo)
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


def antecipa(passos, i, q, onde, m, fora=None):
    """(passos com a entrega `i` antes do ponto `m` do passo `onde` — partido em dois ali —, None) ou (None, o
    porquê não dá). O porquê começa com "!" quando é uma falha do gerador, não uma razão para a entrega ficar.
    Com `fora` (uma classe ou raça), vai uma cópia com `not <fora>` e a original fica para quem ela deixa de fora."""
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
    perto = lambda p: p.pts and (dist(p.pts[0][0], E) or PERTO + 1) <= PERTO     # noqa: E731
    # a seguinte no mesmo NPC logo depois vai junto, se só pede a entrega (o `only` dela cabe no da entrega)
    pode = Router._tokens(T.cond) | {"completed(%d)" % q}
    n = i + 1
    while n < len(passos) and passos[n].accepts and not passos[n].turnins and not passos[n].faz and \
            perto(passos[n]) and Router._tokens(passos[n].cond) <= pode:
        n += 1
    T, fim = passos[i:n], n
    if fora:                                      # a cópia; a original e a seguinte ficam onde estão
        T = [_passo(["only " + " ".join(filter(None, [p.cond, "not " + fora]))] +
                    [ln for ln in p.texto if not ln.startswith("only ")]) for p in T]
        meio, depois = passos[onde:i], passos[i:]
    else:
        for k in range(fim, len(passos)):         # um passo dela lá depois ficaria sem a visita que levava até lá
            if _cita(passos[k], q) and perto(passos[k]):
                antes = next((p for p in reversed(passos[:k]) if p.pts and p not in T), None)
                if not antes or (dist(antes.pts[-1][0], passos[k].pts[0][0]) or PERTO + 1) > PERTO:
                    return None, "o passo %d dela, no mesmo NPC, leva a rota de volta lá de qualquer jeito" % k
        # a cópia de depois, para quem via menos que a original, sobra
        sobra = lambda p: any(p.linhas == t.linhas and Router._tokens(p.cond) >= Router._tokens(t.cond)  # noqa: E731
                              for t in T)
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


def plano(perfis, passos, i, q, e, onde, m, quem):
    """(os passos com a entrega antecipada, None) ou (None, o porquê ela fica). Se o desvio só não cabe para
    perfis de uma classe (ou de uma raça) que não é a de todos os que passam por lá (`quem`), a cópia os deixa de
    fora (`antecipa(fora=...)`)."""
    ruins = conflitos(perfis, q, e, onde, m)
    fora = None
    if ruins:
        classes = {p.split()[1] for p, _ in ruins}
        racas = {RACA_TOKEN[p.split()[0]] for p, _ in ruins}
        cands = ([classes.pop()] if len(classes) == 1 else []) + ([racas.pop()] if len(racas) == 1 else [])
        fora = next((t for t in cands if t not in Router._tokens(passos[i].cond) and
                     any(t not in (p.split()[1], RACA_TOKEN[p.split()[0]]) for p in quem)), None)
        if not fora:
            return None, "lá %s %s" % ruins[0]
    return antecipa(passos, i, q, onde, m, fora)


def polir(rodadas=40):
    """A passada final do gerador (#151): a entrega que a auditoria acha pronta no caminho (PASSA, não FICA: todo
    perfil que a faz paga até DESVIO jardas lá) vai para antes do ponto onde a rota passa. Uma por guia a
    cada rodada (os índices mudam); relê os guias e audita de novo até não sobrar nenhuma que dê para mover.
    Devolve quantas moveu."""
    movidas, tentadas = 0, set()
    for _ in range(rodadas):
        carrega_guias()
        achados, detalhe, por_guia_perfis = audita(perfis=True)
        por_guia = defaultdict(list)
        for c in achados:
            if c[0] == "PASSA":
                onde, _, _, m, e = detalhe[c]
                por_guia[c[1]].append((onde, m, c[2], c[3], e, achados[c]))
        mudou = False
        for k, itens in sorted(por_guia.items()):
            passos = GUIAS[k][2]
            for onde, m, i, q, e, quem in sorted(itens, key=lambda x: x[:4]):
                if (k, i, q) in tentadas:
                    continue
                tentadas.add((k, i, q))
                novo, _ = plano(por_guia_perfis[k], passos, i, q, e, onde, m, quem)
                if novo:
                    _escreve(k, novo)
                    movidas += 1
                    mudou = True
                    break
        if not mudou:
            break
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
