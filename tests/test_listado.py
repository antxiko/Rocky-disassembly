"""Lo que se afirma de Rocky mirando solo la cinta y los listados. Sin numpy, sin PIL y sin BIOS."""
import glob
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import modulos  # noqa: E402


def asm(m):
    with open(os.path.join(RAIZ, "src", m + ".asm"), encoding="utf-8") as f:
        return f.read()


def notas(m):
    with open(os.path.join(RAIZ, "src", m + ".notes"), encoding="utf-8") as f:
        return f.read()


def densidad(m):
    n = c = 0
    for ln in asm(m).split("\n"):
        x = re.match(r"^\t([^;]*?)\s*;([0-9a-f]{4})\b(.*)$", ln)
        if x and not x.group(1).startswith("def"):
            n += 1
            c += ";" in x.group(3)
    return n, c


class Listado(unittest.TestCase):
    def test_la_cinta_sale_de_los_listados(self):
        d = os.path.join(RAIZ, "work", "monta_test")
        os.makedirs(d, exist_ok=True)
        for m in modulos.MODS:
            subprocess.run([shutil.which("pasmo") or "pasmo", "--bin", os.path.join(RAIZ, "src", m + ".asm"), os.path.join(d, m + ".bin")], check=True,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        self.assertEqual(hashlib.sha256(modulos.monta(d)).hexdigest(), modulos.SHA)

    def test_ni_un_byte_sin_explicar(self):
        for m, (org, tam, _t) in modulos.MODS.items():
            tiene = bytearray(tam)
            with open(os.path.join(RAIZ, "work", m + ".trace.json"), encoding="utf-8") as f:
                for t, a, b in json.load(f)["blocks"]:
                    if t == "c":
                        tiene[a - org:b - org] = b"\1" * (b - a)
            for ln in notas(m).split("\n"):
                p = ln.split()
                if p and p[0] == "D":
                    a, b = int(p[1], 16), int(p[2], 16)
                    self.assertEqual(sum(tiene[a - org:b - org]), 0, (m, ln))
                    tiene[a - org:b - org] = b"\1" * (b - a)
            self.assertEqual(tiene.count(0), 0, m)
            self.assertEqual(len(tiene), tam)

    def test_cobertura(self):
        cod = 0
        for m in modulos.MODS:
            with open(os.path.join(RAIZ, "work", m + ".trace.json"), encoding="utf-8") as f:
                cod += json.load(f)["report"]["code_bytes"]
        self.assertEqual((cod, sum(t for _o, t, _x in modulos.MODS.values())), (3838, 48737))

    def test_comentarios(self):
        for m, tanto in (("juego", 52), ("rutinas", 51), ("cargador", 67), ("conf", 52)):
            n, c = densidad(m)
            self.assertGreaterEqual(100 * c / n, tanto, m)

    def test_todo_tiene_nombre(self):
        for m in modulos.MODS:
            self.assertEqual(re.findall(r"(?m)^(L_[0-9A-F]{4}|DATA_[0-9A-F]{4}):", asm(m)), [], m)

    def test_los_textos(self):
        for a, t in F.TEXTOS.items():
            crudo, i, letras, trozos = F.texto(a), 0, "", []
            while crudo[i] != 0xFF:
                if crudo[i] < 0x20:
                    trozos.append(letras)
                    letras = ""
                    i += 3 if crudo[i] == 0x16 else 2
                else:
                    letras += chr(crudo[i])
                    i += 1
            trozos = [x for x in trozos + [letras] if x]
            self.assertIn(t, trozos[0])
            if t[-1].isalpha():                                        # la segunda vez, la mitad de abajo de cada letra
                self.assertIn(t.lower().replace("!", '"'), trozos[1])
        self.assertEqual(F.G(0x970D, 12), b"RMIDSOFTWARE")

    def test_los_restos_repetidos(self):
        self.assertEqual(F.G(0x9F0C, 0xA000 - 0x9F0C), F.G(0x620C, 244))
        self.assertEqual(F.G(0x9000, 1), F.G(0x5300, 1))

    def test_el_azar_son_los_bytes_del_codigo(self):
        """Cuantos de los 256 bytes de 0x9000 a 0x90FF llegan a cada liston de ataque (0x90C6 vale 0 desde el primer combate)."""
        b = bytearray(F.G(0x9000, 256))
        b[0xC6] = 0
        n = {t: sum(x >= t for x in b) for t in (0x81, 0x61, 0x41, 0x21, 0x01, 0xE1, 0xC1, 0xA1)}
        self.assertEqual(n, {0x81: 120, 0x61: 127, 0x41: 133, 0x21: 159, 0x01: 236, 0xE1: 49, 0xC1: 95, 0xA1: 101})
        self.assertEqual(sum(x & 1 for x in b if x >= 0x81), 94)

    def test_los_graficos_encajan(self):
        self.assertEqual(F.CENTRO + 21 * 0x480, F.ROCKY)
        self.assertEqual(F.ROCKY + 640, 0x9001)
        self.assertEqual(F.PUBLICO + 4 * 0x400, F.RETRATOS)

    def test_sin_restos_de_otros_juegos(self):
        malas = re.compile("con" "sola|tru" "eno|grand nat" "ional|champ" "ions|caba" "llo|jin" "ete|pony", re.I)
        fs = [os.path.join(RAIZ, "Makefile")] + [os.path.join(RAIZ, "tools", x + ".py") for x in
                                                 ("modulos", "formatos", "maquina", "pantallas", "partida", "escenas", "imagenes", "sonidos", "medidas", "compara_a")]
        fs += glob.glob(os.path.join(RAIZ, "src", "*.notes")) + glob.glob(os.path.join(RAIZ, "src", "*.entries"))
        for r in fs:
            with open(r, encoding="utf-8") as f:
                self.assertIsNone(malas.search(f.read()), r)


if __name__ == "__main__":
    unittest.main()
