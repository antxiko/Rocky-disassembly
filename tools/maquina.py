#!/usr/bin/env python3
"""Rocky entero en un Z80 escrito en Python (tools/z80run.py), con los ciclos de tools/ciclos.py.

Se arranca en 0xD896, con el fichero ROCKY en memoria, y el resto lo carga el propio cargador: su llamada al BLOAD del BASIC
(0x6EC6) se atiende con los ficheros de la cinta, y CHGMOD (0x005F), a mano, con las tablas que deja la BIOS en modo 2. El
ordenador supuesto: ROM en la ranura 0 y 64 KB de RAM en la 3. No hace falta ninguna BIOS: en cuanto acaba la carga el juego la
quita y no vuelve a llamarla.

El juego no lee nunca el registro de estado del VDP, asi que desde la primera interrupcion la peticion no se retira: cada `ei`
entra una vez en 0x0038, donde hay un `ret`.

Para ir deprisa, tres rutinas no se ejecutan instruccion a instruccion cuando `rapida` es cierto: la espera (0x0225), el volcado
de una linea (0x9052) y la lectura del mando (0x95CE). Se les descuentan los mismos ciclos y los mismos refrescos, medidos
ejecutandolas; tests/test_juego.py comprueba que con y sin ellas sale lo mismo.
"""
import os
import pickle
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from ciclos import ciclos  # noqa: E402
from z80run import Z80  # noqa: E402

RELOJ = 3579545
CICLOS_CUADRO = 228 * 262                                              # 60 Hz
TECLA = {"0": (0, 0), "1": (0, 1), "2": (0, 2), "q": (4, 6), "o": (4, 4), "stop": (7, 4), "return": (7, 7), "espacio": (8, 0)}
for _k, _c in enumerate("abcdefghijklmnopqrstuvwxyz"):
    TECLA[_c] = ((0x16 + _k) >> 3, (0x16 + _k) & 7)
PALANCA = {"arriba": 1, "abajo": 2, "izq": 4, "der": 8, "boton": 16}
MODO2 = bytes([0x02, 0xE0, 0x06, 0xFF, 0x03, 0x36, 0x07, 0xF1])


