#!/usr/bin/env python3
"""Los ficheros de la cinta, partidos en modulos: cada uno, con la direccion donde se ejecuta o se lee.

    modulos.py extrae    saca de rocky.tsx los bytes de cada modulo a work/<modulo>.raw
    modulos.py monta     con los modulos REENSAMBLADOS (work/monta/<modulo>.bin) vuelve a montar la cinta y la compara

GRAF1, GRAF2 y ASSEM no se usan donde los deja el BLOAD: GRAF1 y GRAF2 llevan pegada una rutina que baja lo de delante a las
paginas 0, 1 y 2, y el final de ASSEM se copia a 0x0100. Por eso cada uno son dos modulos.
"""
import hashlib
import json
import os
import struct
import subprocess
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WORK = os.path.join(RAIZ, "work")
CINTA = os.path.join(RAIZ, "rocky.tsx")
SHA = "576115ca183e37e086cbdc91f70f8447e40ace7fd8536dba4f313fa6219fe47a"

# fichero de la cinta: (bloque, nombre, carga, arranque, modulos que lo forman)
FICHEROS = [
    ("block07", "ROCKY ", 0xD896, 0xD896, ["cargador"]),
    ("block09", "CONF  ", 0x9000, 0x9000, ["conf"]),
    ("block11", "DIBU  ", 0x8800, 0x8800, ["dibu"]),
    ("block13", "GRAF1 ", 0x867F, 0xCD01, ["graf1", "mueve1"]),
    ("block15", "GRAF2 ", 0x867F, 0xCD01, ["graf2", "mueve2"]),
    ("block17", "ASSEM ", 0x9001, 0x9001, ["juego", "rutinas"]),
]
# modulo: (direccion de su primer byte, bytes, titulo)
MODS = {
    "cargador": (0xD896, 174, "el que carga los demas ficheros (ROCKY)"),
    "conf": (0x9000, 146, "busca la RAM de las paginas 0 y 1 (CONF)"),
    "dibu": (0x8800, 7170, "la pantalla de carga (DIBU)"),
    "graf1": (0x0300, 0x467F, "los graficos de 0x0300 a 0x497E (GRAF1)"),
    "mueve1": (0xCCFE, 30, "la copia de GRAF1 a su sitio (GRAF1)"),
    "graf2": (0x497F, 0x4681, "los graficos de 0x497F a 0x8FFF (GRAF2)"),
    "mueve2": (0xCD00, 28, "la copia de GRAF2 a su sitio (GRAF2)"),
    "juego": (0x9001, 0xA1E6 - 0x9001, "el juego (ASSEM)"),
    "rutinas": (0x0100, 0x200, "las rutinas de 0x0100 (final de ASSEM)"),
}


def lee(ruta):
    with open(ruta, "rb") as f:
        return f.read()


def contenido():
    """Los bytes de cada modulo, sacados de la cinta."""
    d = lee(CINTA)
    if hashlib.sha256(d).hexdigest() != SHA:
        raise SystemExit("rocky.tsx no es la cinta de este desensamblado (sha256 %s)" % SHA)
    os.makedirs(os.path.join(WORK, "cinta"), exist_ok=True)
    subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "tsx_parse.py"), CINTA, os.path.join(WORK, "cinta"), "--manifest"],
                   check=True, stdout=subprocess.DEVNULL)
    out = {}
    for bloque, nombre, carga, arranca, mods in FICHEROS:
        b = lee(os.path.join(WORK, "cinta", bloque + ".raw"))
        ini, fin, ej = struct.unpack("<HHH", b[:6])
        c = b[6:]
        assert (ini, ej, len(c)) == (carga, arranca, fin - ini + 1), nombre
        p = 0
        for m in mods:
            out[m] = c[p:p + MODS[m][1]]
            p += MODS[m][1]
        assert p == len(c), nombre
    return out


def monta(carpeta):
    """La cinta entera: los parametros de cada bloque salen de src/cinta.json; los datos, de los listados."""
    bas = lee(os.path.join(RAIZ, "src", "cargador.bas"))
    datos = [bytes([0xEA] * 10) + b"ROCKY ", bas + bytes([0x1A]) * (-len(bas) % 256)]
    for _b, nombre, carga, arranca, mods in FICHEROS:
        c = b"".join(lee(os.path.join(carpeta, m + ".bin")) for m in mods)
        datos.append(bytes([0xD0] * 10) + nombre.encode())
        datos.append(struct.pack("<HHH", carga, carga + len(c) - 1, arranca) + c)
    with open(os.path.join(RAIZ, "src", "cinta.json"), encoding="utf-8") as f:
        man = json.load(f)
    it = iter(datos)
    out = bytearray(b"ZXTape!\x1a" + bytes(man["version"]))
    for b in man["blocks"]:
        head = bytes.fromhex(b["head"])
        out.append(b["id"])
        if b["id"] == 0x4B:
            d = next(it)
            out += struct.pack("<I", len(head) + len(d)) + head + d
        else:
            out += head
    assert next(it, None) is None
    return bytes(out)


def main(orden):
    if orden == "extrae":
        for m, d in contenido().items():
            with open(os.path.join(WORK, m + ".raw"), "wb") as f:
                f.write(d)
        return 0
    if orden == "simbolos":                      # los nombres de `rutinas`, para que `juego` los ponga en sus call
        sale = []
        with open(os.path.join(RAIZ, "src", "rutinas.notes"), encoding="utf-8") as f:
            for ln in f:
                p = ln.split(None, 3)
                if p and p[0] == "L":
                    sale.append("%s: equ %s\n" % (p[2], p[1]))
        with open(os.path.join(WORK, "juego.sym"), "w", encoding="utf-8", newline="\n") as f:
            f.write("".join(sale))
        return 0
    if orden == "monta":
        t = monta(os.path.join(WORK, "monta"))
        o = lee(CINTA)
        print("  la cinta: %d bytes montados, %d en la original, sha256 %s: %s"
              % (len(t), len(o), hashlib.sha256(t).hexdigest(), "IDENTICAS" if t == o else "DISTINTAS"))
        return 0 if t == o else 1
    if orden in ("org", "tam"):
        print("0x%04X" % MODS[sys.argv[2]][orden == "tam"])
        return 0
    if orden == "titulo":
        print("ROCKY (Dinamic, 1985, MSX) - " + MODS[sys.argv[2]][2])
        return 0
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
