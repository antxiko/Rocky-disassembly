# Rocky - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Rocky** (Dinamic, 1985) for the MSX, a tape with a loader, a loading screen, two files of drawings and the game.

- **100 %** of the binary explained: 3,838 bytes of code and 44,899 of named data; not one byte unassigned.
- **52.1 %** of the instructions commented, 248 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The four opponents and the ten bouts, played: [THE OPPONENTS](docs/THE-OPPONENTS.md).
- Why becoming champion breaks the game and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the tape or running it on a Z80 written in Python.

The site: <https://antxiko.github.io/Rocky-disassembly/>
(in Spanish: <https://antxiko.github.io/Rocky-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `rocky.tsx` (sha1 `dc9d653b...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
