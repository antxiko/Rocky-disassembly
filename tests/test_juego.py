"""Rocky ejecutado: lo dibujado desde la cinta contra lo que escribe el juego, y las reglas del combate.

Necesita numpy, PIL y una BIOS de MSX1 (MSX_BIOS, o la de la ruta de abajo) solo para comparar sus letras. Y, para los combates
enteros, work/partida.json y work/medidas.json (tools/partida.py, tools/escenas.py finales y tools/medidas.py). Si falta algo, falla.
"""
import json
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import imagenes as I  # noqa: E402
import pantallas as P  # noqa: E402
import partida as Q  # noqa: E402
import sonidos as S  # noqa: E402
from maquina import RELOJ  # noqa: E402

BIOS = os.environ.get("MSX_BIOS") or os.path.expanduser(
    "~/Documents/FERPECT/FERPECT MSX1/MSX MSX - Firmware/Sony HB-201P BASIC BIOS (1984)(Sony)(JP).rom")
_menu = _combate = None


def lee(n):
    with open(os.path.join(RAIZ, "work", n), encoding="utf-8") as f:
        return json.load(f)


def en_el_menu():
    global _menu
    if _menu is None:
        _menu = Q.Partida().hasta_el_menu().foto()
    m = Q.Partida()
    m.vuelve(_menu)
    return m


def en_combate(joystick=False):
    global _combate
    if joystick:
        return en_el_menu().empieza("rky", joystick=True)
    if _combate is None:
        _combate = en_el_menu().empieza("rky").foto()
    m = Q.Partida()
    m.vuelve(_combate)
    return m


def dibujado(m):
    """Lo mismo, dibujado desde la cinta sobre la pantalla que haya: (escrituras de la cinta, escrituras del juego)."""
    return Q.redibuja(m).log, m.escrituras


class Pantallas(unittest.TestCase):
    def test_la_carga(self):
        m = Q.Partida()
        m.corre((0x983A,), 10 ** 9)
        self.assertEqual(m.cargados, ["CONF", "DIBU", "GRAF1", "GRAF2", "ASSEM"])
        self.assertEqual(m.mem[0x100:0x2FE] + m.mem[0x300:0xA1E6], F.MEM[0x100:0x2FE] + F.MEM[0x300:0xA1E6])
        c = P.carga()
        self.assertEqual(c.log, m.escrituras)
        self.assertEqual(len(c.log), 12288)

    def test_menu_iniciales_y_combate(self):
        m = Q.Partida()
        m.corre((0x983A,), 10 ** 9)
        m.vuelve(m.foto())
        m.corre((0x992A,))
        self.assertEqual(P.Pantalla().menu().log, m.escrituras)
        m.toca("2")
        self.assertEqual(P.Pantalla().menu(joystick=True).imagen().tobytes(), P.imagen(m.vdp.vram, m.vdp.regs[7]).tobytes())
        m.toca("1")
        m.pulsa("0")
        m.corre((0x9EA4,))
        self.assertEqual(I.iniciales().imagen().tobytes(), P.imagen(m.vdp.vram, m.vdp.regs[7]).tobytes())
        m.pulsa()
        for x in "rky":
            m.toca(x)
        m.pulsa("return")
        m.corre((0x9219,))
        a, b = dibujado(m)
        self.assertEqual(a, b)
        self.assertEqual(P.Pantalla().combate(0, iniciales="RKY").v[:0x1000], P.Pantalla().combate(1, iniciales="RKY").v[:0x1000])

    def test_los_cuatro_rivales(self):
        for k in range(4):
            m = en_combate()
            m.vuelve(m.foto())
            m.mem[0x9CE7] = k
            m.ix, m.pc = 0x9CE4, 0x9AF2
            m.corre((0x9219,))
            a, b = dibujado(m)
            self.assertEqual(a, b)
            q = P.Pantalla().combate(k, 0x68, 0x68, "RKY")
            q.v[:0x1000] = m.vdp.vram[:0x1000]                         # el publico, segun el azar
            self.assertEqual(q.v[0x1000:0x1800] + q.v[0x2000:0x3800], m.vdp.vram[0x1000:0x1800] + m.vdp.vram[0x2000:0x3800])

    def test_los_mensajes(self):
        """Desde 0x9A9B (perder), 0x9A62 (fase ganada) y 0x9A81 (campeon), a mano; el resto de la pantalla lo pone el juego."""
        for pc, fin in ((0x9A9B, 0x983C), (0x9A62, 0x9A7C), (0x9A81, 0x996C)):
            m = en_combate()
            m.vuelve(m.foto())
            m.pc = pc
            m.mem[0x01B9:0x01BB] = b"\0\6"                               # las letras altas, que 0x9B04 repone tras cada asalto
            m.corre((fin,))
            a, b = dibujado(m)
            self.assertEqual(a, b, hex(pc))
            self.assertGreater(len(a), 24576)

    def test_un_rato_de_combate(self):
        m = en_combate()
        Q.boxea(m, tope_pasos=12)
        Q.boxea(m, golpe=None, cubre=False, tope_pasos=6)
        a, b = dibujado(m)
        self.assertEqual(a, b)
        self.assertEqual(len(m.pasos), 17)                             # el ultimo se queda a medias

    def test_las_imagenes_se_dibujan(self):
        r = I.todas()
        self.assertEqual(len(r), 20)
        self.assertTrue(all(im.getbbox() for im, _k in r.values()))

    def test_las_letras_pequenas_son_las_de_la_bios(self):
        with open(BIOS, "rb") as f:
            f.seek(0x1BBF + 0x100)
            self.assertEqual(f.read(0xA1DA - 0xA000), F.G(0xA000, 0xA1DA - 0xA000))


