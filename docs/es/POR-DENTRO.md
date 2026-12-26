# Por dentro

## Rehacer la cinta

La cinta no se distribuye. Con la tuya en la raíz como `rocky.tsx` (49.574 bytes, sha1 `dc9d653b5628fe36600fcdb0e662f5e47bc372d9`):

    make              # trazado, listados, la cinta montada byte a byte y comprobaciones
    make imagenes     # las imágenes (necesita PIL)
    make gif          # los GIF; juega antes los diez combates, unos once minutos
    make sonidos      # los MP3 (necesita lameenc)
    make test_juego   # las pruebas del juego (necesitan numpy y una BIOS de MSX)
    make web          # las páginas, con Jekyll

`make verify` reensambla los nueve listados, vuelve a montar la cinta con ellos y la compara entera con la original.

## Las cifras

| | |
|---|---|
| bytes de los seis programas | 48.737 |
| de ellos, código | 3.838 |
| y datos, con nombre | 44.899 |
| bytes sin identificar | 0 |
| instrucciones | 2.017 |
| instrucciones comentadas | 1.050 (52,1 %) |
| rutinas y etiquetas | 248 |

La pantalla de carga, el menú, las iniciales, los cuatro combates, un rato de pelea y los tres finales, dibujados desde la cinta, son iguales byte a byte que los del juego ejecutado. El ritmo y el sonido son los de nuestro emulador: no están comparados con un MSX.

## La cinta

| Fichero | Direcciones | Qué es |
|---|---|---|
| ROCKY (texto) | | una línea de BASIC: `10 BLOAD"cas:",R` |
| ROCKY | 0xD896-0xD943 | el cargador, que pide los demás |
| CONF | 0x9000-0x9091 | busca la RAM del ordenador |
| DIBU | 0x8800-0xA401 | la pantalla de carga |
| GRAF1 y GRAF2 | 0x867F-0xCD1B | los dibujos, en dos partes |
| ASSEM | 0x9001-0xA3E5 | el juego |

Los listados son nueve: GRAF1 y GRAF2 llevan cada uno una rutina que los mueve a su sitio, y del final de ASSEM salen las `rutinas`, que acaban en 0x0100.

El juego vive entero en RAM, también donde el MSX tiene su BIOS y su BASIC. Por eso CONF prueba antes todas las ranuras, dando la vuelta a un byte y mirando si se queda. Si algo falla al cargar, el ordenador se reinicia.

## La memoria

| Zona | Qué hay |
|---|---|
| 0x0100-0x02FD | textos, pantalla, pitido, esperas y joystick |
| 0x0300-0x2EFF | créditos, letras, rótulos, colores, público y retratos |
| 0x2F01-0x8D80 | los 21 dibujos del centro |
| 0x8D81-0x9000 | el retrato de Rocky |
| 0x9001-0xA1E5 | el juego |

## Las rutinas principales

| | |
|---|---|
| `titulo` (0x983C) y `menu` (0x992A) | la pantalla de inicio |
| `pide_iniciales` (0x9C19) | las tres letras |
| `pelea` (0x9ADD) | un combate entero, con sus caídas |
| `paso` (0x9239) | un paso del combate |
| `accion_rival` (0x94FF) | qué hace el rival |
| `resuelve` (0x956E) | quién acierta y quién para |
| `aplica_golpe` (0x9351) | cuánto quita |
| `azar` (0x955F) | los números al azar |

## Restos del Spectrum

- La pantalla de carga es una pantalla de Spectrum completa, en su orden de líneas y con sus colores. El programa la copia a 0x4000, donde la tendría un Spectrum, y de ahí la pasa a la del MSX (0x8831 de `dibu.asm`).
- Los colores del combate están en el formato del Spectrum, y una tabla los traduce (0x02C4).
- Los textos llevan los códigos con los que el BASIC del Spectrum mueve el cursor y cambia los colores (0x0117).
- El joystick se reordena hasta quedar como el Kempston (0x02B4).
- El pitido (0x01EA) está hecho como el de la ROM del Spectrum. Esto lo decimos de memoria: no lo hemos comparado con ella.