class Rocky(Z80):
    def __init__(self, rapida=True):
        super().__init__()
        self.t = 0                                                     # ciclos desde el arranque
        self.fin_cuadro = CICLOS_CUADRO
        self.cuadros = []                                              # por cuadro: (escrituras en la VRAM hasta ahi, registro 7)
        self.escrituras = []                                           # (direccion, valor) de cada byte que va a la VRAM
        self.psg, self.clic = [], []                                   # (ciclo, registro, valor) y (ciclo, bit 7 del puerto 0xAA)
        self.iff = self.pend = False
        self.ranuras = 0xF0                                            # paginas 0 y 1 en la ROM
        self.palanca = [0, 0]                                          # los dos joysticks, en bits de PALANCA
        self.rapida = rapida
        self.memo = {}
        self.ganchos = {}
        self.cargados = []
        self._r_psg = self._r15 = 0
        self._bit = 0
        carga, d = F.fichero("ROCKY")
        self.mem[carga:carga + len(d)] = d
        self.vdp.regs[:] = MODO2
        self.sp = 0xF0A0
        self.pc = 0xD896
        maq = self.maq
        maq.escribe, maq.lee = self._sale, self._entra

    # ------------------------------------------------------------ puertos
    def _sale(self, p, v):
        p &= 0xFF
        if p == 0x98:
            a = self.vdp.dir & 0x3FFF
            self.escrituras.append((a, v))
            self.vdp.vram[a] = v
            self.vdp.dir = a + 1
        elif p == 0x99:
            self.vdp.puerto(p, v)
        elif p == 0xA0:
            self._r_psg = v & 15
        elif p == 0xA1:
            if self._r_psg == 15:
                self._r15 = v
            elif self._r_psg < 14:
                self.psg.append((self.t, self._r_psg, v))
        elif p == 0xA8:
            self.ranuras = v
        elif p == 0xAA:
            self.maq.fila = v & 15
            if v >> 7 != self._bit:
                self._bit = v >> 7
                self.clic.append((self.t, self._bit))

    def _entra(self, p):
        p &= 0xFF
        if p == 0xA8:
            return self.ranuras
        if p == 0xA9:
            return self.maq.teclado[self.maq.fila] if self.maq.fila < 12 else 0xFF
        if p == 0xAA:
            return self.maq.fila
        if p == 0xA2:
            if self._r_psg == 14:
                return 0x7F & ~self.palanca[self._r15 >> 6 & 1]
            return self._r15 if self._r_psg == 15 else 0
        raise AssertionError("puerto 0x%02X en 0x%04X" % (p, self.pc))

    # ------------------------------------------------------------ memoria: RAM en la ranura 3, ROM (sin poner) en la 0
    def _leer(self, d):
        d &= 0xFFFF
        if self.ranuras == 0xFF or self.ranuras >> (d >> 14) * 2 & 3 == 3:
            return self.mem[d]
        return 0xFF

    def _escribir(self, d, v):
        d &= 0xFFFF
        if self.ranuras == 0xFF or self.ranuras >> (d >> 14) * 2 & 3 == 3:
            self.mem[d] = v & 0xFF

    # ------------------------------------------------------------ el tiempo
    def pasa(self, n):
        self.t += n
        while self.t >= self.fin_cuadro:
            self.fin_cuadro += CICLOS_CUADRO
            self.cuadros.append((len(self.escrituras), self.vdp.regs[7]))
            self.pend = True

    # ------------------------------------------------------------ la BIOS que usa el cargador
    def _bios(self):
        if self.pc == 0x005F:                                          # CHGMOD 2
            assert self.a == 2
            v = self.vdp.vram
            v[:0x1800] = bytes(0x1800)
            v[0x1800:0x1B00] = bytes(range(256)) * 3
            v[0x2000:0x3800] = b"\xf1" * 0x1800
            for i in range(32):
                v[0x1B00 + 4 * i:0x1B04 + 4 * i] = bytes([0xD1, 0, i, 15])
            self.vdp.regs[:] = MODO2
        elif self.pc == 0x6EC6:                                        # BLOAD con el nombre en HL
            s = bytes(self.mem[self.hl:self.hl + 16]).split(b'"')[1].decode()
            assert s.startswith("CAS:")
            carga, d = F.fichero(s[4:])
            self.mem[carga:carga + len(d)] = d
            self.cargados.append(s[4:])
        else:
            raise AssertionError("ROM en 0x%04X" % self.pc)
        self.pc = self._pop()

    # ------------------------------------------------------------ atajos
    def _atajo(self):
        pc = self.pc
        if pc == 0x0225:                                               # B x 256 + C vueltas (0: 65536)
            n = self.bc or 0x10000
            self.refresco = (self.refresco + 6 * n + 3) & 0x7F         # push, y 6 lecturas por vuelta; pop y ret
            self.pasa(12 + n * (18 + 11 + 7 + 5 + 5 + 13) - 5 + 11 + 11)
            self.a, self.f = 0, 0x44
            self.pc = self._pop()
            return True
        if pc == 0x9052:
            if not (self.pend and not self.iff):
                return False
            m, de = self.mem, self.hl                                  # tras el ex de,hl
            hl = self.de
            n = self.bc
            for _ in range(n):
                self.pasa(100)
                a = hl & 0x3FFF
                self.escrituras.append((a, m[de]))
                self.vdp.vram[a] = m[de]
                self.pasa(CICLOS_BYTE - 100)
                hl, de = (hl + 8) & 0xFFFF, (de + 1) & 0xFFFF
            self.vdp.dir = ((hl - 8) & 0x3FFF) + 1
            self.refresco = (self.refresco + M1_BYTE * n + 3) & 0x7F
            self.pasa(5 - 5 + 5 + 11)
            self.bc, self.hl, self.de = 0, de, hl
            self.a, self.f = 0, 0x44
            self.pc = self._pop()
            return True
        if pc == 0x95CE:
            if not (self.pend and not self.iff):
                return False
            k = (self.mem[0x963D], bytes(self.maq.teclado), tuple(self.palanca))
            r = self.memo.get(k)
            if r is None:
                vuelta, sp = self.mem[self.sp] | self.mem[self.sp + 1] << 8, self.sp + 2
                t, m1 = self.t, self.refresco
                self.rapida = False
                n = 0
                while not (self.pc == vuelta and self.sp == sp):
                    self.instruccion()
                    n += 1
                    if n > 2000:                                       # la pausa: ahi no hay atajo que valga
                        self.rapida = True
                        return True
                self.rapida = True
                self.memo[k] = (self.t - t, self.refresco - m1, self.a, self.f, self.bc, self.maq.fila, self._r_psg, self._r15)
                return True
            self.pasa(r[0])
            self.refresco = (self.refresco + r[1]) & 0x7F
            _t, _m, self.a, self.f, self.bc, self.maq.fila, self._r_psg, self._r15 = r
            self.pc = self._pop()
            return True
        return False

    def instruccion(self):
        pc = self.pc
        if self.pend and self.iff and self.ranuras & 3 == 0:           # con la BIOS puesta, ella la atiende
            self.pend = False
        if self.pend and self.iff:
            self.iff = False
            self.refresco = (self.refresco + 1) & 0x7F
            self._push(pc)
            self.pc = pc = 0x0038
            self.pasa(14)
        if self.ranuras & 3 == 0 and pc < 0x4000 or self.ranuras & 12 == 0 and 0x4000 <= pc < 0x8000:
            return self._bios()
        if self.rapida and pc in (0x9052, 0x95CE, 0x0225) and self._atajo():
            return None
        op = self.mem[pc]
        if op == 0xDD and self.mem[pc + 1 & 0xFFFF] == 0:              # DD delante de un nop no hace nada: solo pasa en 0x9722,
            self.pc = pc + 1                                           # cuando el juego se pisa esa instruccion (ver 0x996C)
            self.refresco = (self.refresco + 1) & 0x7F
            self.pasa(5)
            return None
        bc = self.bc
        self._una()
        if op == 0xED and self.mem[pc + 1 & 0xFFFF] == 0xB0:
            self.refresco = (self.refresco + 2 * (bc - self.bc - 1 & 0xFFFF)) & 0x7F
        self.pasa(ciclos(self.mem, pc, self.pc, bc, self.bc))
        if op == 0xF3:
            self.iff = False
        elif op == 0xFB:                                               # la interrupcion no entra hasta pasada la siguiente
            pc = self.pc
            op, bc = self.mem[pc], self.bc
            self._una()
            self.pasa(ciclos(self.mem, pc, self.pc, bc, self.bc))
            self.iff = op != 0xF3
        return None

    def corre(self, para=(), tope=10 ** 12):
        """Ejecuta hasta llegar a una direccion de `para` (devuelve cual) o hasta gastar `tope` ciclos (None). Los ganchos
        {direccion: funcion(maquina)} se llaman al pasar por ella."""
        fin = self.t + tope
        primera = True
        while self.t < fin:
            g = self.ganchos.get(self.pc)
            if g:
                g(self)
            if self.pc in para and not primera:
                return self.pc
            primera = False
            self.instruccion()
        return None

    # ------------------------------------------------------------ desde fuera
    def pulsa(self, *teclas):
        self.maq.teclado[:] = b"\xff" * 12
        for x in teclas:
            f, b = TECLA[x]
            self.maq.teclado[f] &= ~(1 << b) & 0xFF

    def mueve(self, *que, puerto=0):
        self.palanca[puerto] = sum(PALANCA[x] for x in que)

    def foto(self):
        d = {k: v for k, v in self.__dict__.items() if k not in ("maq", "vdp", "ganchos", "memo", "escrituras", "cuadros", "psg", "clic", "cuaderno", "pasos")}
        return pickle.dumps((d, bytes(self.vdp.vram), bytes(self.vdp.regs), self.vdp.dir, self.vdp.medio, self.maq.fila, bytes(self.maq.teclado)))

    def vuelve(self, foto):
        """Vuelve a la foto con los registros de escrituras, cuadros y sonido vacios."""
        d, vr, rg, di, me, fi, te = pickle.loads(foto)
        self.__dict__.update(d)
        self.vdp.vram[:], self.vdp.regs[:], self.vdp.dir, self.vdp.medio = vr, rg, di, me
        self.maq.fila, self.maq.teclado[:] = fi, te
        self.escrituras, self.cuadros, self.psg, self.clic, self.cuaderno, self.pasos = [], [], [], [], [], []


CICLOS_BYTE, M1_BYTE = None, None


def _mide():
    """Los ciclos y los refrescos de cada byte de 0x9052, ejecutandola con 1 y con 2 bytes."""
    global CICLOS_BYTE, M1_BYTE
    r = []
    for n in (1, 2, 12):
        g = Rocky(rapida=False)
        g.mem[:] = F.MEM
        g.mem[0x38] = 0xC9
        g.ranuras, g.pend, g.fin_cuadro = 0xFF, True, 1 << 60
        g._push(0xFFF0)
        g.pc, g.hl, g.de, g.bc = 0x9052, 0x2F01, 0x0050, n
        while g.pc != 0xFFF0:
            g.instruccion()
        r.append((g.t, g.refresco))
    CICLOS_BYTE = r[1][0] - r[0][0]
    M1_BYTE = r[1][1] - r[0][1] & 0x7F
    assert r[2][0] == r[0][0] + 11 * CICLOS_BYTE and r[2][1] == (r[0][1] + 11 * M1_BYTE) % 128
    global FIJO_LINEA, M1_LINEA
    FIJO_LINEA, M1_LINEA = r[0][0] - CICLOS_BYTE, (r[0][1] - M1_BYTE) % 128


_mide()
