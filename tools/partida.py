#!/usr/bin/env python3
"""Rocky jugado con las teclas, y lo que dibuja apuntado rutina a rutina.

    Partida       la maquina con el cuaderno de rutinas de dibujo (que rutina, con que datos y cuando)
    boxea()       juega un combate entero mirando lo mismo que ve quien juega: el puno en alto del rival
    redibuja()    con ese cuaderno, vuelve a dibujar la escena desde la cinta (tools/pantallas.py)

    partida.py    juega los diez combates seguidos y guarda el resumen en work/partida.json y las fotos en work/partida.pkl
"""
import json
import os
import pickle
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pantallas as P  # noqa: E402
from maquina import CICLOS_CUADRO, RELOJ, Rocky  # noqa: E402

WORK = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "work")
# las variables del texto de iniciales, del menu y del combate que cambian lo que se dibuja
VIVAS = ((0x986E, 1), (0x9895, 1), (0x9648, 3), (0x9CEC, 3), (0x9CF0, 3))


class Partida(Rocky):
    def __init__(self, rapida=True):
        super().__init__(rapida)
        self.cuaderno = []
        self.pasos = []                                                # por paso: (ciclo, liston, energias, rival, jugador, resultado)
        g = self.ganchos
        for pc, n in ((0x9BC1, "borra"), (0x964F, "creditos"), (0x9093, "rocky")):
            g[pc] = lambda m, n=n: m.apunta(n)
        g[0x9173] = lambda m: m.apunta("colores_combate")
        g[0x9109] = lambda m: m.apunta("centro", m.mem[0x9172])
        g[0x9001] = g[0x9067] = lambda m: m.apunta("publico", m.mem[0x9172])
        g[0x90BD] = lambda m: m.apunta("rival", m.mem[0x9172])
        g[0x93A2] = lambda m: m.apunta("barra_jugador", m.a)
        g[0x93DE] = lambda m: m.apunta("barra_rival", m.a)
        g[0x9E7B] = lambda m: m.apunta("rotulo_colores", m.hl, m.de, m.b, m.c)
        g[0x9E4E] = Partida._rotulo
        g[0x97A9] = lambda m: m.apunta("rellena", 0x2000, 0x1800, 0)
        g[0x0100] = lambda m: m.apunta("escribe", m.hl) if m._llamada() else None
        g[0x9270] = lambda m: m.pasos.append((m.t, m.mem[0x962E], m.mem[0x9630], m.mem[0x9631], m.mem[0x9632], m.mem[0x9633], m.d, m.e, m.a))

    def apunta(self, que, *con):
        if que == "escribe":
            con += (self.w(0x01B9), tuple(bytes(self.mem[a:a + n]) for a, n in VIVAS))
        self.cuaderno.append((len(self.escrituras), que, con))

    def _llamada(self):
        """0x0100 es tambien el principio del bucle: solo cuenta si se llega con call."""
        v = self.mem[self.sp] | self.mem[self.sp + 1 & 0xFFFF] << 8
        return self.mem[v - 3 & 0xFFFF] == 0xCD and self.w(v - 2) == 0x0100 and self._ult != (self.sp, v)

    _ult = None
    color0 = 0

    def _rotulo(self):                                                 # el bucle vuelve a 0x9E4E: solo cuenta la primera
        if self.hl in (0x1111, 0x0F01, 0x0B01):
            self.apunta("rotulo", self.hl, self.de, self.b, self.c)

    def w(self, a):
        return self.mem[a & 0xFFFF] | self.mem[a + 1 & 0xFFFF] << 8

    def instruccion(self):
        pc = self.pc
        super().instruccion()
        if pc == 0x0100 and self._ult is None:
            self._ult = (self.sp, self.mem[self.sp] | self.mem[self.sp + 1 & 0xFFFF] << 8)
        elif pc == 0x0116:
            self._ult = None

    def vuelve(self, foto):
        super().vuelve(foto)
        self.color0 = self.mem[0x01BD]                                 # el INK y el PAPER del ultimo texto escrito

    # ------------------------------------------------------------ el camino hasta el combate
    def hasta_el_menu(self):
        """Carga y para en el menu, esperando tecla (0x992A)."""
        self.corre((0x983A,), 10 ** 9)
        self.corre((0x992A,))
        return self

    def deja_pasar(self, segundos):
        self.corre((), int(segundos * RELOJ))

    def toca(self, tecla, dura=0.05, luego=0.25):
        self.pulsa(tecla)
        self.deja_pasar(dura)
        self.pulsa()
        self.deja_pasar(luego)

    def empieza(self, iniciales="", joystick=False, desde_liston=None):
        """Del menu al primer combate, con las teclas: el mando, 0, las iniciales y RETURN."""
        if joystick:
            self.toca("2")
        self.pulsa("0")
        self.corre((0x9954,))
        self.pulsa()
        self.corre((0x9EA4,))
        self.deja_pasar(0.5)
        for x in iniciales.lower():
            self.toca("espacio" if x == " " else x)
        self.pulsa("return")
        self.corre((0x9953 + 4,))                                      # 0x9957: ya esta fuera de las iniciales
        self.pulsa()
        self.corre((0x9219,))
        return self


