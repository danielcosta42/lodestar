"""mundo.py — a coordenada de mapa (% da zona) em jardas no mundo, pelo UiMapAssignment do cliente (#151).

`mundo(zona, x, y)` -> (continente, X, Y) ou None; `dist(a, b)` em jardas (None entre continentes). A Barrens tem
10133 × 6756 jardas: 1% do mapa é ~100 jardas de leste a oeste e ~68 de norte a sul — a distância em % mentia.
"""
import csv
import glob
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))


def _retangulos():
    """uiMapID -> (continente, minX, minY, maxX, maxY): o retângulo de mundo do mapa inteiro da zona."""
    arqs = glob.glob(os.path.join(HERE, "build", "UiMapAssignment-*.csv"))
    out = {}
    if not arqs:
        return out
    for r in csv.DictReader(open(sorted(arqs)[-1], encoding="utf-8")):
        if (r["UiMin_0"], r["UiMin_1"], r["UiMax_0"], r["UiMax_1"]) != ("0", "0", "1", "1"):
            continue
        x0, y0, x1, y1 = (float(r["Region_%d" % i]) for i in (0, 1, 3, 4))
        m, area = int(r["UiMapID"]), (x1 - x0) * (y1 - y0)
        if m not in out or area > out[m][5]:
            out[m] = (int(r["MapID"]), x0, y0, x1, y1, area)
    return out


_RET = _retangulos()
_ZONAS = json.load(open(os.path.join(HERE, "build", "forever", "zones.json"), encoding="utf-8"))
_UIMAP = {}
for _a, _v in sorted(_ZONAS.items(), key=lambda x: int(x[0])):
    if _v.get("uiMapId") in _RET:
        _UIMAP.setdefault(_v.get("name"), _v["uiMapId"])


def mundo(zona, x, y):
    """(continente, X, Y) em jardas, ou None (zona sem mapa, coordenada negativa)."""
    r = _RET.get(_UIMAP.get(zona))
    if not r or x < 0 or y < 0:
        return None
    c, x0, y0, x1, y1, _ = r
    return (c, x1 - y / 100.0 * (x1 - x0), y1 - x / 100.0 * (y1 - y0))


def dist(a, b):
    if not a or not b or a[0] != b[0]:
        return None
    return ((a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2) ** 0.5