class Emulador(unittest.TestCase):
    def test_los_atajos_dan_lo_mismo(self):
        r = []
        for rapida in (True, False):
            m = Q.Partida(rapida)
            m.hasta_el_menu()
            m.pulsa("0")
            m.corre((0x9954,))
            m.pulsa()
            m.corre((0x9EA5,))
            m.pulsa("return")
            m.corre((0x9957,))
            m.pulsa()
            for k in "1o01q":
                m.pulsa()
                m.corre((0x9335,))
                m.pulsa(k)
                m.corre((0x925F,))
            m.corre((0x9239,))
            r.append((m.t, m.refresco, m.a, m.f, m.bc, m.de, m.hl, m.sp, m.escrituras, m.psg, m.clic, m.pasos, bytes(m.mem[0x100:0xF000])))
        self.assertEqual(r[0], r[1])


SIN_LECTOR = ((0x0AE9, 0x0B01), (0x11D1, 0x1201), (0x1321, 0x1401), (0x17C1, 0x1801), (0x2E01, 0x2F01), (0x9165, 0x9172), (0x94AE, 0x94BE), (0x9549, 0x954A),
              (0x9559, 0x955F), (0x970C, 0x9719), (0x97CA, 0x97D4), (0x97DF, 0x97EF), (0x9F0C, 0xA000))


class SinUso(unittest.TestCase):
    def test_nadie_lee_lo_que_se_dice_sin_uso(self):
        """Ni se leen ni se ejecutan en: menu, iniciales, un rato de combate con y sin guardia, las caidas, perder, ganar una fase y ser campeon."""
        leidas = set()

        class Mirona(Q.Partida):
            def _leer(self, d):
                leidas.add(d & 0xFFFF)
                return super()._leer(d)
        m = Mirona(rapida=False)
        m.corre((0x983A,), 10 ** 9)
        leidas.clear()                                                 # la carga si pasa por encima: copia los graficos
        m.corre((0x992A,))
        foto = m.foto()
        m.empieza("rky")
        Q.boxea(m, tope_pasos=5)
        Q.boxea(m, golpe="0", tope_pasos=2)
        m.mem[0x9630] = 1                                              # a punto de caer los dos, para ver las caidas
        m.mem[0x9631] = 1
        m.pc = 0x9291
        m.corre((0x92C5,))
        m.vuelve(foto)
        m.rapida = True
        m.empieza("rky")
        m.rapida = False
        g = m.foto()
        for pc, fin in ((0x9A9B, 0x983C), (0x9A62, 0x9A7C), (0x9A81, 0x996C)):
            m.vuelve(g)
            m.mem[0x01B9:0x01BB] = b"\0\6"
            m.pc = pc
            m.corre((fin,))
        self.assertIn(0x97EF, leidas)
        for a, b in SIN_LECTOR:
            self.assertEqual(leidas & set(range(a, b)), set(), hex(a))


