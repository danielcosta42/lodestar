"""mundo.py — a coordenada de mapa (% da zona) em jardas no mundo, pelo UiMapAssignment do cliente (#151).

`mundo(zona, x, y)` -> (continente, X, Y) ou None; `dist(a, b)` em jardas (None entre continentes). A Barrens tem
10133 × 6756 jardas: 1% do mapa é ~100 jardas de leste a oeste e ~68 de norte a sul — a distância em % mentia.

`trecho(a, za, b, zb, faccao)`: o custo de ir de `a` (na zona `za`) a `b`, em jardas de caminhada — a pé ou, se for
mais rápido, pelo melhor par de mestres de voo perto das pontas (os VOO_PERTO mais perto de cada uma) entre os
`voos` que o jogador conhece (None: todos os da rede do TravelData), mais a troca de zona e a entrada ou a saída de uma capital, que a reta não vê (o portão, o
elevador de Thunder Bluff, o de Undercity).
"""
import functools
import heapq
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))


def _retangulos():
    """uiMapID -> (continente, minX, minY, maxX, maxY): o retângulo de mundo do mapa inteiro da zona. A tabela é a
    do build pinado (`gen_travel.tabela`, que a baixa se faltar): sem ela, toda medida da rota sumiria calada."""
    import gen_travel                             # aqui: gen_travel importa o router, que importa este módulo
    out = {}
    for r in gen_travel.tabela("UiMapAssignment"):
        if (r["UiMin_0"], r["UiMin_1"], r["UiMax_0"], r["UiMax_1"]) != ("0", "0", "1", "1"):
            continue
        x0, y0, x1, y1 = (float(r["Region_%d" % i]) for i in (0, 1, 3, 4))
        m, area = int(r["UiMapID"]), (x1 - x0) * (y1 - y0)
        if m not in out or area > out[m][5]:
            out[m] = (int(r["MapID"]), x0, y0, x1, y1, area)
    if not out:
        raise RuntimeError("UiMapAssignment sem nenhum mapa de zona")
    return out


_RET, _UIMAP = {}, {}


def _carrega():
    _RET.update(_retangulos())
    zonas = json.load(open(os.path.join(HERE, "build", "forever", "zones.json"), encoding="utf-8"))
    for _, v in sorted(zonas.items(), key=lambda x: int(x[0])):
        if v.get("uiMapId") in _RET:
            _UIMAP.setdefault(v.get("name"), v["uiMapId"])


def mundo(zona, x, y):
    """(continente, X, Y) em jardas, ou None (zona sem mapa, coordenada negativa)."""
    if not _RET:
        _carrega()
    r = _RET.get(_UIMAP.get(zona))
    if not r or x < 0 or y < 0:
        return None
    c, x0, y0, x1, y1, _ = r
    return (c, x1 - y / 100.0 * (x1 - x0), y1 - x / 100.0 * (y1 - y0))


