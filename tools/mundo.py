"""mundo.py — a coordenada de mapa (% da zona) em jardas no mundo, pelo UiMapAssignment do cliente (#151).

`mundo(zona, x, y)` -> (continente, X, Y) ou None; `dist(a, b)` em jardas (None entre continentes). A Barrens tem
10133 × 6756 jardas: 1% do mapa é ~100 jardas de leste a oeste e ~68 de norte a sul — a distância em % mentia.

`trecho(a, za, b, zb, faccao)`: o custo de ir de `a` (na zona `za`) a `b`, em jardas de caminhada — a pé ou, se for
mais rápido, pelo mestre de voo mais perto de cada ponta (os do TravelData, todos conhecidos), mais a entrada ou a
saída de uma capital, que a reta não vê (o portão, o elevador de Thunder Bluff, o de Undercity).
"""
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
CIDADE = 200                   # jardas: entrar ou sair de uma capital
_NOS = []


def _voos():
    src = open(os.path.join(HERE, "..", "TravelData.lua"), encoding="utf-8").read()
    for m in re.finditer(r'\[\d+\] = \{ n = "[^"]*", c = (\d+), x = (-?[\d.]+), y = (-?[\d.]+), f = "(\w+)"', src):
        _NOS.append(((int(m.group(1)), float(m.group(2)), float(m.group(3))), m.group(4)))
    if not _NOS:
        raise RuntimeError("TravelData.lua sem mestres de voo")


def _no(p, faccao):
    if not _NOS:
        _voos()
    return min(((dist(p, n), n) for n, f in _NOS if (not faccao or faccao[0] in f) and dist(p, n) is not None),
               default=(None, None))


def trecho(a, za, b, zb, faccao=None):
    """Jardas de caminhada de `a` a `b` (None entre continentes): a pé ou de voo, o que for mais rápido, mais
    CIDADE por capital em que se entra ou de que se sai."""
    d = dist(a, b)
    if d is None:
        return None
    (da, na), (db, nb) = _no(a, faccao), _no(b, faccao)
    if na and nb and na != nb:
        d = min(d, da + db + (dist(na, nb) * VOO_FATOR / VOA + VOO_PARADA) * ANDA)
    if za != zb:
        d += CIDADE * ((za in CIDADES) + (zb in CIDADES))
    return d
