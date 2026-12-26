#!/usr/bin/env python3
"""Las pantallas de Rocky, dibujadas desde los bytes de la cinta.

Cada metodo de Pantalla hace lo mismo que la rutina del juego que cita y en su mismo orden: apunta en `log` cada byte que
escribe en la VRAM, y tests/test_juego.py lo compara con lo que escribe el propio juego en el emulador, byte a byte y en orden.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from vdp import PALETA  # noqa: E402

M = F.MEM
MSX = F.G(0x02C4, 8)                                                   # los ocho colores del Spectrum


def color_msx(at):                                                     # 0x0246
    return MSX[at & 7] << 4 | MSX[at >> 3 & 7]


class Pantalla:
    def __init__(self, mem=None):
        self.m = mem if mem is not None else bytearray(M)
        self.v = bytearray(0x4000)
        self.v[0x1800:0x1B00] = bytes(range(256)) * 3
        self.log = []
        self.fondo = 1                                                 # registro 7
        self.casilla, self.color, self.fuente = 0, 0, 0x0600

    def pon(self, a, b):
        self.log.append((a, b))
        self.v[a] = b

    def rellena(self, a, n, b):                                        # 0x01D9
        for i in range(n):
            self.pon(a + i, b)

    def casillas(self, a, b):                                          # 0x01CD y 0x941C
        for i in range(8):
            self.pon(a + i & 0x3FFF, b)

    def mapa(self, d, a, ancho, filas):
        """filas x 8 lineas de `ancho` bytes, seguidas en d (0x902D, 0x90D8, 0x9136, 0x9667)."""
        for f in range(filas):
            for y in range(8):
                for x in range(ancho):
                    self.pon(a + 256 * f + y + 8 * x, self.m[d])
                    d += 1

    def colores(self, d, a, n):                                        # 0x0230
        for i in range(n):
            self.casillas(a + 8 * i, color_msx(self.m[d + i]))

    # ------------------------------------------------------------ los textos
    def escribe(self, a):                                              # 0x0100
        inverso = 0
        while True:
            c = self.m[a]
            a += 1
            if c == 0xFF:
                return
            if c == 0x16:
                self.casilla = self.m[a] << 8 | (self.m[a + 1] << 3 & 0xFF)
                a += 2
            elif c == 0x10:
                self.color = MSX[self.m[a]] << 4 | self.color & 15
                a += 1
            elif c == 0x11:
                self.color = MSX[self.m[a]] | self.color & 0xF0
                a += 1
            elif c == 0x12:
                inverso = 0xFF if self.m[a] else inverso
                a += 1
            elif c >= 0x20:
                for i in range(8):
                    self.pon(self.casilla + i, self.m[self.fuente + 8 * c + i] ^ inverso)
                self.casillas(self.casilla | 0x2000, self.color)
                self.casilla += 8

    # ------------------------------------------------------------ las piezas del combate
    def borra(self):                                                   # 0x9BC1
        self.rellena(0x0000, 0x1800, 0)
        self.rellena(0x2000, 0x1800, 0xF1)

    def centro(self, n):                                               # 0x9109
        self.mapa(F.CENTRO + 0x480 * n, 0x0050, 12, 12)

    def publico(self, n):                                              # 0x9001 (0 y 1) y 0x9067 (2 y 3)
        self.mapa(F.PUBLICO + 0x400 * n, 0x0000 if n < 2 else 0x00B0, 10, 12)

    def rival(self, n):                                                # 0x90BD
        self.mapa(F.RETRATOS + 0x280 * n, 0x1000, 10, 8)

    def rocky(self):                                                   # 0x9093
        self.mapa(F.ROCKY, 0x10B0, 10, 8)

    def colores_combate(self):                                         # 0x9173
        self.rellena(0x2000, 0x800, 0x1F)
        self.colores(0x1201, 0x2800, 0x100)
        for f in range(8):
            self.colores(0x1301, 0x3000 + 256 * f, 0x20)

    def barra_jugador(self, e):                                        # 0x93A2
        a = 0x0D90
        for _ in range(e >> 3):
            self.casillas(a, 0xFF)
            a += 8
        p = a
        while a & 0xFF != 8:
            a += 8
            self.casillas(a, 0)
        if e & 7:
            self.casillas(p, 0xFF00 >> (e & 7) & 0xFF)

    def barra_rival(self, e):                                          # 0x93DE
        a = 0x0D68
        for _ in range(e >> 3):
            self.casillas(a, 0xFF)
            a -= 8
        p = a
        while a & 0xFF != 0xF8:
            self.casillas(a, 0)
            a -= 8
        if e & 7:
            self.casillas(p, (1 << (e & 7)) - 1)

    # ------------------------------------------------------------ los rotulos
    def creditos(self):                                                # 0x964F
        self.mapa(0x0300, 0x1400, 32, 4)
        self.colores(0x968C, 0x3400, 0x80)

    def rotulo_colores(self, d, a, lineas, ancho):                     # 0x9E7B
        for f in range(lineas >> 3):
            self.colores(d + ancho * f, (a | 0x2000) + 256 * f, ancho)

    def rotulo(self, d, a, lineas, ancho):                             # 0x9E4E
        for y in range(lineas):
            for x in range(ancho):
                self.pon(a + 256 * (y >> 3) + (y & 7) + 8 * x, self.m[d + ancho * y + x])

    # ------------------------------------------------------------ enteras
    def imagen(self, escala=1, recorte=None):
        return imagen(self.v, self.fondo, escala, recorte)

    def menu(self, joystick=False):
        self.m[0x986E], self.m[0x9895] = int(not joystick), int(joystick)
        self.fuente = 0x0600
        self.borra()
        self.centro(15)
        for a in (0x986D, 0x9894, 0x98BD):
            self.escribe(a)
        self.creditos()
        return self

    def combate(self, rival, energia=0x68, energia_rival=0x68, iniciales="AAA", publico=True):
        """Lo que pinta 0x9173 hasta el primer paso, con los boxeadores en guardia y el publico en su primer dibujo."""
        self.centro(0)
        self.colores_combate()
        self.rival(rival)
        self.rocky()
        self.barra_jugador(energia)
        self.barra_rival(energia_rival)
        self.m[0x9648:0x964B] = iniciales.encode()
        self.fuente = 0x9F00
        self.escribe(0x963F)
        self.fuente = 0x0600
        if publico:
            self.publico(0)
            self.publico(2)
        return self

    def logotipos(self, hasta=3):                                      # 0x9DF2
        for colores, dibujo, a, lineas, ancho in LOGOTIPOS[:hasta]:
            self.rotulo_colores(colores, a, lineas, ancho)
            self.rotulo(dibujo, a, lineas, ancho)
        return self


LOGOTIPOS = ((0x0AD1, 0x1111, 0x0968, 32, 6), (0x0A81, 0x0F01, 0x0858, 48, 11), (0x0A01, 0x0B01, 0x0740, 64, 16))


def carga():
    """La pantalla de carga (0x8800): el dibujo del fichero DIBU, en el orden del Spectrum."""
    _c, d = F.fichero("DIBU")
    tintas, papeles, px, at = d[0xAC:0xB4], d[0xB4:0xBC], d[0x100:0x1900], d[0x1900:0x1C00]
    p = Pantalla()
    for tercio in range(3):
        for n in range(256):
            for y in range(8):
                p.pon(tercio * 0x800 + 8 * n + y, px[tercio * 0x800 + 256 * y + n])
    for n in range(768):
        for y in range(8):
            p.pon(0x2000 + 8 * n + y, tintas[at[n] & 7] | papeles[at[n] >> 3 & 7])
    return p


def tela(v, fondo):
    """256 x 192 indices de color, con numpy: modo grafico 2 con las casillas en orden y sin sprites."""
    import numpy as np
    v = np.frombuffer(bytes(v), np.uint8)
    n = v[0x1800:0x1B00].astype(int) + np.repeat(np.arange(3) * 256, 256)
    dib = v[:0x1800].reshape(768, 8)[n]
    col = v[0x2000:0x3800].reshape(768, 8)[n]
    bits = np.unpackbits(dib[:, :, None], axis=2)
    t = np.where(bits, (col >> 4)[:, :, None], (col & 15)[:, :, None])
    t[t == 0] = fondo & 15
    return t.reshape(24, 32, 8, 8).transpose(0, 2, 1, 3).reshape(192, 256).astype(np.uint8)


def a_imagen(t, escala=1):
    from PIL import Image
    im = Image.fromarray(t, "P")
    pal = [x for c in PALETA for x in c]
    im.putpalette(pal + [0] * (768 - len(pal)))
    return im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im


def imagen(v, fondo, escala=1, recorte=None):
    t = tela(v, fondo)
    if recorte:
        x0, y0, x1, y1 = recorte
        t = t[y0:y1, x0:x1].copy()
    return a_imagen(t, escala)
