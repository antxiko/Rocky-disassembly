#!/usr/bin/env python3
"""Todos los sonidos de Rocky, sacados ejecutando sus rutinas: lo que escriben en el PSG y en el clic del teclado, con el ciclo en
que lo hacen.

    golpe_a_rocky, golpe_al_rival    0x9451 y 0x9449: el clic
    melodia_del_rotulo               0x97D4: el clic
    pitidos_de_las_iniciales         0x01EA con el tono de cada letra (0x9C54): el clic
    campana                          0x9BD8, con sus dibujos por medio: el PSG
    murmullo, rugido                 0x02D8 y 0x02DF: ruido del PSG. El murmullo no acaba; el rugido dura lo que la cuenta (0x9B72)

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from maquina import CICLOS_CUADRO, RELOJ, Rocky  # noqa: E402


def nueva():
    g = Rocky()
    g.mem[:] = F.MEM
    g.mem[0x38] = 0xC9
    g.ranuras, g.pend, g.sp = 0xFF, True, 0xF000
    return g


def llama(g, d, **reg):
    """call d con esos registros, hasta que vuelve."""
    for r, v in reg.items():
        setattr(g, r, v)
    sp = g.sp
    g._push(0xFFF0)
    g.pc = d
    while g.pc != 0xFFF0:
        g.instruccion()
    assert g.sp == sp
    return g


def golpe(dibujo):
    """0x9436 con el dibujo ya puesto: se entra en 0x943F, detras de pintarlo."""
    g = nueva()
    llama(g, 0x943F, a=dibujo)
    return g


def pitidos(letras="ABCDEFGHIJKLMNOPQRSTUVWXYZ", hueco=0.12):
    g = nueva()
    for x in letras:
        a = ord(x)
        llama(g, 0x01EA, hl=((a & 3) << 8 | a) * 2, de=0x10)
        g.pasa(int(hueco * RELOJ))
    return g


def cuenta():
    """El rugido con la cuenta entera (0x9B72) y su silencio, que pide la lista de 0x0080 (0x9205)."""
    g = nueva()
    g.mem[0x0080] = 13
    for i in range(13):
        g.mem[0x0081 + 2 * i], g.mem[0x0082 + 2 * i] = i, 0
    return llama(g, 0x9B72, bc=1)


def murmullo(segundos=6):
    g = nueva()
    llama(g, 0x02D8)
    g.pasa(int(segundos * RELOJ))
    return g


def todos():
    return {"golpe_a_rocky": golpe(3), "golpe_al_rival": golpe(5), "melodia_del_rotulo": llama(nueva(), 0x97D4), "campana": llama(nueva(), 0x9BD8),
            "murmullo": murmullo(), "rugido": cuenta(), "pitidos_de_las_iniciales": pitidos()}


def onda(clic, psg, ciclos, cola=0.1):
    """El clic, como onda cuadrada muestreada con el tiempo exacto de cada cambio, y el PSG, por cuadros de 1/240 s."""
    import numpy as np
    import psg_sintesis as ps
    n = int((ciclos / RELOJ + cola) * ps.MUESTREO)
    o = np.zeros(n)
    if psg:
        hz = 240
        cuadros = [[] for _ in range(int((ciclos / RELOJ + cola) * hz) + 1)]
        for t, r, v in psg:
            cuadros[int(t / RELOJ * hz)].append((r, v))
        x = ps.sintetiza(cuadros, hz, {7: 0xB8}).astype(float) / 32767
        o[:len(x)] += x[:n]
    if clic:                                                           # integral exacta de la onda en cada muestra
        t = np.array([0] + [c for c, _b in clic] + [int(n / ps.MUESTREO * RELOJ) + 2], dtype=float) / RELOJ
        b = np.array([0] + [q for _c, q in clic], dtype=float)
        area = np.concatenate([[0], np.cumsum(b * np.diff(t))])
        m = np.interp(np.arange(n + 1) / ps.MUESTREO, t, area)
        k = np.diff(m) * ps.MUESTREO
        k -= np.convolve(k, np.ones(1323) / 1323, mode="same")
        o += k * 0.9
    return o


def a_mp3(o, ruta):
    import numpy as np
    import psg_sintesis as ps
    ps.a_mp3((o / (np.max(np.abs(o)) or 1) * 0.9 * 32767).astype(np.int16), ruta)


if __name__ == "__main__":
    d = sys.argv[1] if len(sys.argv) > 1 else "work/web/audio"
    os.makedirs(d, exist_ok=True)
    for n, g in todos().items():
        assert g.clic or g.psg, n
        o = onda(g.clic, g.psg, g.t)
        a_mp3(o, os.path.join(d, n + ".mp3"))
        s = g.clic[0][0] if g.clic else 0
        media = ""
        if g.clic and n != "pitidos_de_las_iniciales":
            u = [b - a for (a, _x), (b, _y) in zip(g.clic, g.clic[1:])]
            media = ", semiondas de %d a %d ciclos" % (min(u), max(u))
        print("%-26s %6.2f s, %5d cambios del clic, %3d escrituras en el PSG%s" % (n, g.t / RELOJ, len(g.clic), len(g.psg), media))
