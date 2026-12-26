# Under the hood

## Rebuilding the tape

The tape is not distributed. With yours in the root as `rocky.tsx` (49,574 bytes, sha1 `dc9d653b5628fe36600fcdb0e662f5e47bc372d9`):

    make              # trace, listings, the tape put together byte by byte and checks
    make imagenes     # the pictures (needs PIL)
    make gif          # the GIFs; it plays the ten bouts first, some eleven minutes
    make sonidos      # the MP3s (needs lameenc)
    make test_juego   # the tests of the game (they need numpy and an MSX BIOS)
    make web          # the pages, with Jekyll

`make verify` reassembles the nine listings, puts the tape back together with them and compares all of it with the original.

## The figures

| | |
|---|---|
| bytes in the six programs | 48,737 |
| of which, code | 3,838 |
| and data, all named | 44,899 |
| unidentified bytes | 0 |
| instructions | 2,017 |
| commented instructions | 1,050 (52.1%) |
| routines and labels | 248 |

The loading screen, the menu, the initials, the four bouts, a stretch of fighting and the three endings, drawn from the tape, are identical byte by byte to those of the running game. The pace and the sound are those of our emulator: they have not been compared with an MSX.

## The tape

| File | Addresses | What it is |
|---|---|---|
| ROCKY (text) | | one line of BASIC: `10 BLOAD"cas:",R` |
| ROCKY | 0xD896-0xD943 | the loader, which asks for the others |
| CONF | 0x9000-0x9091 | looks for the computer's RAM |
| DIBU | 0x8800-0xA401 | the loading screen |
| GRAF1 and GRAF2 | 0x867F-0xCD1B | the drawings, in two parts |
| ASSEM | 0x9001-0xA3E5 | the game |

There are nine listings: GRAF1 and GRAF2 each carry a routine that moves them into place, and the end of ASSEM gives the `rutinas`, which end up at 0x0100.

The game lives entirely in RAM, even where the MSX has its BIOS and BASIC. That is why CONF first tries every slot, flipping a byte and seeing whether it stays. If anything goes wrong while loading, the computer restarts.

## The memory

| Area | What is there |
|---|---|
| 0x0100-0x02FD | texts, screen, beep, waits and joystick |
| 0x0300-0x2EFF | credits, letters, signs, colours, crowd and portraits |
| 0x2F01-0x8D80 | the 21 drawings of the centre |
| 0x8D81-0x9000 | Rocky's portrait |
| 0x9001-0xA1E5 | the game |

## The main routines

| | |
|---|---|
| `titulo` (0x983C) and `menu` (0x992A) | the opening screen |
| `pide_iniciales` (0x9C19) | the three letters |
| `pelea` (0x9ADD) | a whole bout, with its knockdowns |
| `paso` (0x9239) | one step of the bout |
| `accion_rival` (0x94FF) | what the opponent does |
| `resuelve` (0x956E) | who lands and who blocks |
| `aplica_golpe` (0x9351) | how much it takes off |
| `azar` (0x955F) | the random numbers |

## Traces of the Spectrum

- The loading screen is a complete Spectrum screen, in its order of lines and with its colours. The program copies it to 0x4000, where a Spectrum would have it, and passes it from there to the MSX one (0x8831 in `dibu.asm`).
- The colours of the bout are in the Spectrum's format, and a table translates them (0x02C4).
- The texts carry the codes the Spectrum's BASIC uses to move the cursor and change colours (0x0117).
- The joystick is rearranged until it looks like a Kempston one (0x02B4).
- The beep (0x01EA) is made like the one in the Spectrum's ROM. We say this from memory: we have not compared it with that ROM.
