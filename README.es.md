# Rocky - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Rocky** (Dinamic, 1985) para MSX, una cinta con un cargador, una pantalla de carga, dos ficheros de dibujos y el juego.

- **100 %** del binario explicado: 3.838 bytes de código y 44.899 de datos con nombre; ni un byte sin asignar.
- **52,1 %** de las instrucciones comentadas, 248 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Los cuatro rivales y los diez combates, jugados: [LOS RIVALES](docs/es/LOS-RIVALES.md).
- Por qué ser campeón estropea el juego y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la cinta o de ejecutarla en un Z80 escrito en Python.

La web: <https://antxiko.github.io/Rocky-disassembly/es/>
(en inglés: <https://antxiko.github.io/Rocky-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `rocky.tsx` (sha1 `dc9d653b...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
