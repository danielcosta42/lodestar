"""Leitor do banco do cmangos classic-db (GPL-2.0, https://github.com/cmangos/classic-db): o dump
Full_DB/ClassicDB_*.sql(.gz) do jogo clássico 1.12. As rotas de profissão (#149, tools/gen_profs.py) tiram dele o
que o cliente não traz: quem ensina cada receita e com que skill, até que rank cada treinador vai, que fera se esfola
e que vendedor tem estoque limitado.

    from cmangos import tabelas
    t = tabelas("ClassicDB_1_12_1_z2815.sql.gz", ["npc_trainer", "creature_template"])
    t["npc_trainer"]   # [{"entry": "514", "spell": "2743", ...}, ...]
"""
import gzip
import re


def _valores(s, i):
    """As tuplas de um `INSERT ... VALUES (...),(...);` a partir de `i`: listas de texto (NULL -> None)."""
    n = len(s)
    linhas, campo, linha, dentro, aspas = [], [], [], False, False
    while i < n:
        c = s[i]
        if aspas:
            if c == "\\" and i + 1 < n:
                prox = s[i + 1]
                campo.append({"n": "\n", "t": "\t", "r": "\r", "0": "\0"}.get(prox, prox))
                i += 2
                continue
            if c == "'":
                if i + 1 < n and s[i + 1] == "'":
                    campo.append("'")
                    i += 2
                    continue
                aspas = False
            else:
                campo.append(c)
        elif c == "'":
            aspas = True
        elif c == "(" and not dentro:
            dentro, linha, campo = True, [], []
        elif c == "," and dentro:
            linha.append("".join(campo).strip())
            campo = []
        elif c == ")" and dentro:
            linha.append("".join(campo).strip())
            linhas.append([None if v == "NULL" else v for v in linha])
            dentro, campo = False, []
        elif c == ";" and not dentro:
            return linhas, i + 1
        elif dentro:
            campo.append(c)
        i += 1
    return linhas, i


def tabelas(caminho, nomes):
    abrir = gzip.open if caminho.endswith(".gz") else open
    with abrir(caminho, "rt", encoding="utf-8", errors="replace") as fh:
        s = fh.read()
    out = {}
    for nome in nomes:
        m = re.search(r"CREATE TABLE `%s` \((.*?)\n\) ENGINE" % re.escape(nome), s, re.S)
        if not m:
            raise SystemExit("tabela %s não está no dump" % nome)
        cols = re.findall(r"^\s*`(\w+)`", m.group(1), re.M)
        linhas = []
        for ins in re.finditer(r"INSERT INTO `%s` VALUES " % re.escape(nome), s):
            vs, _ = _valores(s, ins.end())
            for v in vs:
                if len(v) != len(cols):
                    raise SystemExit("%s: %d valores para %d colunas" % (nome, len(v), len(cols)))
                linhas.append(dict(zip(cols, v)))
        out[nome] = linhas
    return out


def _demo():
    vs, _ = _valores("(1,'a,b','it''s (x)',NULL),(2,'c\\'d','',3);", 0)
    assert vs == [["1", "a,b", "it's (x)", None], ["2", "c'd", "", "3"]], vs


_demo()