class Reglas(unittest.TestCase):
    def test_las_teclas(self):
        for k, a, accion in (("1", 9, 6), ("0", 10, 5), ("q", 2, 12), ("o", 1, 11), ("p", 0, 0)):
            m = en_combate()
            m.pulsa(k)
            S.llama(m, 0x95CE)
            self.assertEqual(m.a, a)
            m.mem[0x9636] = a
            S.llama(m, 0x94DD)
            self.assertEqual(m.a, accion)

    def test_el_joystick(self):
        m = en_combate(joystick=True)
        self.assertEqual(m.w(0x963D), 0x95D9)
        for puerto in (0, 1):
            for que, a, accion in ((("arriba", "der"), 9, 6), (("arriba", "izq"), 10, 5), (("der",), 1, 11), (("izq",), 2, 12), (("boton",), 16, 0),
                                   (("arriba",), 8, 5), (("abajo",), 4, 0)):
                m.palanca = [0, 0]
                m.mueve(*que, puerto=puerto)
                S.llama(m, 0x95CE)
                self.assertEqual(m.a, a, que)
                m.mem[0x9636] = a
                S.llama(m, 0x94DD)
                self.assertEqual(m.a, accion, que)

    def test_hay_que_soltar_la_tecla(self):
        m = en_combate()
        m.pulsa("1")
        for _ in range(4):
            m.corre((0x9219, 0x9239))
        while len(m.pasos) < 4:
            m.corre((0x9239, 0x9219))
        self.assertEqual([x[7] for x in m.pasos][1:], [11] * 3)        # solo el primero es golpe; luego el 1 vale como la O

    def test_la_pausa(self):
        m = en_combate()
        m.pulsa("stop")
        m.deja_pasar(3)
        m.pulsa()
        n = len(m.escrituras)
        m.deja_pasar(5)
        self.assertEqual((len(m.pasos), len(m.escrituras)), (0, n))
        m.pulsa("espacio")
        m.deja_pasar(0.1)
        m.pulsa()
        m.deja_pasar(3)
        self.assertGreater(len(m.pasos), 0)

    def test_las_iniciales_se_repiten_si_no_se_suelta(self):
        m = en_el_menu()
        m.pulsa("0")
        m.corre((0x9954,))
        m.pulsa()
        m.corre((0x9EA5,))
        m.deja_pasar(0.2)
        m.pulsa("r")
        m.deja_pasar(0.5)
        self.assertEqual(bytes(m.mem[0x9CEC:0x9CEF]), b"RRR")

    def test_ser_campeon_estropea_el_programa(self):
        """0x9A81 dos veces, por su camino (0x9A5B). La primera deja IX en 0x9720 y la ficha siguiente se escribe encima del codigo."""
        for mando, dura in ((1, 5.6), (0, 52.5)):
            m = en_combate()
            m.mem[0x9CE4], m.mem[0x9CE7] = mando, 3
            r = []
            for _ in range(2):
                m.mem[0x9CF6:0x9CF8] = b"\x81\x9A"
                m.ix, m.pc, m.sp = 0x9CE4, 0x9A5B, 0xF07E
                m.corre((0x9A81,))
                t = m.t
                m.corre((0x9A84,))
                t = (m.t - t) / RELOJ
                m.corre((0x9219,))
                r.append((round(t, 1), m.mem[0x9CE7], m.mem[0x9CE4], bytes(m.mem[0x9722:0x9728]).hex()))
            self.assertEqual(r[0], (12.0, 3, mando, "dd0020974002"))   # sigue FIGHTER BULL; en la cinta, dd2120970e03
            self.assertEqual(r[1], (dura, 0, 0, "dd0020974002"))       # el mando acaba en joystick

    def test_los_diez_combates(self):
        r = lee("partida.json")
        self.assertEqual([x["liston"] for x in r], [0x81, 0x61, 0x41, 0x21, 0x01, 0xE1, 0xC1, 0xA1, 0x81, 0x61])
        self.assertEqual([F.RIVALES.index(x["rival"]) for x in r], [0, 1, 2, 3, 1, 2, 3, 2, 3, 3])
        self.assertEqual([x["defensa"] for x in r], [{0: 0x40, 1: 0x60, 2: 0x80, 3: 0x50}[F.RIVALES.index(x["rival"])] for x in r])
        self.assertEqual({x["caidas"]["rival"] for x in r}, {3})
        self.assertEqual(sum(x["caidas"]["rocky"] for x in r), 0)
        self.assertEqual(r[-1]["fin"], "0x9A81")
        ritmo = [x["ataques"] / x["pasos"] for x in r]
        self.assertGreater(ritmo[4], 1.5 * ritmo[5])                   # con el liston en 0xE1 el rival casi no ataca

    def test_las_medidas(self):
        r = lee("medidas.json")
        g = r["golpes_0"]
        self.assertLess(g["entran"] / g["golpes"], 0.35)               # en el listado, 133/256 x 108/256: 22 %
        x = lee("partida.json")[0]
        self.assertGreater(x["entran"] / x["golpes"], 0.45)            # y con la 1, 133/256: 52 %
        self.assertEqual(r["vuelta"], {"rival": 3, "liston": "0x61"})


class Sonidos(unittest.TestCase):
    def test_todos(self):
        r = S.todos()
        self.assertEqual(len(r), 7)
        self.assertEqual(len(r["golpe_a_rocky"].clic), 640)            # diez pares, 16 vueltas, 2 + 2 semiondas
        self.assertEqual(len(r["campana"].psg), 16 * 2 * 7)
        self.assertEqual([(a, b) for _t, a, b in r["murmullo"].psg], [(0, 1), (1, 0x21), (6, 0x14), (7, 0x81), (8, 8)])


if __name__ == "__main__":
    unittest.main()
