#!/usr/bin/env python3
"""En que se diferencia la cinta de otro volcado de Rocky en .cas.  Uso: compara_a.py <otro.cas>

Con el volcado marcado [a] salen 28 bytes en GRAF1 y GRAF2 (las dos copias, que alli abren las ranuras ellas mismas) y 16 en ASSEM
(el menu dice KEMPSTON donde aqui dice JOYSTICK).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cinta  # noqa: E402
import formatos as F  # noqa: E402


def tramos(a, b):
    """[(posicion, bytes de a, bytes de b)] de cada tramo seguido distinto."""
    o, i = [], 0
    while i < len(a):
        if a[i] != b[i]:
            j = i
            while j < len(a) and a[j] != b[j]:
                j += 1
            o.append((i, a[i:j], b[i:j]))
            i = j
        i += 1
    return o


if __name__ == "__main__":
    with open(sys.argv[1], "rb") as f:
        otros = [x for x in cinta.ficheros(f.read()) if x["tipo"] == "binario"]
    for x in otros:
        carga, d = F.fichero(x["nombre"])
        assert carga == x["carga"] and len(d) == len(x["datos"])
        t = tramos(d, x["datos"])
        print("%-6s %d bytes distintos" % (x["nombre"], sum(len(u) for _p, u, _v in t)))
        for p, u, v in t:
            print("    0x%04X  esta: %-28s la otra: %-28s %s" % (carga + p, u.hex(" "), v.hex(" "), (u + b" / " + v).decode("ascii") if v.isalpha() else ""))
