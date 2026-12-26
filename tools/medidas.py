#!/usr/bin/env python3
"""Lo que se afirma del combate, medido jugando desde las fotos de tools/partida.py. Deja work/medidas.json.

    golpes_0           el primer combate con la tecla 0 en lugar de la 1: cuantos entran (0x959E pide dos numeros al azar)
    lados              cuantas veces ataca el rival con cada brazo (el bit 0 de un byte del codigo, 0x952C)
    vuelta             el rival y el liston que tocan despues de ser campeon (0x996C no repone ni IX ni el liston)
"""
import json
import os
import pickle
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import partida as Q  # noqa: E402
from maquina import RELOJ  # noqa: E402


def lee(n):
    with open(os.path.join(Q.WORK, n), "rb") as f:
        return pickle.load(f)


def main():
    fotos, fin = lee("partida.pkl"), lee("finales.pkl")
    r = {}
    m = Q.Partida()
    m.vuelve(fotos[0])
    Q.boxea(m, golpe="0", tope_pasos=220)
    g = [x for x in m.pasos if x[8] in (5, 7)]
    r["golpes_0"] = dict(golpes=len(g), entran=sum(1 for x in g if x[8] == 5))
    r["lados"] = {}
    for k in (0, 4, 5):                                                # listones 0x81, 0x01 y 0xE1
        m = Q.Partida()
        m.vuelve(fotos[k])
        Q.boxea(m, tope_pasos=160)
        a = [x[6] for x in m.pasos if x[6] in (3, 4)]
        r["lados"]["0x%02X" % m.pasos[0][1]] = dict(pasos=len(m.pasos), segundos=round((m.pasos[-1][0] - m.pasos[0][0]) / RELOJ, 1),
                                                    golpe_3=a.count(3), golpe_4=a.count(4))
    m = Q.Partida()
    m.vuelve(fin[10, "fin"])
    m.corre((0x9219,))
    r["vuelta"] = dict(rival=m.mem[0x9CE7], liston="0x%02X" % m.mem[0x962E])
    print(json.dumps(r, indent=1))
    with open(os.path.join(Q.WORK, "medidas.json"), "w", encoding="utf-8", newline="\n") as s:
        json.dump(r, s, indent=1)


if __name__ == "__main__":
    main()
