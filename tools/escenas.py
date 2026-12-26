#!/usr/bin/env python3
"""Los GIF de Rocky: el juego jugado con las teclas y vuelto a dibujar desde la cinta.

El emulador da el ritmo (cuantos bytes ha escrito en la VRAM al acabar cada cuadro) y que rutinas de dibujo se llaman;
tools/pantallas.py dibuja lo mismo desde la cinta, y no se guarda nada si los bytes no son los mismos y en el mismo orden.

    escenas.py finales            juega otra vez los combates 1, 4 y 10 desde work/partida.pkl y guarda sus finales
    escenas.py todas CARPETA      hace los GIF (o solo menu, peleas o premios)
"""
import os
import pickle
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pantallas as P  # noqa: E402
from maquina import CICLOS_CUADRO, RELOJ  # noqa: E402
from partida import GOLPE, Partida, boxea, redibuja  # noqa: E402
from vdp import Gif  # noqa: E402

WORK = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "work")
FINALES = {1: 0x9ADD, 4: 0x9A62, 10: 0x9A81}
MITAD = (0, 0, 256, 112)                                               # el ring y las barras


def lee(n):
    with open(os.path.join(WORK, n), "rb") as f:
        return pickle.load(f)


class Escena:
    """Una partida que arranca en una foto, con la pantalla de partida ya dibujada desde la cinta."""

    def __init__(self, foto=None):
        self.m = Partida()
        self.t0 = 0
        if foto is None:
            self.m.corre((0x983A,), 10 ** 9)
            self.m.vuelve(self.m.foto())
            self.base = P.Pantalla()
            self.base.v[:] = P.carga().v
        else:
            self.m.vuelve(foto)
            self.base = self.parecida()
        v = self.m.vdp.vram
        assert self.base.v[:0x1800] == v[:0x1800] and self.base.v[0x2000:0x3800] == v[0x2000:0x3800], "la pantalla de partida no es igual"
        self.t0 = self.m.fin_cuadro

    def parecida(self):
        """El combate de la foto: rival, energias e iniciales de sus variables, y en cada sitio el dibujo que haya puesto."""
        m, v = self.m.mem, self.m.vdp.vram
        b = P.Pantalla().combate(m[0x9CE7], m[0x9630], m[0x9631], bytes(m[0x9648:0x964B]).decode(), publico=False)
        for pinta, zona in ((b.centro, range(21)), (b.publico, (0, 1)), (b.publico, (2, 3)), (b.barra_jugador, (1,)), (b.barra_rival, (1,))):
            for n in zona:
                b.log = []
                antes = bytes(b.v)
                pinta(n)
                if all(v[a] == x for a, x in dict(b.log).items()):
                    break
                b.v[:] = antes
        return b

    def cuadro(self, t):
        return max(0, (t - self.t0) // CICLOS_CUADRO + 1)

    def dibuja(self):
        p = redibuja(self.m, self.base.v, self.base.m)
        n = len(self.m.escrituras)                                     # la ultima rutina se puede quedar a medias
        assert p.log[:n] == self.m.escrituras and (not p.cortes or p.cortes[-1] <= n), "lo dibujado desde la cinta no es lo que escribe el juego"
        self.log = p.log[:n]
        return len(self.log)

    def gif(self, ruta, desde=None, hasta=None, cada=3, recorte=None, escala=1, tope=None):
        """El GIF entre dos ciclos. `cada` cuadros se mira la pantalla; `tope`, lo mas que dura quieta una imagen (s)."""
        cs = self.m.cuadros
        a = 0 if desde is None else self.cuadro(desde)
        b = len(cs) if hasta is None else min(len(cs), self.cuadro(hasta))
        v, k, g = bytearray(self.base.v), 0, Gif(1000.0 * CICLOS_CUADRO / RELOJ)
        ult = None
        for i in range(a, b, cada):
            n, r7 = cs[i]
            if ult is None or n != k or r7 != ult:
                for d, x in self.log[k:n]:
                    v[d] = x
                k, ult = n, r7
                im = P.imagen(v, r7, escala, recorte)
            g.pon(im, min(cada, b - i))
        g.guarda(ruta, tope and tope * 1000)
        print("%-34s %4d imagenes, %5.1f s, %d KB" % (os.path.basename(ruta), len(g), sum(g.durs) / 1000, os.path.getsize(ruta) // 1024), flush=True)


def finales():
    fotos = lee("partida.pkl")
    r = {}
    for n, fin in FINALES.items():
        m = Partida()
        m.vuelve(fotos[n - 1])
        m.ganchos[0x928B] = lambda g, n=n: r.__setitem__((n, "caida"), g.foto())
        q = boxea(m)
        assert q == fin, hex(q)
        r[n, "fin"] = m.foto()
        print("combate", n, "acaba en 0x%04X" % q, flush=True)
        m.vuelve(fotos[n - 1])
    with open(os.path.join(WORK, "finales.pkl"), "wb") as s:
        pickle.dump(r, s)


def menu(sal):
    e = Escena()                                                       # el titulo, el menu y las iniciales
    m = e.m
    m.corre((0x992A,))
    m.deja_pasar(1)
    for x in ("2", "1"):
        m.toca(x, luego=0.8)
    m.empieza("rky")
    m.deja_pasar(1.5)
    e.dibuja()
    n = next(c for c, q, _x in m.cuaderno if q == "centro")            # desde que el titulo empieza a salir
    a = next(i for i, (w, _r) in enumerate(m.cuadros) if w > n)
    e.gif(sal("menu_e_iniciales"), e.t0 + (a - 1) * CICLOS_CUADRO)


def peleas(sal):
    fotos = lee("partida.pkl")
    for k in range(4):                                                 # un trozo de cada combate de la primera fase
        e = Escena(fotos[k])
        boxea(e.m, tope_pasos=16)
        e.dibuja()
        e.gif(sal("combate_%d" % (k + 1)))

    e = Escena(fotos[0])                                               # golpe a golpe
    boxea(e.m, tope_pasos=34)
    boxea(e.m, golpe="0", tope_pasos=44)
    boxea(e.m, cubre=False, tope_pasos=24)
    e.dibuja()
    vistos, ini = {}, e.t0 + int(1.7 * RELOJ)
    for x in e.m.pasos:
        if x[0] > ini:                                                 # que quepa lo de antes
            vistos.setdefault(x[8], x[0])
    for r, n in ((3, "golpe_3_entra"), (4, "golpe_4_entra"), (5, "golpe_tecla_0_entra"), (6, "golpe_tecla_1_entra"), (7, "golpe_tecla_0_parado"),
                 (8, "golpe_tecla_1_parado"), (9, "golpe_3_parado"), (10, "golpe_4_parado")):
        if r in vistos:
            e.gif(sal(n), vistos[r] - int(0.7 * RELOJ), vistos[r] + int(0.45 * RELOJ), 2, MITAD)
        else:
            print("no ha salido", n)

    e = Escena(fotos[4])                                               # Rocky cae: la segunda fase, sin tocar nada
    m = e.m
    m.corre((0x928B,))
    t = m.t
    m.corre((0x9219,))
    m.deja_pasar(0.5)
    e.dibuja()
    e.gif(sal("rocky_cae_y_se_levanta"), t - 4 * RELOJ, tope=2.5)

    e = Escena(fotos[4])                                               # las tres caidas y HAS PERDIDO
    m = e.m
    for _ in range(3):
        m.corre((0x928B,))
    t = m.t
    m.corre((0x992A,))
    m.deja_pasar(1)
    e.dibuja()
    e.gif(sal("has_perdido"), t - RELOJ, tope=2.5)

    e = Escena(fotos[0])                                               # el rival cae
    m = e.m
    boxea(m, para=(0x928B,))
    t = m.t
    m.corre((0x9219,))
    m.deja_pasar(0.5)
    e.dibuja()
    e.gif(sal("rival_cae_y_se_levanta"), t - 4 * RELOJ, tope=2.5)


def premios(sal):
    fin = lee("finales.pkl")
    for n, nombre, desde in ((1, "combate_ganado", 0x999C), (4, "fase_ganada", 0x9A62), (10, "campeon", 0x9A81)):
        e = Escena(fin[n, "caida"])
        m = e.m
        m.corre((desde,))
        t = m.t
        m.corre((0x9219,))
        m.deja_pasar(1)
        e.dibuja()
        e.gif(sal(nombre), t, tope=2.5)
        if n == 4:
            u = [c for c, q, _x in m.cuaderno if q == "rotulo_colores"]
            a = next(i for i, (w, _r) in enumerate(m.cuadros) if w >= u[0])
            b = next(i for i, (w, _r) in enumerate(m.cuadros) if w >= u[2] + 3000)
            e.gif(sal("rotulo_que_crece"), e.t0 + (a - 20) * CICLOS_CUADRO, e.t0 + (b + 60) * CICLOS_CUADRO, 2, (32, 48, 224, 128))
            u = [c for c, q, x in m.cuaderno if q == "centro" and x[0] in (1, 2)]
            a = next(i for i, (w, _r) in enumerate(m.cuadros) if w >= u[0])
            b = next(i for i, (w, _r) in enumerate(m.cuadros) if w >= u[8])
            e.gif(sal("campana"), e.t0 + a * CICLOS_CUADRO, e.t0 + b * CICLOS_CUADRO, 1, (80, 0, 176, 96))


if __name__ == "__main__":
    que = sys.argv[1]
    if que == "finales":
        finales()
    else:
        carpeta = sys.argv[2] if len(sys.argv) > 2 else os.path.join(WORK, "web", "gif")
        os.makedirs(carpeta, exist_ok=True)
        for n, f in (("menu", menu), ("peleas", peleas), ("premios", premios)):
            if que in (n, "todas"):
                f(lambda x: os.path.join(carpeta, x + ".gif"))