GUARDIA_3, GUARDIA_4, GOLPE = "o", "q", "1"


def boxea(m, para=(0x9A9B, 0x9ADD, 0x9A62, 0x9A81), reflejos=0.12, golpe=GOLPE, cubre=True, tope_pasos=4000):
    """Juega hasta que se llega a una de las direcciones de `para` y la devuelve.

    La regla sale del listado: el rival solo pega despues de levantar el puno (dibujos 13 y 14, 0x94BE), y desde ahi tarda uno
    o dos pasos mas (0x94FF, 0x9537). En cuanto se le ve el puno se aprieta la guardia de ese lado y no se suelta hasta que
    pega; lo demas del tiempo, golpes con la tecla 1, que solo se para con un numero al azar (0x95BF) y no con dos (0x95A3)."""
    m.pulsa()
    for _ in range(tope_pasos):
        r = m.corre((0x9318,) + tuple(para))
        if r != 0x9318:
            m.pulsa()
            return r
        if golpe is None and not cubre:                                # sin tocar nada
            m.corre((0x925F,))
            continue
        amago = 13 if m.mem[0x9632] else 14 if m.mem[0x9633] else 0    # lo mismo que acaba de pintar 0x94BE
        if amago and cubre:
            m.pulsa(GUARDIA_3 if amago == 13 else GUARDIA_4)
            m.corre((0x925F,))
            m.pulsa()
        else:
            m.pulsa()
            m.corre((0x9335,))                                         # ya la ha visto suelta
            m.deja_pasar(reflejos)
            m.pulsa(golpe)
            m.corre((0x925F,))
            m.deja_pasar(0.03)
    m.pulsa()
    return None


def redibuja(m, vram=None, mem=None):
    """La Pantalla que resulta de repetir, desde la cinta, las rutinas del cuaderno de m."""
    p = P.Pantalla(bytearray(mem) if mem else None)
    if vram is not None:
        p.v[:] = vram
    p.color = m.color0
    p.cortes = []
    for _n, que, con in m.cuaderno:
        p.cortes.append(len(p.log))
        if que == "escribe":
            a, p.fuente, vivas = con
            for (d, n), b in zip(VIVAS, vivas):
                p.m[d:d + n] = b
            p.escribe(a)
        else:
            getattr(p, que)(*con)
    return p


def campeon():
    """Los diez combates, de un tiron. Devuelve el resumen y las fotos del principio de cada uno."""
    m = Partida().hasta_el_menu().empieza("rky")
    fotos, res = [], []
    while True:
        fotos.append(m.foto())
        t, n = m.t, len(m.pasos)
        caidas = {"rocky": 0, "rival": 0}

        def cae(g, q=caidas):
            q["rocky" if g.mem[0x962F] == 1 else "rival"] += 1
        m.ganchos[0x928B] = cae
        rival, liston, defensa = m.mem[0x9CE7], m.mem[0x962E], m.mem[0x9637]
        fin = boxea(m)
        m.ganchos.pop(0x928B)
        ps = m.pasos[n:]
        res.append(dict(rival=F.RIVALES[rival], liston=liston, defensa=defensa, segundos=round((m.t - t) / RELOJ, 1), pasos=len(ps),
                        caidas=caidas, fin="0x%04X" % fin,
                        ataques=sum(1 for x in ps if x[6] in (3, 4)),
                        golpes=sum(1 for x in ps if x[8] in (6, 8)), entran=sum(1 for x in ps if x[8] == 6),
                        recibidos=sum(1 for x in ps if x[8] in (3, 4))))
        print(res[-1], flush=True)
        if fin in (0x9A9B, 0x9A81):
            break
        if fin == 0x9A62:
            m.corre((0x9ADD,))
        m.corre((0x9219,))
        m.escrituras, m.cuadros, m.cuaderno, m.psg, m.clic, m.pasos = [], [], [], [], [], []
    fotos.append(m.foto())
    return res, fotos


if __name__ == "__main__":
    r, f = campeon()
    with open(os.path.join(WORK, "partida.json"), "w", encoding="utf-8", newline="\n") as s:
        json.dump(r, s, indent=1)
    with open(os.path.join(WORK, "partida.pkl"), "wb") as s:
        pickle.dump(f, s)