def dist(a, b):
    if not a or not b or a[0] != b[0]:
        return None
    return ((a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2) ** 0.5


ANDA, VOA = 7.0, 32.0          # jardas/s (TravelData: WALK_SPEED, FLIGHT_SPEED)
VOO_FATOR = 1.3                # a rota do grifo não é a reta
VOO_PARADA = 20                # s: falar com o mestre de voo, decolar, pousar
CIDADES = {"Orgrimmar", "Thunder Bluff", "Undercity", "Stormwind City", "Ironforge", "Darnassus"}
CIDADE = 200                   # jardas a pé: entrar ou sair de uma capital (portão, elevador)
FRONTEIRA = 200                # e passar de uma zona a outra (passo de serra, túnel de Timbermaw, Dun Algaz)
VOO_REDE = 5                   # nós ligados por voo, ao menos, para contar como rede
VOO_PERTO = 4                  # mestres mais perto de cada ponta entre os quais escolher o par: o mais perto de
                               # uma pode ficar do lado errado, e outro, um pouco mais longe, poupar a volta
_NOS = []                      # (id, ponto, facção, nome)


def _voos():
    """Os mestres de voo do TravelData que voam para a rede: o nó sem voo (o "Generic, World target") e o que só voa
    entre as torres de Eastern Plaguelands ficam de fora (componente com menos de VOO_REDE nós)."""
    src = open(os.path.join(HERE, "..", "TravelData.lua"), encoding="utf-8").read()
    liga, de = {}, None
    for ln in src[src.index("\tflights = {"):src.index("\tships = {")].splitlines():
        m = re.match(r"^\t\t\[(\d+)\] = \{", ln)
        if m:
            de = int(m.group(1))
            continue
        m = re.match(r"^\t\t\t\[(\d+)\] = \{", ln)
        if m and de is not None:
            liga.setdefault(de, set()).add(int(m.group(1)))
            liga.setdefault(int(m.group(1)), set()).add(de)
    rede, vistos = set(), set()
    for n in sorted(liga):
        if n in vistos:
            continue
        comp, pilha = set(), [n]
        while pilha:
            x = pilha.pop()
            if x not in comp:
                comp.add(x)
                pilha += liga[x] - comp
        vistos |= comp
        if len(comp) >= VOO_REDE:
            rede |= comp
    for m in re.finditer(r'\[(\d+)\] = \{ n = "([^"]*)", c = (\d+), x = (-?[\d.]+), y = (-?[\d.]+), f = "(\w+)"', src):
        if int(m.group(1)) in rede:
            _NOS.append((int(m.group(1)), (int(m.group(3)), float(m.group(4)), float(m.group(5))), m.group(6),
                         m.group(2)))
    if not _NOS:
        raise RuntimeError("TravelData.lua sem mestres de voo")


def nos(faccao=None):
    """{id: nome} dos mestres de voo que a facção usa."""
    if not _NOS:
        _voos()
    return {i: n for i, _, f, n in _NOS if not faccao or faccao[0] in f}


def no_de_voo(p, faccao, ate=300):
    """O id do mestre de voo da facção a até `ate` jardas do ponto, ou None."""
    d, i = _no(p, faccao)
    return i if d is not None and d <= ate else None


def _no(p, faccao, voos=None):
    if not _NOS:
        _voos()
    return min(((dist(p, pt), i) for i, pt, f, _ in _NOS if (not faccao or faccao[0] in f) and
                (voos is None or i in voos) and dist(p, pt) is not None), default=(None, None))


@functools.lru_cache(maxsize=1 << 17)
def _perto_de(p, faccao, voos):
    """[(jardas, id)] dos VOO_PERTO mestres de voo da facção (entre `voos`, um frozenset) mais perto do ponto."""
    if not _NOS:
        _voos()
    return heapq.nsmallest(VOO_PERTO, ((d, i) for i, pt, f, _ in _NOS if (not faccao or faccao[0] in f) and
                                       (voos is None or i in voos) for d in (dist(p, pt),) if d is not None))


@functools.lru_cache(maxsize=None)
def _voo(na, nb):
    """O voo de um mestre a outro, em jardas de caminhada (o tempo no grifo vezes a velocidade a pé)."""
    pa, pb = (next(pt for j, pt, _, _ in _NOS if j == n) for n in (na, nb))
    return (dist(pa, pb) * VOO_FATOR / VOA + VOO_PARADA) * ANDA


def trecho(a, za, b, zb, faccao=None, voos=None):
    """Jardas de caminhada de `a` a `b` (None entre continentes): a pé — mais FRONTEIRA se muda de zona e CIDADE por
    capital em que entra ou de que sai — ou de voo entre os mestres que o jogador conhece (`voos`, ids; None: todos),
    pelo melhor par dos que ficam perto das pontas, o que for mais rápido."""
    return _trecho(a, za, b, zb, faccao, voos if voos is None or isinstance(voos, frozenset) else frozenset(voos))


@functools.lru_cache(maxsize=1 << 20)      # a passada final mede o mesmo trecho a cada lugar que prova
def _trecho(a, za, b, zb, faccao, voos):
    d = dist(a, b)
    if d is None:
        return None
    if za != zb:
        d += FRONTEIRA + CIDADE * ((za in CIDADES) + (zb in CIDADES))
    voo = min((da + db + _voo(na, nb) for da, na in _perto_de(a, faccao, voos)
               for db, nb in _perto_de(b, faccao, voos) if na != nb), default=None)
    return d if voo is None else min(d, voo)


_CAIS = []                     # (cais de um lado, cais do outro, facção que embarca nos dois)


def _transportes():
    """Os pares de cais em continentes diferentes que um barco ou zepelim do TravelData liga."""
    src = open(os.path.join(HERE, "..", "TravelData.lua"), encoding="utf-8").read()
    for ln in src[src.index("\tships = {"):].splitlines():
        if not re.search(r'k = "(?:boat|zeppelin)"', ln):
            continue
        cais = [((int(c), float(x), float(y)), f) for c, x, y, f in
                re.findall(r'\{ c = (\d+), x = (-?[\d.]+), y = (-?[\d.]+), f = "(\w+)"', ln)]
        for a, fa in cais:
            for b, fb in cais:
                if a[0] != b[0]:
                    _CAIS.append((a, b, "".join(x for x in fa if x in fb)))
    if not _CAIS:
        raise RuntimeError("TravelData.lua sem barco nem zepelim entre continentes")


def travessia(a, za, b, zb, faccao=None, voos=None):
    """De `a` a `b` em continentes diferentes, em jardas de caminhada: até o cais de um barco ou zepelim que os liga e
    do cais do outro lado até `b`, pelo `trecho` (a viagem em si não conta: é a mesma por qualquer caminho). None se
    nenhum os liga."""
    if not _CAIS:
        _transportes()
    custos = [trecho(a, za, x, za, faccao, voos) + trecho(y, zb, b, zb, faccao, voos)
              for x, y, f in _CAIS if x[0] == a[0] and y[0] == b[0] and (not faccao or faccao[0] in f)]
    return min(custos, default=None)
