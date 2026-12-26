#!/usr/bin/env python3
"""La memoria tal como queda despues de cargar la cinta, y donde esta cada cosa.

    MEM           64 KB: los graficos en 0x0300-0x8FFF, el juego en 0x9001-0xA1E5 y las rutinas en 0x0100-0x02FD
    G(a, n)       n bytes desde a
    fichero(n)    el contenido de un fichero de la cinta y su direccion de carga
    texto(a)      el texto de a, hasta su 0xFF
"""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import modulos  # noqa: E402

MOD = modulos.contenido()
MEM = bytearray(0x10000)
MEM[0x0100:0x02FE] = MOD["rutinas"][:0x1FE]
MEM[0xA1E6:0xA3E6] = MOD["rutinas"]                                    # donde las deja el BLOAD, y ahi siguen
MEM[0x0300:0x0300 + len(MOD["graf1"])] = MOD["graf1"]
MEM[0x497F:0x497F + len(MOD["graf2"])] = MOD["graf2"]
MEM[0x9000] = MOD["graf2"][0x9000 - 0x867F]                            # lo que deja alli el BLOAD de GRAF2: ASSEM empieza un byte despues
MEM[0x9001:0x9001 + len(MOD["juego"])] = MOD["juego"]

CENTRO, PUBLICO, RETRATOS, ROCKY = 0x2F01, 0x1401, 0x2401, 0x8D81
RIVALES = ("CIMBEL-LIN", "TED MATARE", "JANSEN SINO", "FIGHTER BULL")
TEXTOS = {0x986D: "TECLADO", 0x9894: "JOYSTICK", 0x98BD: "JUGAR", 0x9C9F: "INTRODUCE TUS INICIALES", 0x9CFA: "PREPARATE PARA LA SIGUIENTE",
          0x9D3B: "HAS VUELTO A VENCER   PREPARATE!", 0x9D86: "ENHORABUENA!!! LO CONSEGUISTE", 0x9DCB: "SIGUIENTE FASE",
          0x9ABA: "HAS PERDIDO", 0x976A: "YA ERES EL CAMPEON MUNDIAL"}


def G(a, n):
    return bytes(MEM[a:a + n])


def texto(a, mem=MEM):
    return bytes(mem[a:mem.index(0xFF, a) + 1])


def fichero(nombre):
    for _b, n, carga, _ej, mods in modulos.FICHEROS:
        if n.strip() == nombre:
            return carga, b"".join(MOD[m] for m in mods)
    raise KeyError(nombre)


def cargador_basic():
    with open(os.path.join(modulos.RAIZ, "src", "cargador.bas"), "rb") as f:
        return f.read()


def palabra(a):
    return struct.unpack_from("<H", MEM, a)[0]
