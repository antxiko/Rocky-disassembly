# The sound

There is no music beyond a tune of four notes. The crowd and the bell come from the sound chip; the punches, the tune and the beeps, from the key-click speaker, moved by hand by the processor.

The MP3s come from running each routine and synthesising what it writes (`tools/sonidos.py`): they are not recorded from an MSX.

| | |
|---|---|
| The opponent lands (0x9451) | <audio controls src="audio/golpe_a_rocky.mp3"></audio> |
| Rocky lands (0x9449) | <audio controls src="audio/golpe_al_rival.mp3"></audio> |
| The bell (0x9BD8) | <audio controls src="audio/campana.mp3"></audio> |
| The murmur of the crowd during the bout (0x02D8) | <audio controls src="audio/murmullo.mp3"></audio> |
| The roar when somebody goes down (0x02DF) | <audio controls src="audio/rugido.mp3"></audio> |
| The tune of the sign, on winning a stage or losing (0x97D4) | <audio controls src="audio/melodia_del_rotulo.mp3"></audio> |
| The beeps of the initials, from A to Z (0x9C53) | <audio controls src="audio/pitidos_de_las_iniciales.mp3"></audio> |

In the game the murmur never ends; here there are six seconds of it.

The tape holds two more short tunes that never sound (0x97E7 and 0x97DF).
