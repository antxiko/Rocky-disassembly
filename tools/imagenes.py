#!/usr/bin/env python3
"""Las imagenes fijas de Rocky, dibujadas desde los bytes de la cinta (tools/pantallas.py). Uso: imagenes.py <carpeta>

Cada hoja va dos veces: la real, a un pixel por pixel, y la ampliada para ensenarla (NEAREST).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pantallas as P  # noqa: E402
from PIL import Image  # noqa: E402

CENTRO = (80, 0, 176, 96)
MARCO = (112, 112, 112)


def mensaje(texto):
    """Un mensaje sobre la pantalla borrada, como lo deja 0x99A2 y compania."""
    p = P.Pantalla()
    p.borra()
    p.escribe(texto)
    return p


def iniciales(letras="AAA"):
    p = P.Pantalla()
    p.borra()
    p.escribe(0x9C9F)
    p.m[0x9CEC:0x9CEF] = letras.encode()
    p.m[0x9CF0:0x9CF3] = bytes(ord(c) + 32 for c in letras)
    for a in (0x9CD8, 0x9CEC, 0x9CDE, 0x9CF0):                         # 0x9C85
        p.escribe(a)
    return p


def perdido():
    p = P.Pantalla()
    p.borra()
    return p.logotipos()


def final():
    """YA ERES EL CAMPEON MUNDIAL (0x9751): todo transparente sobre fondo negro, y el texto."""
    p = P.Pantalla()
    p.rellena(0x2000, 0x1800, 0)
    p.fondo = 1
    p.escribe(0x976A)
    return p


def pieza(d, ancho, alto, color=0xF1):
    """Un dibujo suelto, linea a linea, con un solo color (tinta y papel del MSX)."""
    import numpy as np
    b = np.unpackbits(np.frombuffer(F.G(d, ancho * alto), np.uint8).reshape(alto, ancho), axis=1)
    return P.a_imagen(np.where(b, color >> 4, color & 15).astype(np.uint8))


def recorte_combate(que, con, caja, rival=0):
    p = P.Pantalla().combate(rival)
    getattr(p, que)(*con)
    return p.imagen(1, caja)


def hoja(piezas, columnas, aire=4):
    w, h = max(i.width for i in piezas), max(i.height for i in piezas)
    filas = -(-len(piezas) // columnas)
    o = Image.new("RGB", (columnas * (w + aire) + aire, filas * (h + aire) + aire), MARCO)
    for k, i in enumerate(piezas):
        o.paste(i.convert("RGB"), (aire + k % columnas * (w + aire), aire + k // columnas * (h + aire)))
    return o


def letras(fuente, primera, n, columnas=16):
    import numpy as np
    d = np.frombuffer(F.G(fuente + 8 * primera, 8 * n), np.uint8)
    b = np.unpackbits(d.reshape(n, 8, 1), axis=2)
    filas = -(-n // columnas)
    t = np.ones((filas * 9 + 1, columnas * 9 + 1), np.uint8) * 14
    for k in range(n):
        y, x = 1 + k // columnas * 9, 1 + k % columnas * 9
        t[y:y + 8, x:x + 8] = np.where(b[k], 15, 1)
    return P.a_imagen(t)


ALTAS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
CIFRAS = {"1": "&", "2": "'", "0": "/"}                                # la mitad de abajo de cada cifra


def fuente_alta():
    """La fuente de 8 x 16, ya junta: cada letra con su minuscula debajo, y las cifras y el ! con la suya."""
    import numpy as np
    pares = [(ord(c), ord(c) + 32) for c in ALTAS] + [(0x30 + k, 0x2F if k == 0 else 0x25 + k) for k in range(10)] + [(0x21, 0x22)]
    t = np.ones((3 * 17 + 1, 13 * 9 + 1), np.uint8) * 14
    for k, (a, b) in enumerate(pares):
        y, x = 1 + k // 13 * 17, 1 + k % 13 * 9
        for i, c in enumerate((a, b)):
            d = np.unpackbits(np.frombuffer(F.G(0x600 + 8 * c, 8), np.uint8).reshape(8, 1), axis=1)
            t[y + 8 * i:y + 8 * i + 8, x:x + 8] = np.where(d, 15, 1)
    return P.a_imagen(t)


def todas():
    """{nombre: (imagen real, cuanto se amplia para ensenarla)}."""
    r = {"pantalla_de_carga": (P.carga().imagen(), 2), "menu_teclado": (P.Pantalla().menu().imagen(), 2),
         "menu_joystick": (P.Pantalla().menu(joystick=True).imagen(), 2), "iniciales": (iniciales().imagen(), 2)}
    for k, n in enumerate(("cimbel_lin", "ted_matare", "jansen_sino", "fighter_bull")):
        r["combate_%d_%s" % (k + 1, n)] = (P.Pantalla().combate(k, iniciales="RKY").imagen(), 2)
    for n, a in (("mensaje_preparate", 0x9CFA), ("mensaje_vuelto_a_vencer", 0x9D3B), ("mensaje_enhorabuena", 0x9D86), ("mensaje_siguiente_fase", 0x9DCB),
                 ("mensaje_has_perdido", 0x9ABA)):
        r[n] = (mensaje(a).imagen(1, (0, 64, 256, 104)), 2)
    r["final_campeon"] = (final().imagen(1, (0, 64, 256, 104)), 2)
    r["rotulo_grande"] = (perdido().imagen(1, (32, 48, 224, 128)), 2)
    r["centro_21_dibujos"] = (hoja([recorte_combate("centro", (k,), CENTRO) if k not in (1, 2, 15) else pieza(F.CENTRO + 0x480 * k, 12, 96)
                                    for k in range(21)], 7), 1)
    r["retratos"] = (hoja([P.Pantalla().combate(k).imagen(1, (0, 128, 80, 192)) for k in range(4)]
                          + [P.Pantalla().combate(0, iniciales="RKY").imagen(1, (176, 128, 256, 192))], 5), 2)
    r["publico"] = (hoja([recorte_combate("publico", (k,), (0, 0, 80, 96) if k < 2 else (176, 0, 256, 96)) for k in range(4)], 4), 2)
    r["letras_altas"] = (fuente_alta(), 4)
    r["letras_pequenas"] = (letras(0x9F00, 0x20, 59), 4)
    return r


if __name__ == "__main__":
    d = sys.argv[1] if len(sys.argv) > 1 else "work/web/imagenes"
    os.makedirs(d, exist_ok=True)
    for n, (im, k) in todas().items():
        im.save(os.path.join(d, n + ".png"))
        if k > 1:
            im.resize((im.width * k, im.height * k), Image.NEAREST).save(os.path.join(d, n + "_x%d.png" % k))
        print("%-28s %4d x %-4d" % (n, im.width, im.height))
